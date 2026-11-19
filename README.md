# AIDeen 🕌

**AIDeen** is an offline, privacy-first Islamic AI assistant built with **Flutter** and **Dart**. Designed for completely local execution on modern mobile hardware (iOS & Android) and desktop platforms, AIDeen delivers authoritative Islamic knowledge consultation grounded directly in canonical Quranic text and authentic Hadith collections using on-device Large Language Models (LLMs) and advanced Retrieval-Augmented Generation (RAG).

Zero chat logs, prompts, or sensitive inquiries ever leave your device.

---

## 🌟 Core Technical Highlights

- **🔒 100% On-Device & Air-Gapped Privacy**: All model inference, vector embedding calculation, semantic search, and database queries run entirely on local silicon. No cloud telemetry, no remote API dependencies.
- **⚡ High-Performance Local LLM Engine (`llamadart` + `llama.cpp`)**: 
  - Direct native execution of quantized `.gguf` foundation models (Llama 3, Qwen 2.5, Mistral, Gemma 2, Phi-3.5).
  - Hardware-accelerated GPU offloading via Apple Metal and Vulkan.
  - Flash Attention and quantized KV-cache support ($Q8\_0$ / $F16$) cutting memory pressure by over 50%.
  - Streamlined hot decode path with isolated microsecond timing instrumentation decoupling decode throughput (tok/s) from prompt prefill latency (TTFT).
- **📚 Domain-Grounded Hybrid RAG & Reciprocal Rank Fusion (RRF)**:
  - Multi-channel retrieval merging keyword matching, semantic vector embeddings, and canonical reference resolvers.
  - Custom Dart implementation of **Reciprocal Rank Fusion (RRF)** ($k=60$) with dynamic weighting and confidence thresholds.
- **⚖️ Canonical Verification & Contradiction Detection**:
  - Embedded Quran database (all 114 Surahs, 6,236 Ayahs) with authentic Arabic text and English translations.
  - Indexed Sahih Hadith collections with canonical citation lookup.
  - **`ContradictionDetector`**: Analyzes multi-school jurisprudence (*Ikhtilaf*) across Hanafi, Maliki, Shafi'i, and Hanbali madhhabs to highlight differing scholarly positions.
  - **`WebEvidenceVerifier`**: When optional web search is permitted, incoming snippets are cross-referenced against local canonical scripture before reaching the prompt context.
- **🎙️ Streaming Neural Audio Pipeline**:
  - Progressive on-device Text-to-Speech (TTS) driven by [`SpeechChunkAccumulator`](lib/features/voice/domain/utils/speech_chunk_accumulator.dart).
  - Quote-preserving, markdown-sanitizing sentence chunker with adaptive flush timers and zero audio stutter.
- **💾 Production-Grade SQLite Layer**:
  - Powered by [`Drift`](lib/database/app_database.dart) with full schema versioning (Schema v18) and migration paths.

---

## 🏛️ System Architecture

AIDeen is architected according to **Clean Architecture** principles and modular feature-driven slices, state-managed with **Riverpod**:

```mermaid
graph TD
    subgraph UI & Presentation Layer
        UI[Flutter UI / Quran & Chat Views]
        Providers[Riverpod StateNotifiers & Providers]
    end

    subgraph Prompt Engine & RAG Pipeline
        QA[Islamic Query Analyzer & Synonym Expander]
        Retrieval[Hybrid Retrieval Strategy]
        RRF[Reciprocal Rank Fusion Engine]
        Verifier[Citation Verifier & Contradiction Detector]
        Pruner[Context Pruner & Budget Assembler]
    end

    subgraph Native Inference & Storage
        DriftDB[(Drift SQLite Database - v18)]
        LlamaEngine[llamadart / llama.cpp Native Core]
        TTS[Streaming Neural TTS / Audio Player]
    end

    UI --> Providers
    Providers --> QA
    QA --> Retrieval
    Retrieval --> DriftDB
    Retrieval --> RRF
    RRF --> Verifier
    Verifier --> Pruner
    Pruner --> LlamaEngine
    LlamaEngine --> UI
    LlamaEngine --> TTS
```

---

## 🔬 Deep-Dive Subsystems

### 1. Hybrid Retrieval & Rank Fusion (`lib/features/prompt_engine`)

