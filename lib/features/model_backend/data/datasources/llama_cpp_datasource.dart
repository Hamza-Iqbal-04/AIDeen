import 'dart:async';
import 'dart:io';
import 'package:llamadart/llamadart.dart';
import '../../domain/entities/model_settings.dart';
import '../../domain/entities/sampling_params.dart';

/// Datasource that wraps [llamadart]'s [LlamaEngine] for local inference.
///
/// Unlike the previous llama_cpp_dart datasource, llamadart ships pre-built
/// native binaries via Flutter native assets and works on Android without
/// any manual native library configuration.
class LlamaCppDatasource {
  LlamaEngine? _engine;
  StreamSubscription? _generationSub;
  int? _lastRequestedContextSize;
  int? _lastRequestedBatchSize;
  int? _lastModelParamsContextSize;
  String? _lastLoadTraceReport;
  Map<String, dynamic>? _lastContextDiagnostics;
  String? _loadedModelPath;

  bool _isGenerating = false;
  bool get isGenerating => _isGenerating;

  int? get lastRequestedContextSize => _lastRequestedContextSize;
  int? get lastRequestedBatchSize => _lastRequestedBatchSize;
  int? get lastModelParamsContextSize => _lastModelParamsContextSize;
  String? get loadedModelPath => _loadedModelPath;
  String? get lastLoadTraceReport => _lastLoadTraceReport;
  Map<String, dynamic>? get lastContextDiagnostics =>
      _lastContextDiagnostics ?? _engine?.lastContextDiagnostics;
  Map<String, dynamic>? get lastModelLoadDiagnostics =>
      _engine?.lastModelLoadDiagnostics;

