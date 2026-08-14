# Private Tavern Voice Package (`.ptvoice`) Specification

This specification defines the formal contract for packaging, distributing, validating, and importing custom voice packages into Private Tavern. Any external tool, script, or future application (such as the **Private Tavern Voice Studio**) must generate packages conforming to this specification to guarantee seamless compatibility without rebuilding the mobile or desktop application.

---

## 1. Container Structure & Layout

A `.ptvoice` package is a standard ZIP archive (`DEFLATE` compression or uncompressed `STORE`) containing root-level assets. Do not wrap the contents inside a root subdirectory.

### Required Directory Layout inside Archive:
```text
/
├── manifest.json         (Required - UTF-8 encoded JSON document)
├── voice.safetensors     (Required - CoreML conditioning tensor file)
├── preview.wav           (Optional - UI preview audio snippet)
└── thumbnail.png         (Optional - UI character/voice thumbnail image)
```

- **`manifest.json`**: Contains all package attributes, version tracking, checksum verification, and voice profile metadata.
- **`voice.safetensors`**: Pre-computed conditioning weights (`cacheSnapshot` layers, offset, `cacheSeqLen`) required by the `FluidAudio` CoreML acoustic model. Must not be a raw audio file (`.wav`/`.mp3`).
- **`preview.wav` (Optional)**: A clean, short (3–5 seconds) audio snippet demonstrating the voice characteristics.
- **`thumbnail.png` (Optional)**: A PNG image representing the character or voice theme.

---

## 2. Manifest Schema (`manifest.json`)

The `manifest.json` document tracks versioning independently between the container format (`packageVersion`) and the voice asset revision (`voiceVersion`).

### Complete JSON Schema Example:
```json
{
  "packageVersion": 1,
  "voiceVersion": "1.0.0",
  "id": "azula_v1",
  "displayName": "Azula",
  "preferredEngineId": "pocket_tts_coreml",
  "engineVersion": "1.0",
  "requiredModel": "pocket-tts-v2.1-en",
  "author": "Voice Studio Creator",
  "franchise": "Avatar: The Last Airbender",
  "description": "Princess of the Fire Nation, commanding and sharp tone.",
  "language": "en",
  "gender": "female",
  "tags": ["royal", "firebender", "villain", "commanding"],
  "sha256": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  "referenceTranscript": "Almost isn't good enough.",
  "previewFilename": "preview.wav",
  "thumbnailFilename": "thumbnail.png"
}
```

### Field Definitions & Requirements:

| Field | Type | Required? | Description & Rules |
| :--- | :--- | :--- | :--- |
| **`packageVersion`** | `integer` | **Yes** | Container schema specification version. Currently `1`. |
| **`voiceVersion`** | `string` | **Yes** | Revision of this specific voice (e.g., `"1.0.0"`, `"2.1.0"`). |
| **`id`** | `string` | **Yes** | Unique identifier (`a-z0-9_-`). Used as the filename for `.safetensors`. |
| **`displayName`** | `string` | **Yes** | Human-readable title displayed in `VoiceLibraryScreen`. |
| **`preferredEngineId`** | `string` | No (Default: `"pocket_tts_coreml"`) | TTS engine target. Must be `"pocket_tts_coreml"` for CoreML models. |
| **`engineVersion`** | `string` | No (Default: `"1.0"`) | Version of the target engine. |
| **`requiredModel`** | `string` | No (Default: `"pocket_tts_v2.1-en"`) | Base model required to synthesize this conditioning tensor. |
| **`author`** | `string` | No | Name of the creator or studio that extracted this conditioning tensor. |
| **`franchise`** | `string` | No | Source universe or franchise (e.g., `"Game of Thrones"`). |
| **`description`** | `string` | No | Short summary or notes about the acoustic characteristics. |
| **`language`** | `string` | No (Default: `"en"`) | BCP-47 language tag (e.g., `"en"`, `"zh"`). |
| **`gender`** | `string` | No | `"female"`, `"male"`, or `"neutral"`. |
| **`tags`** | `string[]`| No (Default: `[]`) | List of searchable keyword tags. |
| **`sha256`** | `string` | No | Lowercase hex string of the SHA-256 digest of `voice.safetensors`. |
| **`referenceTranscript`**| `string` | No (Default: `""`) | The original text spoken in the reference audio sample. |
| **`previewFilename`** | `string` | No | Filename of the optional preview audio file inside the ZIP. |
| **`thumbnailFilename`** | `string` | No | Filename of the optional thumbnail image file inside the ZIP. |

> [!NOTE]
> **Forward Compatibility**: Private Tavern's manifest parser strictly ignores any unknown top-level keys. External builders may add custom metadata fields (`"customStudioSettings"`, `"extractorMetadata"`, etc.) without breaking compatibility with existing or older app builds.

---

## 3. Package Validation & Integrity Rules

When `VoiceRepositoryImpl.importVoice(filePath)` is called, the system enforces the following strict validation rules:

1. **ZIP Structural Validation**: The file must be a valid ZIP archive decodable by `package:archive`.
2. **Mandatory File Presence**: Both `manifest.json` and `voice.safetensors` (or a file ending with `.safetensors`) must exist inside the archive. If either is missing, a `FormatException` is thrown.
3. **SHA-256 Checksum Verification**:
   - If `sha256` is declared in `manifest.json`, the app computes `sha256(voice.safetensors)`.
   - If the computed digest does not match the manifest digest exactly (case-insensitive), the import is aborted with a `FormatException('Package integrity check failed...')` before any files are copied or database rows created.
4. **Optional Assets Tolerance**: Missing `preview.wav` or `thumbnail.png` files will not abort installation. The voice profile is imported cleanly with null preview paths.

---

## 4. Conflict Resolution Protocol (`Do Not Automatically Overwrite`)

To protect user modifications and installed libraries, Private Tavern never silently overwrites an existing voice during import:

1. **Conflict Detection**: Before extracting files, `importVoice` checks if a voice with the target `id` already exists inside the SQLite database (`voice_library_table`) OR inside the native filesystem (`constants_bin/<id>.safetensors`).
2. **Throwing Exception**: If a conflict is detected and `overwrite` parameter is `false`, the method throws `VoiceAlreadyExistsException(voiceId, existingName)`.
3. **UI Resolution Flow**: The UI catches `VoiceAlreadyExistsException` and offers the user three distinct choices:
   - **Replace**: Re-call `importVoice(filePath, overwrite: true)` to cleanly update existing files and database records (`insertOnConflictUpdate`).
   - **Rename**: Re-call `importVoice(filePath, newId: generatedUuid, newName: userEnteredName)` to import the voice as a fresh copy alongside the existing one.
   - **Cancel**: Abort operation safely.

---

## 5. Installation & Execution Path

When a `.ptvoice` package is imported successfully (`overwrite: true` or no conflict):

1. **Tensor Installation**: `voice.safetensors` is written directly to the native Apple Neural Engine / CoreML runtime path:
   ```text
   <Application_Support>/Models/pocket-tts/v2.1/english/constants_bin/<id>.safetensors
   ```
2. **Local Asset Preservation**: `manifest.json`, `preview.wav` (if present), and `thumbnail.png` (if present) are stored inside local app storage:
   ```text
   <Application_Documents_Directory>/voices/<id>/
   ```
3. **Database Registration**: A `VoiceProfile` entity is inserted/updated in SQLite (`voice_library_table`).
4. **Bridge Synchronization**: `syncCoremlVoices()` is called to notify native Swift and Dart providers of the newly installed voice, making it immediately selectable in `MessageBubble` and `VoiceLibraryScreen` without restarting the app.