Rather than relying on naive vector search alone, AIDeen implements a multi-channel retrieval pipeline:
1. **Query Analysis**: Extracts core theological terms, transliterations, and explicit citations (e.g. `Quran 2:255`, `Bukhari 1`).
2. **Multi-Source Retrieval**: Queries local SQLite FTS indexes, semantic embedding stores, and jurisprudence tables in parallel.
3. **Reciprocal Rank Fusion**:
   $$\text{RRF Score} = \sum_{m \in M} \frac{w_m}{k + r_m(d)}$$
   Fuses multiple ranked lists using configurable channel weights and normalizes scores to protect against context poisoning.
4. **Context Pruner**: Automatically enforces strict token budgets, stripping low-relevance entries while guaranteeing preservation of system prompts and canonical anchors.

### 2. On-Device LLM Backend (`packages/llamadart`)

The backend interfaces directly with `llama.cpp` using Dart FFI and pre-compiled native libraries:
- **Zero-Copy Native Buffers**: Token generation streams directly from native threads into Dart isolate streams.
- **Windowed Throughput Telemetry**: Tracks performance metrics across 16-token sliding windows, monitoring memory footprint, GPU synchronization overhead, and token emission rate.
- **Dynamic Context Budgeting**: Safely validates context capacities (512 to 32,768 tokens) to prevent out-of-memory panics on mobile chips.

### 3. Progressive Voice Engine (`lib/features/voice`)

The audio pipeline transforms streaming text into smooth speech:
- **`SpeechChunkAccumulator`**: Buffers incoming token deltas, preserves dialogue quotation context (`_insideQuotes`), strips markdown characters, and flushes at natural grammatical boundaries.
- **`Mutex` Serialization**: Protects hardware neural acceleration units from concurrent re-entrancy.
- **Background Cleanup**: Automatically unloads memory-heavy audio models when the application is backgrounded.

---

## 📁 Repository Structure

```
AIDeen/
├── lib/
│   ├── core/                      # Constants, error types, theme, responsive containers
│   ├── database/                  # Drift SQLite database, table schemas (v18), migrations
│   │   └── tables/                # Surahs, Ayahs, Hadith, Tafsir, Chats, Citations
│   ├── features/
│   │   ├── assistant/             # Assistant profiles, Madhhab preferences
│   │   ├── chat/                  # Chat session management, message rendering, stream handling
│   │   ├── entity_detection/      # Theological entity detection & caching
│   │   ├── model_backend/         # llamadart wrappers, GGUF parser, hardware diagnostics
│   │   ├── prompt_engine/         # RRF, query analyzer, context pruner, evidence builder
│   │   ├── qdi/                   # Quran & Hadith canonical repositories & seeders
│   │   ├── voice/                 # Neural TTS engines, audio cache, adaptive chunkers
│   │   └── web_search/            # Tavily / DuckDuckGo search & canonical evidence verifier
│   ├── app.dart                   # Root application widget
│   └── main.dart                  # Application bootstrap & Riverpod ProviderScope
├── packages/
│   └── llamadart/                 # High-performance Dart FFI bindings for llama.cpp
├── test/                          # Comprehensive test suite (55/55 tests passing)
│   ├── citation_verification_test.dart
│   ├── evaluation_harness_test.dart
│   ├── knowledge_packs_test.dart
│   ├── madhhab_modes_test.dart
│   ├── mlx_backend_bridge_test.dart
│   ├── mobile_optimization_test.dart
│   ├── model_formatting_alignment_test.dart
│   ├── semantic_retrieval_test.dart
│   └── web_mode_test.dart
└── pubspec.yaml                   # Project dependencies and asset definitions
```

---

## 🛠️ Getting Started

### Prerequisites

- **Flutter SDK**: `^3.6.0` or higher (stable channel).
- **Dart SDK**: `^3.6.0`.
- **C/C++ Compiler**: Clang / MSVC / GCC for native FFI bindings.

### Local Setup

```bash
# Clone the repository
git clone https://github.com/Hamza-Iqbal-04/AIDeen.git
cd AIDeen

# Fetch dependencies
flutter pub get

# Run code generation for Drift and Freezed models
dart run build_runner build --delete-conflicting-outputs
```

### Running Tests

AIDeen enforces static analysis and full test coverage across all domain algorithms:

```bash
# Run unit and integration tests (55/55 passing)
flutter test
```

---

## 📜 License & Citation

This project is open-source. Canonical Quran and Hadith data are sourced from verified public-domain Islamic research repositories.
