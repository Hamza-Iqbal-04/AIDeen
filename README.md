# AIDeen

AIDeen is an offline, privacy-first Islamic AI assistant developed with Flutter and Dart. Engineered for local execution across iOS, Android, and desktop targets, the system pairs quantized on-device Large Language Models (LLMs) with a domain-specific Retrieval-Augmented Generation (RAG) pipeline to provide reliable, verifiable Islamic knowledge consultation grounded in canonical Quranic text and Hadith collections.

All model inference, vector scoring, and data persistence occur entirely on the user's physical device without outbound network telemetry.

---

## Architectural Overview

The application follows Clean Architecture principles separated into presentation, domain, and data layers, managed via Riverpod state containers:

```mermaid
flowchart TD
    subgraph UI["Presentation Layer"]
        Views["Flutter UI / Chat & Reference Views"]
        Notifiers["Riverpod StateNotifiers & Providers"]
    end

    subgraph RAG["Retrieval-Augmented Generation Pipeline"]
        Analyzer["Islamic Query Analyzer & Synonym Expander"]
        HybridRetriever["Multi-Channel Retrieval Engine"]
        RRF["Reciprocal Rank Fusion (RRF)"]
        Verifier["Citation Verifier & Contradiction Detector"]
        Pruner["Context Pruner & Budget Assembler"]
    end

    subgraph Native["Native Infrastructure & Storage"]
        DB[("Drift / SQLite Store (Schema v18)")]
        LlamaEngine["llamadart / llama.cpp Native Core"]
        Audio["Streaming Neural TTS / Audio Playback"]
    end

    Views --> Notifiers
    Notifiers --> Analyzer
    Analyzer --> HybridRetriever
    HybridRetriever --> DB
    HybridRetriever --> RRF
    RRF --> Verifier
    Verifier --> Pruner
    Pruner --> LlamaEngine
    LlamaEngine --> Views
    LlamaEngine --> Audio
```

---

## Key Subsystems

### 1. On-Device LLM Inference (`packages/llamadart`)

AIDeen wraps `llama.cpp` through low-level Dart FFI bindings (`llamadart`) with targeted platform optimizations:

- **GPU Acceleration**: Direct Metal pipeline integration on Apple platforms and Vulkan/CPU fallbacks on Android and desktop environments.
- **Attention & Quantization**: Supports `FlashAttention` and quantized KV caching (`Q8_0` and `F16`), reducing inference memory footprints by over 50% compared to unquantized runtimes.
- **Streamlined Hot Decode Loop**: Bypasses runtime heap allocations inside the token generator loop, computing delta timings directly against base stopwatch offsets.
- **Throughput Instrumentation**: Emits 1:1 token deltas (`streamBatchTokenThreshold: 1`) to decouple true token-generation rate (tokens/second) from prompt prefill latency (TTFT) and avoid batching distortion artifacts.
- **Execution Safety**: Enforces strict context bounds (512 to 32,768 tokens) and isolates native memory deallocations to prevent host process aborts under memory pressure.

### 2. Hybrid Retrieval & Reciprocal Rank Fusion

To avoid hallucination and ensure theological rigor, retrieval operates across multiple channels prior to prompt assembly:

1. **Query Analysis**: Extracts references, transliterations, and theological entities (e.g., `Quran 2:255`, `Bukhari 1`).
2. **Multi-Source Retrieval**: Queries local full-text search (FTS) indexes, pre-computed vector embeddings, and jurisprudence tables concurrently.
3. **Reciprocal Rank Fusion (RRF)**: Merges ranked candidate lists into a unified score using standard RRF:
   $$\text{RRF Score} = \sum_{m \in M} \frac{w_m}{k + r_m(d)}$$
   where $k = 60$ and $w_m$ represents channel-specific confidence weights.
4. **Context Pruner**: Selectively fits the highest-scoring entries into model context limits while strictly preserving core system instructions and canonical anchors.

### 3. Canonical Verification & Jurisprudence Detection

