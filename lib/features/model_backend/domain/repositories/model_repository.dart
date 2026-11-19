import '../entities/model_info.dart';
import '../entities/model_settings.dart';
import '../entities/sampling_params.dart';
import '../entities/prompt_format.dart';

class ModelProfile {
  final ModelInfo modelInfo;
  final ModelSettings settings;
  final SamplingParams samplingParams;

  const ModelProfile({
    required this.modelInfo,
    required this.settings,
    required this.samplingParams,
  });
}

enum GenerationOwner {
  none,
  assistant,
  storyKnowledge,
}

class GenerationPreemptedException implements Exception {
  final String message;
  GenerationPreemptedException(this.message);
  @override
  String toString() => 'GenerationPreemptedException: $message';
}

abstract class ModelRepository {
  /// Scans the app Documents/Models folder and returns all discovered GGUF models.
  Future<List<ModelInfo>> discoverModels();

  /// Get the saved profile (or default) for a model without loading it into memory.
  Future<ModelProfile> getModelProfile(String path);

  /// Loads the GGUF model at [path] using restored per-model settings or provided fallbacks.
  Future<ModelProfile> loadModel(String path, {ModelSettings? settings, SamplingParams? samplingParams});

  /// Saves or updates the settings and sampling params profile for [path].
  Future<void> saveModelProfile(
    String path, {
    ModelSettings? settings,
    SamplingParams? samplingParams,
    PromptFormat? promptFormatOverride,
    String? customPromptTemplate,
  });

  /// Unloads the currently loaded model and frees resources.
  Future<void> unloadModel();

  /// Generates text from the loaded model based on [prompt] and [params].
  /// Returns a stream of generated token strings.
  /// Throws GenerationPreemptedException if the request is skipped due to ownership.
  Stream<String> generate(String prompt, SamplingParams params, {List<String> stopSequences = const [], GenerationOwner owner = GenerationOwner.assistant});

  /// Interrupts any ongoing text generation process. If [owner] is provided, only stops if it matches current owner.
  Future<void> stopGeneration({GenerationOwner? owner});

  /// Counts the number of tokens in the given [text].
  Future<int> countTokens(String text);

  /// Returns the EOS token string from the loaded model's metadata.
  Future<String> getEosToken();

  /// Returns the raw GGUF metadata map.
  Future<Map<String, dynamic>> getRawMetadata();

  /// Converts the given [text] to a list of token IDs.
  Future<List<int>> tokenize(String text);

  /// Converts a list of [tokens] back to a readable text string.
  Future<String> detokenize(List<int> tokens);

  /// The currently loaded model metadata, if any.
  ModelInfo? get activeModel;

  /// True if a model is loaded and ready for inference.
  bool get isLoaded;

  /// Returns true if the model is currently busy generating text.
  bool get isGenerating;

  /// The current owner of the generation session.
  GenerationOwner get currentOwner;

  /// Update the model configuration (e.g. prompt format override)
  Future<void> updateModelConfig(ModelInfo modelInfo);

  /// Returns native performance context data from the active inference engine.
  Future<dynamic> getPerformanceContext();

  /// Returns the configured context capacity in tokens.
  Future<int> getContextSize() async => 0;

  /// Returns the formatted load trace report captured during the most recent model load.
  String? get lastLoadTraceReport => null;

  /// Returns the raw context diagnostics map captured during the most recent model load.
  Map<String, dynamic>? get lastContextDiagnostics => null;

  /// Inspects the raw persisted database configuration for [path] without modifying it.
  Future<Map<String, dynamic>?> inspectPersistedModelConfig(String path) async => null;

  /// Backs up and clears only the model profile row for [path], leaving all other data untouched.
  Future<void> clearModelProfile(String path) async {}

  /// Persists the user's selected model path to app settings.
  Future<void> saveLastSelectedModelPath(String path) async {}

  /// Retrieves the user's last selected model path from app settings.
  Future<String?> getLastSelectedModelPath() async => null;

  /// Clears the last selected model path.
  Future<void> clearLastSelectedModelPath() async {}
}

