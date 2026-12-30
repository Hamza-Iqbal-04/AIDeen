# AIDeen

AIDeen is an offline Islamic AI app built with Flutter and Dart. It runs quantized LLMs directly on the device through `llama.cpp` and pairs them with a local Quran and Hadith RAG pipeline stored in SQLite (Drift), so normal queries never leave the phone or laptop.

I built this because most AI chat wrappers send user questions to cloud APIs and make up citations. AIDeen keeps everything local by default, checks answers against local source tables before answering, and only hits the web if you explicitly turn web search on.

## What's inside

- **Local LLM inference (`packages/llamadart`)**: Dart FFI bindings around `llama.cpp`. Uses Metal on Apple devices and Vulkan or CPU elsewhere. Supports FlashAttention and quantized KV caching (`Q8_0` / `F16`) to cut RAM usage, and sets `streamBatchTokenThreshold: 1` so token/sec stats aren't skewed by batching or prompt prefill time (TTFT). Context sizes are clamped between 512 and 32,768 tokens.
- **Hybrid RAG and RRF (`lib/features/prompt_engine`, `lib/features/qdi`)**: Before building a prompt, the query analyzer pulls out explicit references (like `Quran 2:255` or `Bukhari 1`) and runs concurrent lookups across local full-text search, precomputed embeddings, and fiqh tables. Results are merged using Reciprocal Rank Fusion (`k = 60`) and trimmed by a context pruner so system instructions and direct citations don't get pushed out of the window.
- **Source checks and Madhhab handling**: Retrieved context is checked against the local database (114 Surahs / 6,236 Ayahs and Sahih Hadith collections). `ContradictionDetector` flags differences of opinion across Hanafi, Maliki, Shafi'i, and Hanbali rulings so they aren't flattened into a single answer. When web mode is enabled, `WebEvidenceVerifier` checks external snippets against local scripture before injecting them into the prompt.
- **Streaming TTS (`lib/features/voice`, `packages/pocket_tts_coreml`)**: `SpeechChunkAccumulator` buffers incoming tokens, skips markdown, and flushes at sentence breaks (or after a timeout) so speech plays while text is still generating. A mutex (`_synthesisMutex`) serializes native synthesis calls, and audio handles are dropped when the app backgrounds or hits memory pressure.
- **Scripture, prayer times, and local DB (`lib/database`, `lib/features/deen`, `lib/features/scripture`)**: Drift SQLite at schema version 18 covering Surahs, Ayahs, Hadith collections, Tafsir, chat history, entity caches, voice settings, and citations, plus offline prayer time calculations and reader screens.
- **Evaluation harness (`lib/features/evaluation`)**: Local tests and scoring scripts for checking citation accuracy, Madhhab comparison output, retrieval quality, and formatting alignment.

## Project layout

```text
lib/
  core/              shared constants, errors, layout helpers, theme
  database/          Drift SQLite schema (v18), generated code, tables
  features/
    assistant/       user preferences and Madhhab settings
    chat/            chat UI, session controllers, streaming state
    deen/            prayer times and daily utilities
    entity_detection/ reference/entity resolution and cache
    evaluation/      benchmarking and citation scoring
    hardware/        device capability and memory checks
    history/         saved sessions
    model_backend/   llamadart datasource and GGUF handling
    prompt_engine/   RRF, context pruning, citation and contradiction checks
    qdi/             Quran/Hadith database seeders and repositories
    scripture/       Surah reader and reference views
    session_stats/   tokens/sec and TTFT tracking
    settings/        app configuration
    voice/           streaming TTS and audio cache
    web_search/      optional web search and evidence verification
packages/
  llamadart/         embedded llama.cpp Dart FFI package
  pocket_tts_coreml/ Apple CoreML TTS plugin
docs/                TTS voice pipeline and format notes
test/                unit and harness tests (retrieval, evaluation, prayer times, web mode)
```

## Running locally

Requirements:
- Flutter and Dart (`sdk: ^3.11.5` in `pubspec.yaml`)
- C/C++ toolchain (Clang, MSVC, or GCC) for the native libraries
- Your own GGUF model file (not committed to git)

```bash
git clone https://github.com/Hamza-Iqbal-04/AIDeen.git
cd AIDeen
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
```

## License

MIT. Quran and Hadith source datasets come from public-domain archives.