- **Canonical Verification**: Incoming context snippets are cross-referenced against an embedded canonical database containing all 114 Surahs (6,236 Ayahs) and primary Sahih Hadith collections.
- **Contradiction Detection (`ContradictionDetector`)**: Identifies jurisprudential variance (*Ikhtilaf*) across the major Sunni legal schools (Hanafi, Maliki, Shafi'i, Hanbali) and tags conflicting rulings explicitly in the synthesized prompt context.
- **Web Evidence Verification (`WebEvidenceVerifier`)**: If online search is enabled by the user, external web snippets must match verified local scripture anchors before being passed to the model prompt.

### 4. Streaming Neural Audio Pipeline (`lib/features/voice`)

The audio synthesis subsystem converts live token streams into natural speech with zero audible stutter:

- **`SpeechChunkAccumulator`**: Buffers partial token chunks, handles quotation state boundaries, strips markdown formatting, and flushes output at grammatical sentence breaks or configurable timeouts (1,500ms flush, 300ms grace window).
- **Concurrency Serialization**: Uses an internal mutex lock (`_synthesisMutex.protect`) to guard hardware acceleration units from concurrent synthesis calls.
- **Lifecycle Safety**: Monitors application lifecycle states and system memory warnings, releasing native audio model handles when the app is placed in the background.

### 5. Local Storage & Schema Migrations

AIDeen relies on **Drift** (SQLite) with an automated linear migration system:
- Schema Version: **18**
- Fully structured tables for Surahs, Ayahs, Hadith collections, Tafsir, chat histories, entity caches, voice settings, and verified citations.
- Explicit schema check pragmas prevent data loss during version upgrades.

---

## Repository Layout

```
AIDeen/
├── lib/
│   ├── core/                      # Constants, error models, responsive layouts, theme tokens
│   ├── database/                  # Drift SQLite database, table definitions, migration strategy
│   ├── features/
│   │   ├── assistant/             # User preferences, Madhhab configuration
│   │   ├── chat/                  # Chat session controllers, message streaming, UI widgets
│   │   ├── entity_detection/      # Entity resolution and in-memory caching
│   │   ├── model_backend/         # llamadart datasource, GGUF parser, hardware monitors
│   │   ├── prompt_engine/         # RRF, context pruning, prompt formatting, citation verifiers
│   │   ├── qdi/                   # Quran/Hadith database seeders and repositories
│   │   ├── voice/                 # Progressive TTS engines, audio caching, chunk accumulators
│   │   └── web_search/            # Web search integrations and canonical evidence verification
│   ├── app.dart                   # Application root widget
│   └── main.dart                  # Process entry point and ProviderScope bootstrap
├── packages/
│   └── llamadart/                 # Embedded C++ llama.cpp Dart FFI bridge
├── test/                          # Unit and integration test suite (55 tests)
│   ├── citation_verification_test.dart
│   ├── evaluation_harness_test.dart
│   ├── knowledge_packs_test.dart
│   ├── madhhab_modes_test.dart
│   ├── mlx_backend_bridge_test.dart
│   ├── mobile_optimization_test.dart
│   ├── model_formatting_alignment_test.dart
│   ├── semantic_retrieval_test.dart
│   └── web_mode_test.dart
└── pubspec.yaml                   # Package dependencies and asset manifests
```

---

## Development & Verification

### Prerequisites

- Flutter SDK: `^3.6.0` (stable channel)
- Dart SDK: `^3.6.0`
- C/C++ build tools (Clang / MSVC / GCC) for native library compilation

### Environment Setup

```bash
# Clone the repository
git clone https://github.com/Hamza-Iqbal-04/AIDeen.git
cd AIDeen

# Install dependencies
flutter pub get

# Generate Drift database code and Freezed models
dart run build_runner build --delete-conflicting-outputs
```

### Running Tests

The test suite validates the prompt assembler, RRF ranking, citation verifier, and hardware inference components:

```bash
flutter test
```

All 55 unit and integration test suites pass in the automated testing environment.

---

## License

This software is released under the MIT License. Canonical Quran and Hadith source data are compiled from authenticated public-domain scholarship archives.
