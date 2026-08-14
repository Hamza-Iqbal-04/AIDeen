# Technical Report: PocketTTS CoreML Voice Creation Pipeline (`dany_custom.safetensors`)

## Executive Summary

Before building automation or the **Private Tavern Voice Studio**, we conducted a full reverse-engineering and audit of our production reference voice, [`dany_custom.safetensors`](file:///c:/Users/DELL/Desktop/Private%20Tavern/packages/pocket_tts_coreml/example/assets/dany_custom.safetensors), along with the entire git history of the `Private Tavern` repository and previous architectural audit records (`pocket_tts_audit.md`).

Our findings confirm that `dany_custom.safetensors` is a **pre-computed Transformer attention conditioning snapshot** (`cacheSnapshot`) extracted using the official Python **PocketTTS v2.1 English** acoustic model (`kyutai-labs/pocket-tts`). 

While Private Tavern's native Apple Neural Engine / CoreML runtime (`FluidAudio` / `PocketTtsCoremlPlugin.swift`) natively consumes these snapshots for instant zero-shot voice synthesis, **no Python extraction or packaging script exists anywhere in the repository's current or historical git history**. (The deleted script `extract_embeddings.py` from commit `a3c6284` was specific to ONNX Chatterbox 512-dim speaker vectors, not 6-layer PocketTTS KV caches).

This report outlines every input, dependency, preprocessing step, exact tensor layout, manual bottleneck, and missing automation component needed to turn a raw `.wav` file into a production-ready `.ptvoice` package.

---

## 1. Model & Acoustic Architecture

| Attribute | Specification |
| :--- | :--- |
| **Target Engine / Model** | **PocketTTS v2.1 (English)** (`pocket-tts-v2.1-en` / `kyutai-labs/pocket-tts`) |
| **Base LM Architecture** | 6-layer Autoregressive Transformer LM (`transformer.layers.0` through `5`) |
| **Attention Geometry** | `num_layers = 6`, `num_heads = 16`, `head_dim = 64` ($16 \times 64 = 1024$ hidden dimension) |
| **Conditioning Sequence Length** | `cacheSeqLen = 72` tokens (for `dany_custom`) |
| **File Format** | F32 `.safetensors` (HuggingFace serialized dictionary of prefilled KV caches) |
| **Physical File Size** | `3,540,208` bytes (~3.54 MB) |

### What `dany_custom.safetensors` Represents
Unlike conventional TTS engines that inject a single speaker vector or latent embedding at every step, `PocketTTS` uses **in-context conditioning**. 
When generating speech with a voice, the model first processes ("prefills") the reference audio tokens and reference transcript through the 6-layer Transformer. `dany_custom.safetensors` captures and stores the exact internal $K$ (Key) and $V$ (Value) tensors and sequence offset ($T=72$) of that prefill pass. 

When Private Tavern synthesizes text on iOS (`PocketTtsCoremlPlugin.swift`), it loads these pre-baked tensors directly into the Apple Neural Engine's attention cache (`cache{i}` slots). This completely bypasses the computational overhead of running the voice prefill (`cond_step`) on the mobile device.

---

## 2. Structural Schema of `.safetensors`

Inspecting the binary header of `dany_custom.safetensors` reveals exactly 12 tensor keys organized across the 6 Transformer layers (`i` from `0` to `5`):

```json
{
  "transformer.layers.0.self_attn/offset": {"dtype": "I64", "shape": [1]},
  "transformer.layers.1.self_attn/offset": {"dtype": "I64", "shape": [1]},
  "transformer.layers.2.self_attn/offset": {"dtype": "I64", "shape": [1]},
  "transformer.layers.3.self_attn/offset": {"dtype": "I64", "shape": [1]},
  "transformer.layers.4.self_attn/offset": {"dtype": "I64", "shape": [1]},
  "transformer.layers.5.self_attn/offset": {"dtype": "I64", "shape": [1]},
  "transformer.layers.0.self_attn/cache":  {"dtype": "F32", "shape": [2, 1, 72, 16, 64]},
  "transformer.layers.1.self_attn/cache":  {"dtype": "F32", "shape": [2, 1, 72, 16, 64]},
  "transformer.layers.2.self_attn/cache":  {"dtype": "F32", "shape": [2, 1, 72, 16, 64]},
  "transformer.layers.3.self_attn/cache":  {"dtype": "F32", "shape": [2, 1, 72, 16, 64]},
  "transformer.layers.4.self_attn/cache":  {"dtype": "F32", "shape": [2, 1, 72, 16, 64]},
  "transformer.layers.5.self_attn/cache":  {"dtype": "F32", "shape": [2, 1, 72, 16, 64]}
}
```

### Tensor Breakdown:
- **`transformer.layers.{i}.self_attn/offset` (`[1]`, `I64`)**: Stores the sequence offset (`72` for Dany). This tells the CoreML attention mechanism where new text/audio generation tokens should begin appending in the sequence buffer.
- **`transformer.layers.{i}.self_attn/cache` (`[2, 1, 72, 16, 64]`, `F32`)**:
  - Dimension 0 (`2`): Holds the Key tensor (`[0, ...]`) and Value tensor (`[1, ...]`).
  - Dimension 1 (`1`): Batch size ($B=1$).
  - Dimension 2 (`72`): Sequence length ($T = 72$ tokens).
  - Dimension 3 (`16`): Number of attention heads ($N = 16$).
  - Dimension 4 (`64`): Dimension per attention head ($D = 64$).

---

## 3. End-to-End Creation Pipeline: `.wav` $\rightarrow$ `.safetensors`

To produce a valid conditioning tensor like `dany_custom.safetensors` on a PC or cloud environment, the following pipeline executes:

```mermaid
graph TD
    subgraph Inputs
        WAV[Reference Audio: dany.wav <br/> 3-15 seconds clean speech]
        TXT[Reference Transcript: <br/> Exact spoken text in dany.wav]
    end

    subgraph Preprocessing & Encoding
        RS[1. Audio Resampler <br/> Resample to 24 kHz mono]
        MIMI[2. Mimi Neural Audio Codec <br/> Encode waveform -> Discrete Audio Codes]
        BPE[3. SentencePiece Tokenizer <br/> Tokenize Reference Transcript -> Text IDs]
    end

    subgraph Conditioning Prefill (PyTorch / GPU)
        PTTS[4. PocketTTS v2.1 LM Transformer <br/> Forward pass of Text + Audio tokens]
        KVC[5. KV Cache Extraction <br/> Capture K/V tensors & offset for layers 0..5]
    end

    subgraph Export & Packaging
        ST[6. Safetensors Serializer <br/> Save F32 cache snapshot -> voice.safetensors]
        ZIP[7. PC Voice Studio Packager <br/> Bundle voice.safetensors + manifest.json -> dany.ptvoice]
    end

    WAV --> RS --> MIMI --> PTTS
    TXT --> BPE --> PTTS
    PTTS --> KVC --> ST --> ZIP
```

### Detailed Execution Steps:
1. **Audio Resampling & Normalization**: The raw input `.wav` (or `.mp3`) is resampled to exactly **24 kHz mono** using `torchaudio` or `ffmpeg`, matching the native sample rate required by `Mimi`.
2. **Mimi Codec Encoding**: The resampled audio waveform ($[1, T_{samples}]$) is passed through Kyutai's **Mimi neural audio codec encoder** to produce multi-codebook acoustic tokens ($[N_{codebooks}, T_{frames}]$ at 12.5 Hz or 25 Hz).
3. **Text Tokenization**: The reference transcript is tokenized using the PocketTTS **SentencePiece (`bpe_tokenizer`)** model into integer token IDs and wrapped with conditioning prompt delimiters.
4. **Autoregressive Prefill (`get_state_for_audio_prompt`)**: The PyTorch `TTSModel` runs a forward evaluation step (`cond_step`) feeding both the tokenized text and the encoded Mimi audio tokens into the 6-layer Transformer.
5. **Cache Snapshot Extraction**: Instead of generating new speech tokens, the Python runtime intercepts and extracts the internal `self_attn.cache` tensors ($K$ and $V$) and `offset` count ($T$) from layers 0 through 5.
6. **Safetensors Serialization**: The dictionary of 12 tensors is formatted with the required keys (`transformer.layers.{i}.self_attn/cache` and `offset`) and written to disk as a binary `voice.safetensors` file via `safetensors.torch.save_file()`.

---

## 4. Dependencies & Environment Requirements

Because step 2 (`Mimi` encoding) and step 4 (`Transformer prefill`) require evaluating neural networks that are not bundled into the lightweight mobile iOS CoreML runtime (`PocketTtsCoremlRunner`), **voice creation must run offline on a desktop PC, Mac, or server environment**.

### Required Python Dependencies (`Voice Studio Creator Environment`):
- **`torch` (`>= 2.1.0`)**: PyTorch engine (CUDA / Apple Silicon MPS / CPU) for running the `Mimi` encoder and `PocketTTS` prefill.
- **`torchaudio`**: For loading and resampling reference audio (`.wav`/`.flac`/`.mp3`).
- **`safetensors`**: HuggingFace fast serialization library to output `voice.safetensors`.
- **`sentencepiece`**: For text tokenization (`tokenizer_spm_32k_3.model`).
- **`kyutai-labs/pocket-tts` (or equivalent PyTorch implementation)**: Provides the `TTSModel` classes, `Mimi` encoder, and `get_state_for_audio_prompt` logic.
- **`huggingface_hub`**: To download the base `pocket-tts-v2.1-en` weights (`tts_model.py` and PyTorch model weights).

---

## 5. Manual vs. Automatable Steps

| Pipeline Step | Current Status | Manual / Automatable | Notes & Future Tooling |
| :--- | :--- | :--- | :--- |
| **1. Reference Audio Selection** | Manual | **Manual** | A human must select/provide a clean 3–15s `.wav` voice recording without background music or heavy noise. |
| **2. Transcript Transcription** | Manual / Auto | **Automatable** | Can be entered manually by the user or automatically transcribed via an ASR engine (e.g., `WhisperKit` / `Qwen3-ASR`). |
| **3. Mimi & Text Encoding** | Missing from repo | **100% Automatable** | Script loads `wav` + `transcript` into PyTorch and runs encoding automatically. |
| **4. KV Prefill & Extraction** | Missing from repo | **100% Automatable** | Script calls `model.get_state_for_audio_prompt(audio, sr, text)`. |
| **5. Safetensors Export** | Missing from repo | **100% Automatable** | Script serializes dictionary to `voice.safetensors`. |
| **6. Checksum & Manifest Generation** | Missing from repo | **100% Automatable** | Script calculates SHA-256 and writes `manifest.json` complying with `docs/ptvoice_specification.md`. |
| **7. `.ptvoice` ZIP Packaging** | Missing from repo | **100% Automatable** | Script bundles `manifest.json`, `voice.safetensors`, `preview.wav`, and `thumbnail.png` into `voice.ptvoice`. |

---

## 6. What is Currently Missing (Next Phase Roadmap)

To complete our end-to-end vision and build the **Private Tavern Voice Studio** around this exact reference pipeline, we need to build the following offline creator tools (which will live outside or in a dedicated desktop/tools directory within our repository):

1. **`tools/voice_studio/extract_pocket_tts_voice.py`**:
   - A robust, turnkey Python command-line utility that accepts `--wav`, `--transcript`, `--id`, and `--display-name`.
   - Automatically downloads/loads the base `pocket-tts-v2.1-en` PyTorch weights from HuggingFace.
   - Executes `get_state_for_audio_prompt(audio, sr)` to extract the 6-layer KV cache snapshot (`cache` and `offset`).
   - Serializes the F32 tensors to `voice.safetensors`.
   - Computes the SHA-256 digest, constructs a compliant `manifest.json`, and outputs a distributable `<id>.ptvoice` package ready for drag-and-drop import into Private Tavern.

2. **`tools/voice_studio/requirements.txt` & Setup Guide**:
   - Clean environment definition (`torch`, `safetensors`, `torchaudio`, `sentencepiece`) allowing any creator on Windows, macOS, or Linux to generate custom voices in seconds.