  /// Load (or reload) a model from [modelPath] with the given [settings].
  Future<void> load(String modelPath, ModelSettings settings, SamplingParams sampling) async {
    print('[CONTEXT TRACE][LlamaCppDatasource.load] settings.contextSize=${settings.contextSize}, batchSize=${settings.batchSize}, gpuLayers=${settings.gpuLayers}');
    if (settings.contextSize < 512 || settings.contextSize > 32768) {
      throw ArgumentError(
        'Unsafe or unsupported context size: ${settings.contextSize} tokens. '
        'Must be between 512 and 32768 tokens to prevent out-of-memory crashes.',
      );
    }
    // Dispose any existing engine before loading a new model
    await unload();
    // Allow iOS Metal runtime and Mach VM pages from the previous model to drain
    await Future.delayed(const Duration(milliseconds: 150));

    _lastRequestedContextSize = settings.contextSize;
    _lastRequestedBatchSize = settings.batchSize;
    _loadedModelPath = modelPath;

    final engine = LlamaEngine(LlamaBackend());

    final modelParams = ModelParams(
      contextSize: settings.contextSize,
      batchSize: settings.batchSize,
      gpuLayers: settings.gpuLayers,
      numberOfThreads: settings.threads,
      flashAttention: (Platform.isIOS || Platform.isMacOS)
          ? FlashAttention.enabled
          : FlashAttention.auto,
      cacheTypeK: (Platform.isIOS || Platform.isMacOS)
          ? KvCacheType.f16
          : KvCacheType.q8_0,
      cacheTypeV: (Platform.isIOS || Platform.isMacOS)
          ? KvCacheType.f16
          : KvCacheType.q8_0,
      preferredBackend: (Platform.isIOS || Platform.isMacOS)
          ? GpuBackend.metal
          : GpuBackend.auto,
    );
    _lastModelParamsContextSize = modelParams.contextSize;
    print('[CONTEXT TRACE][LlamaCppDatasource.load] created ModelParams.contextSize=${modelParams.contextSize}, gpuLayers=${modelParams.gpuLayers}, preferredBackend=${modelParams.preferredBackend}, flashAttention=${modelParams.flashAttention}');

    final loadStopwatch = Stopwatch()..start();
    try {
      await engine.loadModel(
        modelPath,
        modelParams: modelParams,
      );
      loadStopwatch.stop();
      _engine = engine;
    } catch (e) {
      loadStopwatch.stop();
      await engine.dispose();
      rethrow;
    }

    final diag = _engine?.lastContextDiagnostics;
    final loadDiag = _engine?.lastModelLoadDiagnostics;
    _lastContextDiagnostics = diag;
    int nativeCtx = 0;
    try {
      nativeCtx = await getContextSize();
    } catch (_) {}

    final regDevs = (loadDiag?["registeredDevices"] as List?)?.join(", ") ?? "none";
    final availBackends = (loadDiag?["availableBackends"] as List?)?.join(", ") ?? "none";
    final logWarnings = (loadDiag?["logWarnings"] as List?)?.isNotEmpty == true
        ? (loadDiag!["logWarnings"] as List).join(" | ")
        : "none";
    final nativeLogsSample = (loadDiag?["nativeLogs"] as List?)
            ?.where((l) => (l as String).trim().isNotEmpty)
            .take(15)
            .map((l) => (l as String).trim())
            .join("\n  ") ??
        "none";

    final metalDevStr = loadDiag?["metalDevice"]?.toString().trim();
    final metalDevDisplay = (metalDevStr != null && metalDevStr.isNotEmpty) ? metalDevStr : "none";

    final loadTraceReport =
        '══════════════════════════════════════════════\n'
        'HARDWARE ACCELERATION & MODEL LOAD AUDIT\n'
        '══════════════════════════════════════════════\n'
        'Model Path: $modelPath\n'
        'Backend Resolved: ${loadDiag?["resolvedBackend"] ?? "auto"}\n'
        'Registered Devices: $regDevs\n'
        'Available Backends: $availBackends\n'
        'Metal Device: $metalDevDisplay\n'
        'Requested GPU Layers: ${settings.gpuLayers}\n'
        'Resolved GPU Layers: ${loadDiag?["resolvedGpuLayers"] ?? settings.gpuLayers}\n'
        'Actual Offloaded Layers: ${loadDiag?["actualOffloadedLayers"] ?? "unknown"}\n'
        'Offload Summary: ${loadDiag?["offloadSummary"] ?? "unknown"}\n'
        'Forced CPU Fallback: ${loadDiag?["forcedCpuFallback"] ?? false}\n'
        'Load Duration: ${loadStopwatch.elapsedMilliseconds} ms\n'
        'mmap Virtual Allocation: ${loadDiag?["useMmap"] ?? true} (Note: ${loadStopwatch.elapsedMilliseconds}ms measures mmap virtual mapping & GGUF header parse, NOT full flash-to-RAM loading)\n'
        'Native Log Warnings: $logWarnings\n'
        'Native Load Logs (Sample):\n  $nativeLogsSample\n'
        'KV Cache: K=${modelParams.cacheTypeK.name}, V=${modelParams.cacheTypeV.name}\n'
        'Flash Attention Requested: ${modelParams.flashAttention.name}\n'
        'Flash Attention Resolved: ${diag?["flashAttnTypeName"] ?? "unknown"} (code: ${diag?["flashAttnTypeInt"] ?? "unknown"})\n'
        'Logical Batch Size (n_batch): ${diag?["nBatch"] ?? settings.batchSize}\n'
        'Physical Micro-Batch (n_ubatch): ${diag?["nUbatch"] ?? "unknown"}\n'
        'Context Offload KQV: ${diag?["offloadKqv"] ?? "unknown"}\n'
        'Context Op Offload: ${diag?["opOffload"] ?? "unknown"}\n'
        'Context Size: ${settings.contextSize}\n'
        'Batch Size: ${settings.batchSize}\n'
        'Threads: ${settings.threads}\n'
        'Boundary 3 [LlamaCppDatasource.load settings.contextSize]: ${settings.contextSize}\n'
        'Boundary 3 [ModelParams.contextSize passed to Engine]: ${modelParams.contextSize}\n'
        'Boundary 4 [LlamaEngine modelParams.contextSize]: ${modelParams.contextSize}\n'
        'Boundary 5 [Native Backend contextCreate]: ${diag?["paramsContextSize"] ?? "unknown"}\n'
        'Boundary 6 [LlamaCppService defaultNCtx]: ${diag?["defaultNCtx"] ?? "unknown"}\n'
        'Boundary 6 [LlamaCppService modelNCtxTrain]: ${diag?["modelNCtxTrain"] ?? "unknown"}\n'
        'Boundary 6 [LlamaCppService calculated nCtx]: ${diag?["calculatedNCtx"] ?? "unknown"}\n'
        'Boundary 7 [ctxParams.n_ctx immediate after assign]: ${diag?["nCtxImmediatelyAfterAssign"] ?? "unknown"}\n'
        'Boundary 7 [ctxParams.n_ctx pre-applyContextParams]: ${diag?["nCtxBeforeApplyContextParams"] ?? "unknown"}\n'
        'Boundary 7 [ctxParams.n_ctx post-applyContextParams]: ${diag?["nCtxAfterApplyContextParams"] ?? "unknown"}\n'
        'Boundary 7 [ctxParams.n_ctx pre-llama_init_from_model]: ${diag?["nCtxBeforeInitFromModel"] ?? "unknown"}\n'
        'Boundary 8 [llama_n_ctx post-init]: ${diag?["nativeNCtxImmediatelyAfterInit"] ?? "unknown"}\n'
        'Boundary 8 [getContextSize after load]: $nativeCtx\n'
        'Timestamp: ${DateTime.now().toIso8601String()}\n'
        '══════════════════════════════════════════════';

    _lastLoadTraceReport = loadTraceReport;
    print(loadTraceReport);
    await _appLog(loadTraceReport);
  }

