import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../data/datasources/llama_cpp_datasource.dart';
import '../../data/datasources/model_discovery_service.dart';
import '../../data/repositories/model_repository_impl.dart';
import '../../domain/entities/model_info.dart';
import '../../domain/entities/model_settings.dart';
import '../../domain/entities/sampling_params.dart';
import '../../domain/repositories/model_repository.dart';

/// The FFI data source provider (isolate based)
final llamaCppDatasourceProvider = Provider<LlamaCppDatasource>((ref) {
  final datasource = LlamaCppDatasource();
  ref.onDispose(() => datasource.dispose());
  return datasource;
});

/// The Model Discovery Service provider
final modelDiscoveryServiceProvider = Provider<ModelDiscoveryService>((ref) {
  return ModelDiscoveryService();
});

/// The main Model Repository provider
final modelRepositoryProvider = Provider<ModelRepository>((ref) {
  final discoveryService = ref.watch(modelDiscoveryServiceProvider);
  final datasource = ref.watch(llamaCppDatasourceProvider);
  final db = ref.watch(databaseProvider);
  return ModelRepositoryImpl(
    discoveryService: discoveryService,
    datasource: datasource,
    db: db,
  );
});

/// List of discovered models on disk
final availableModelsProvider = FutureProvider<List<ModelInfo>>((ref) async {
  final repository = ref.watch(modelRepositoryProvider);
  // Periodically refresh when models are added/removed (we can trigger manual refreshes using ref.invalidate)
  return repository.discoverModels();
});

/// State of the currently loaded model
class LoadedModelState {
  final ModelInfo? activeModel;
  final bool isLoaded;
  final bool isLoading;
  final String? error;

  LoadedModelState({
    this.activeModel,
    this.isLoaded = false,
    this.isLoading = false,
    this.error,
  });

  LoadedModelState copyWith({
    ModelInfo? activeModel,
    bool? isLoaded,
    bool? isLoading,
    String? error,
  }) {
    return LoadedModelState(
      activeModel: activeModel ?? this.activeModel,
      isLoaded: isLoaded ?? this.isLoaded,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class LoadedModelNotifier extends StateNotifier<LoadedModelState> {
  final ModelRepository _repository;
  final Ref _ref;

  LoadedModelNotifier(this._repository, this._ref) : super(LoadedModelState(activeModel: _repository.activeModel, isLoaded: _repository.isLoaded));

  Future<void> load(String modelPath, {ModelSettings? settings, SamplingParams? sampling}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final profile = await _repository.loadModel(modelPath, settings: settings, samplingParams: sampling);
      _ref.read(modelSettingsProvider.notifier).setWithoutSaving(profile.settings);
      _ref.read(samplingParamsProvider.notifier).setWithoutSaving(profile.samplingParams);
      state = LoadedModelState(
        activeModel: profile.modelInfo,
        isLoaded: true,
        isLoading: false,
      );
    } catch (e) {
      state = LoadedModelState(
        activeModel: null,
        isLoaded: false,
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> unload() async {
    state = state.copyWith(isLoading: true);
    try {
      await _repository.unloadModel();
      state = LoadedModelState(
        activeModel: null,
        isLoaded: false,
        isLoading: false,
      );
    } catch (e) {
      state = LoadedModelState(
        activeModel: null,
        isLoaded: false,
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

/// Loaded model state notifier provider
final loadedModelProvider = StateNotifierProvider<LoadedModelNotifier, LoadedModelState>((ref) {
  final repository = ref.watch(modelRepositoryProvider);
  return LoadedModelNotifier(repository, ref);
});

class ModelSettingsNotifier extends StateNotifier<ModelSettings> {
  final Ref _ref;

  ModelSettingsNotifier(this._ref) : super(const ModelSettings());

  @override
  ModelSettings get state => super.state;

  @override
  set state(ModelSettings value) {
    if (super.state != value) {
      super.state = value;
      _autoSave();
    }
  }

  void setWithoutSaving(ModelSettings value) {
    if (super.state != value) {
      super.state = value;
    }
  }

  void _autoSave() {
    final repo = _ref.read(modelRepositoryProvider);
    if (repo.isLoaded && repo.activeModel != null) {
      final sampling = _ref.read(samplingParamsProvider);
      repo.saveModelProfile(
        repo.activeModel!.path,
        settings: state,
        samplingParams: sampling,
        promptFormatOverride: repo.activeModel!.promptFormatOverride,
        customPromptTemplate: repo.activeModel!.customPromptTemplate,
      );
    }
  }
}

/// Configured settings for the model
final modelSettingsProvider = StateNotifierProvider<ModelSettingsNotifier, ModelSettings>((ref) {
  return ModelSettingsNotifier(ref);
});

class SamplingParamsNotifier extends StateNotifier<SamplingParams> {
  final Ref _ref;

  SamplingParamsNotifier(this._ref) : super(const SamplingParams());

  @override
  SamplingParams get state => super.state;

  @override
  set state(SamplingParams value) {
    if (super.state != value) {
      super.state = value;
      _autoSave();
    }
  }

  void setWithoutSaving(SamplingParams value) {
    if (super.state != value) {
      super.state = value;
    }
  }

  void _autoSave() {
    final repo = _ref.read(modelRepositoryProvider);
    if (repo.isLoaded && repo.activeModel != null) {
      final settings = _ref.read(modelSettingsProvider);
      repo.saveModelProfile(
        repo.activeModel!.path,
        settings: settings,
        samplingParams: state,
        promptFormatOverride: repo.activeModel!.promptFormatOverride,
        customPromptTemplate: repo.activeModel!.customPromptTemplate,
      );
    }
  }
}

/// Active sampling parameters
final samplingParamsProvider = StateNotifierProvider<SamplingParamsNotifier, SamplingParams>((ref) {
  return SamplingParamsNotifier(ref);
});


/// Tracks if generation is running
final isGeneratingProvider = StateProvider<bool>((ref) {
  final datasource = ref.watch(llamaCppDatasourceProvider);
  return datasource.isGenerating;
});

/// Tracking stats for active model runs (TTFT, Tok/s)
class InferenceStats {
  final double timeToFirstToken;
  final double tokensPerSecond;

  const InferenceStats({
    this.timeToFirstToken = 0.0,
    this.tokensPerSecond = 0.0,
  });
}

final inferenceStatsProvider = StateProvider<InferenceStats>((ref) {
  return const InferenceStats();
});

/// The user's roleplay persona name
final userNameProvider = StateProvider<String>((ref) {
  return 'User';
});
