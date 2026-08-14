import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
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

  bool _isGenerating = false;
  bool get isGenerating => _isGenerating;

  /// Load (or reload) a model from [modelPath] with the given [settings].
  Future<void> load(String modelPath, ModelSettings settings, SamplingParams sampling) async {
    // Dispose any existing engine before loading a new model
    await unload();

    _engine = LlamaEngine(LlamaBackend());

    await _engine!.loadModel(
      modelPath,
      modelParams: ModelParams(
        contextSize: settings.contextSize,
        batchSize: settings.batchSize,
        gpuLayers: settings.gpuLayers,
        numberOfThreads: settings.threads,
        cacheTypeK: KvCacheType.q8_0,
        cacheTypeV: KvCacheType.q8_0,
      ),
    );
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
    );

    _generationSub = _engine!
        .generate(prompt, params: generationParams)
        .listen(
      (token) {
        if (tokensGenerated == 0) {
          tft = stopwatch.elapsedMilliseconds / 1000.0;
        }
        tokensGenerated++;
        controller.add({
          'text': token,
          'isDone': false,
          'contextLimitReached': false,
          'tft': tft,
          'tokensPerSecond': tokensGenerated /
              (stopwatch.elapsedMilliseconds / 1000.0 + 0.001),
        });
      },
      onError: (err) {
        _isGenerating = false;
        controller.addError(err);
        controller.close();
      },
      onDone: () {
        _isGenerating = false;
        controller.add({
          'text': '',
          'isDone': true,
          'contextLimitReached': false,
          'tft': tft,
          'tokensPerSecond': tokensGenerated /
              (stopwatch.elapsedMilliseconds / 1000.0 + 0.001),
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
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/inference_audit.log');
      await file.writeAsString('${DateTime.now()}: $message\n\n', mode: FileMode.append);
    } catch (_) {}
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
    await _engine?.dispose();
    _engine = null;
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