  /// Stream raw text tokens for [prompt] using the given sampling [params].
  Stream<Map<String, dynamic>> generate(String prompt, SamplingParams params, {List<String> stopSequences = const []}) {
    if (_engine == null) {
      return Stream.error(Exception('Model not loaded. Call load() first.'));
    }

    _isGenerating = true;
    final controller = StreamController<Map<String, dynamic>>();

    final stopwatch = Stopwatch()..start();
    int tokensGenerated = 0;
    int firstTokenMs = 0;
    double tft = 0.0;

    final generationParams = GenerationParams(
      maxTokens: params.maxTokens,
      temp: params.temperature,
      topP: params.topP,
      topK: params.topK,
      minP: params.minP,
      penalty: params.repeatPenalty,
      seed: params.seed >= 0 ? params.seed : null,
      stopSequences: stopSequences,
      preservedTokens: stopSequences,
      streamBatchTokenThreshold: 1,
      streamBatchByteThreshold: 0,
    );

    _generationSub = _engine!
        .generate(prompt, params: generationParams)
        .listen(
      (token) {
        if (tokensGenerated == 0) {
          firstTokenMs = stopwatch.elapsedMilliseconds;
          tft = firstTokenMs / 1000.0;
        }
        tokensGenerated++;
        final decodeElapsedMs = stopwatch.elapsedMilliseconds - firstTokenMs;
        final decodeTps = (tokensGenerated > 1 && decodeElapsedMs > 0)
            ? (tokensGenerated - 1) / (decodeElapsedMs / 1000.0)
            : (tokensGenerated / (stopwatch.elapsedMilliseconds / 1000.0 + 0.001));

        controller.add({
          'text': token,
          'isDone': false,
          'contextLimitReached': false,
          'tft': tft,
          'tokensPerSecond': decodeTps,
          'generatedTokens': tokensGenerated,
          'decodeElapsedMs': decodeElapsedMs,
          'totalElapsedMs': stopwatch.elapsedMilliseconds,
        });
      },
      onError: (err, stack) {
        _isGenerating = false;
        controller.addError(err, stack);
        controller.close();
      },
      onDone: () {
        _isGenerating = false;
        final decodeElapsedMs = stopwatch.elapsedMilliseconds - firstTokenMs;
        final decodeTps = (tokensGenerated > 1 && decodeElapsedMs > 0)
            ? (tokensGenerated - 1) / (decodeElapsedMs / 1000.0)
            : (tokensGenerated / (stopwatch.elapsedMilliseconds / 1000.0 + 0.001));

        controller.add({
          'text': '',
          'isDone': true,
          'contextLimitReached': false,
          'tft': tft,
          'tokensPerSecond': decodeTps,
          'generatedTokens': tokensGenerated,
          'decodeElapsedMs': decodeElapsedMs,
          'totalElapsedMs': stopwatch.elapsedMilliseconds,
        });
        controller.close();
      },
      cancelOnError: true,
    );

    return controller.stream;
  }

