# Private Tavern 🏰

**Private Tavern** is a premier, privacy-first, on-device AI roleplay and storytelling client built with **Flutter**. Designed specifically for high-performance offline inference on **iOS (Apple Silicon / Metal)** and modern devices, Private Tavern allows users to engage in deep, immersive, long-form roleplay conversations with AI characters using locally running Large Language Models (LLMs) and on-device neural Text-to-Speech (TTS).

---

## 🌟 Key Features & Core Capabilities

- **🔒 100% On-Device & Privacy-First**: All LLM inference, embedding calculation, character parsing, and audio synthesis run locally on your device. Zero chat data or prompts ever leave your hardware.
- **⚡ High-Performance Metal LLM Inference**: Powered by [`llamadart`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/model_backend) and an embedded `llama.cpp` engine with full Metal GPU acceleration, `FlashAttention.auto`, and `q8_0` KV cache quantization.
- **🎙️ Neural Streaming Voice (PocketTTS CoreML)**: Real-time, ultra-low latency voice synthesis driven by native Swift CoreML models ([`PocketTtsCoremlRunner`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/voice/infrastructure/tts/pocket_tts/pocket_tts_coreml_runner.dart)) with asynchronous sentence streaming, back-pressure queuing, and automatic audio caching.
- **📚 Advanced Retrieval V2 & Lorebooks**: Dynamic context packing, keyword matching, character possessives/aliases resolution, and background **Story Knowledge** extraction that keeps track of long-term narrative canon without blowing up context windows.
- **🎴 Character Cards V2**: Full import/export support for V2 Character Cards, including multi-character definitions, voice assignments, custom system prompts, and online/offline avatar management.
- **💾 Robust Local Persistence**: Strongly-typed local SQLite storage via [`Drift`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/database/app_database.dart), ensuring zero data loss and lightning-fast history searches.

---

## 🏛️ System Architecture Overview

Private Tavern follows a strict **Clean Architecture** pattern powered by **Riverpod** state management:

```mermaid
graph TD
    subgraph Presentation Layer
        UI[Flutter UI / Screens & Widgets]
        Notifiers[Riverpod StateNotifiers / Providers]
    end

    subgraph Domain Layer
        Entities[Core Entities & Models]
        Services[Domain Services & Usecases]
        Repos[Repository Interfaces]
    end

    subgraph Data & Infrastructure Layer
        DriftDB[(Drift / SQLite Local DB)]
        LLMBackend[llamadart / llama.cpp Metal]
        TTSBackend[PocketTTS CoreML Native Engine]
        Downloader[Model & Checksum Downloader]
    end

    UI --> Notifiers
    Notifiers --> Services & Repos
    Services --> Entities
    Repos --> DriftDB
    Services --> LLMBackend
    Services --> TTSBackend
```

---

## 🔬 Core Subsystems

### 1. Model Backend (`llamadart` + `llama.cpp`)
The core inference engine resides in [`lib/features/model_backend`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/model_backend):
- **Engine**: Wraps embedded `llama.cpp` (build b9803) specifically tuned for Apple Silicon iOS devices.
- **Optimizations**:
  - `FlashAttention.auto`: Automatically enabled on Metal for memory and speed efficiency.
  - `q8_0` KV Cache Quantization: Full support for `KvCacheType.q8_0` on both K and V caches, cutting memory usage by 50% without quality regression.
- **Management**: Includes [`ModelDownloader`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/voice/infrastructure/model_downloader/model_downloader.dart) and [`FastGgufParser`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/model_backend/data/models/fast_gguf_parser.dart) for quick metadata extraction right from local `.gguf` files.

### 2. Streaming Text-to-Speech (TTS) Pipeline
The voice stack resides in [`lib/features/voice`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/voice) and is designed for zero-stutter progressive audio generation during active LLM token emission:

```mermaid
sequenceDiagram
    participant LLM as LLM Stream (chat_providers.dart)
    participant Acc as SpeechChunkAccumulator
    participant Worker as SpeechSynthesisService Worker
    participant ANE as PocketTTS (CoreML / ANE)
    participant Player as AudioPlaybackService

    LLM->>Acc: addText(chunk)
    note over Acc: Strips markdown, tracks quotes,<br/>splits on sentences or timeout (1500ms)
    Acc->>Worker: addTextChunk(sentence) [ChunkTimeline enqueued]
    
    loop Synthesis Worker (Strict Back-Pressure: maxQueuedWavs = 2)
        Worker->>Worker: Mutex lock (Protects Apple Neural Engine)
        Worker->>ANE: PocketTtsCoreml.synthesize(text, voiceId)
        ANE-->>Worker: Uint8List WAV Bytes
        Worker->>Worker: Cache WAV to disk & enqueue for playback
    end

    loop Playback Worker
        Player->>Player: Play WAV file locally
        Player-->>Worker: onPlayerStateChanged (completed/stopped)
        Worker->>Worker: Delete temporary WAV from disk
    end
```