  /// Stop any currently running generation.
  Future<void> stop() async {
    await _generationSub?.cancel();
    _generationSub = null;
    _isGenerating = false;
  }

  Future<void> _appLog(String message) async {
  }

  /// Retrieve the EOS token string from the loaded model's metadata.
  Future<String> getEosToken() async {
    if (_engine == null) return '';
    try {
      final metadata = await _engine!.getMetadata();
      var rawEos = metadata['tokenizer.ggml.eos_token'];
      if (rawEos == null || rawEos.toString().isEmpty) {
        final eosId = metadata['tokenizer.ggml.eos_token_id'];
        if (eosId != null) {
          final int? id = eosId is int ? (eosId as int) : int.tryParse(eosId.toString());
          if (id != null && id >= 0) {
            rawEos = await _engine!.detokenize([id], special: true);
          }
        }
      }
      await _appLog('Raw GGUF eos_token metadata value: $rawEos (Type: ${rawEos.runtimeType})');
      return rawEos?.toString() ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Retrieve the raw metadata map from the engine.
  Future<Map<String, dynamic>> getRawMetadata() async {
    if (_engine == null) return {};
    try {
      return await _engine!.getMetadata();
    } catch (_) {
      return {};
    }
  }

  /// Tokenize [text] using the loaded model's vocabulary.
  Future<List<int>> tokenize(String text) async {
    if (_engine == null) {
      throw Exception('Model not loaded. Call load() first.');
    }
    return _engine!.tokenize(text);
  }

  /// Detokenize a list of [tokens] back to a string.
  Future<String> detokenize(List<int> tokens) async {
    if (_engine == null) {
      throw Exception('Model not loaded. Call load() first.');
    }
    return _engine!.detokenize(tokens);
  }

  /// Unload the model and free all resources.
  Future<void> unload() async {
    await stop();
    final engineToDispose = _engine;
    _engine = null;
    await engineToDispose?.dispose();
  }

  /// Dispose all resources (alias for unload).
  void dispose() {
    unawaited(unload());
  }

  Future<dynamic> getPerformanceContext() async {
    if (_engine == null) return null;
    return await _engine!.getPerformanceContext();
  }

  /// Returns the memory usage in bytes of the active model weights and context state.
  Future<({int modelBytes, int contextBytes})> getModelMemoryUsage() async {
    if (_engine == null) return (modelBytes: 0, contextBytes: 0);
    return await _engine!.getModelMemoryUsage();
  }

  /// Returns the configured context capacity in tokens.
  Future<int> getContextSize() async {
    if (_engine == null) return 0;
    return await _engine!.getContextSize();
  }

  /// Returns the active backend name (e.g. Metal, Vulkan, CPU).
  Future<String> getActiveBackendName() async {
    if (_engine == null) return 'No Model Loaded';
    try {
      return await _engine!.getBackendName();
    } catch (_) {
      return 'Native (GGUF)';
    }
  }
}