#### Key TTS Reliability Mechanisms:
- **`Mutex` Concurrency Protection**: Serializes all synthesis calls through [`Mutex`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/voice/domain/utils/mutex.dart) (`_synthesisMutex.protect`), ensuring the Apple Neural Engine (ANE) never crashes or throttles from overlapping inference requests.
- **Back-Pressure Queueing**: Caps pending audio clips (`maxQueuedWavs = 2`) so memory consumption remains flat regardless of how fast the LLM generates text.
- **Smart Sentence Accumulator**: [`SpeechChunkAccumulator`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/voice/domain/utils/speech_chunk_accumulator.dart) parses dialogue, preserves quotation state (`_insideQuotes`), strips markdown (`*`, `#`, `>`, ```code```), and splits safely on natural pauses or configurable timeouts (`flushTimeout: 1500ms`, `graceWindow: 300ms`).
- **iOS Memory & Backgrounding Guard**: [`TtsEngineLifecycleService`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/voice/domain/services/tts_engine_lifecycle_service.dart) listens for `AppLifecycleState.paused` and `WidgetsBindingObserver.didHaveMemoryPressure()`, automatically unloading the CoreML engine when backgrounded or under RAM pressure.

### 3. Prompt Engineering & Retrieval V2
The prompt packing and context retrieval engine lives in [`lib/features/prompt_engine`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/prompt_engine) and [`lib/features/story_knowledge`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/story_knowledge):
- **`EntityResolver`**: Indexes active characters, lore entries, and recent mentions via in-memory ring buffers and time-to-live (TTL) expiration.
- **Lorebook Dynamic Budgeting**: The [`PromptAssembler`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/prompt_engine) enforces strict token budgets (`min(loreBudget, dynamicBudget)`), selectively injecting relevant lore based on keyword matching strategies without overflowing prompt limits.
- **Story Knowledge Extraction**: Automatically runs in the background (`CompressionService`), extracting core story canon, timeline progression, and entity state updates from completed turns and saving them into SQLite.
- **Diagnostic Generation Snapshots**: Produces exact [`GenerationSnapshot`](file:///C:/Users/DELL/Desktop/Private%20Tavern/lib/features/prompt_engine/domain/models/generation_snapshot.dart) records containing precise token breakdowns, timing metrics, and prompt sections for debugging and trace validation.

---

## 📁 Repository Structure

```
Private Tavern/
├── lib/
│   ├── core/                      # Constants, error handling, design tokens, utility helpers
│   ├── database/                  # Drift SQLite database setup and table schemas
│   ├── features/
│   │   ├── chat/                  # Chat session management, message bubbles, generation orchestration
│   │   ├── entity_detection/      # Character indexing, entity management screens
│   │   ├── history/               # History compression, turn management, summaries
│   │   ├── lorebook/              # Lorebook editor, keyword matching, budget management
│   │   ├── model_backend/         # llamadart wrappers, GGUF parsing, model pickers
│   │   ├── prompt_engine/         # Prompt assembly, context packing, entity resolving
│   │   ├── session_stats/         # Real-time inference throughput & timing dashboards
│   │   ├── settings/              # App settings, character defaults, global preferences
│   │   ├── story_knowledge/       # Background story canon extraction & inspection UI
│   │   └── voice/                 # PocketTTS CoreML runners, audio playback, chunk accumulators
│   └── main.dart                  # Application entry point & Riverpod ProviderScope setup
├── ios/                           # Native iOS Xcode workspace & Swift plugins (PocketTTS CoreML)
├── test/                          # Unit & integration tests (53/53 passing suite)
└── pubspec.yaml                   # Flutter dependencies
```

---

## 🛠️ Development & Building

### Prerequisites
- **Flutter SDK**: `^3.6.0` or higher (stable channel).
- **Platform**: Windows / macOS / Linux for Dart logic development; macOS / Codemagic required for compiling native `.ipa` iOS builds.

### Running Locally
To launch the app on an attached device or simulator:
```bash
# Get dependencies
flutter pub get

# Run code generation (Drift database / Freezed models)
dart run build_runner build --delete-conflicting-outputs

# Run the app locally
flutter run
```

### Testing & Verification
The codebase maintains a comprehensive test suite covering persistence, entity resolving, prompt packing, and full V2 pipeline traces:
```bash
# Run static analysis (0 errors enforced)
flutter analyze

# Run all unit and integration tests
flutter test
```

### CI/CD & iOS Builds
Private Tavern uses **Codemagic** to compile and distribute native `.ipa` binaries for Apple Silicon / Metal devices without requiring local Xcode setups. Native Swift dependencies (such as the `PocketTTS CoreML` plugin) are automatically fetched and compiled during the automated build pipeline.

---

## 📜 License & Acknowledgments
Built with privacy and performance at the forefront. Special thanks to the `llama.cpp` and `llamadart` communities, as well as the contributors behind `PocketTTS` for bringing local neural voice synthesis to mobile hardware.
