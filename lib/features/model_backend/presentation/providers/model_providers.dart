import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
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

    // Snapshot existing profile before attempting load ONLY if an existing profile actually exists in DB
    ModelProfile? previousWorkingProfile;
    try {
      final persisted = await _repository.inspectPersistedModelConfig(modelPath);
      if (persisted != null) {
        previousWorkingProfile = await _repository.getModelProfile(modelPath);
      }
    } catch (_) {}

    try {
      final profile = await _repository.loadModel(
        modelPath,
        settings: settings,
        samplingParams: sampling,
      );
      await _ref.read(selectedModelPathProvider.notifier).select(modelPath);
      state = LoadedModelState(
        activeModel: profile.modelInfo,
        isLoaded: true,
        isLoading: false,
      );
    } catch (e) {
      state = LoadedModelState(
        activeModel: _repository.activeModel,
        isLoaded: _repository.isLoaded,
        isLoading: false,
        error: e.toString(),
      );

      // On load failure, restore previous working profile so UI and SQLite preserve valid settings (e.g. 5629)
      if (previousWorkingProfile != null) {
        try {
          await _repository.saveModelProfile(
            modelPath,
            settings: previousWorkingProfile.settings,
            samplingParams: previousWorkingProfile.samplingParams,
            promptFormatOverride: previousWorkingProfile.modelInfo.promptFormatOverride,
            customPromptTemplate: previousWorkingProfile.modelInfo.customPromptTemplate,
          );
          _ref.read(modelSettingsProvider.notifier).setWithoutSaving(
            previousWorkingProfile.settings,
            targetModelPath: modelPath,
          );
          _ref.read(samplingParamsProvider.notifier).setWithoutSaving(
            previousWorkingProfile.samplingParams,
            targetModelPath: modelPath,
          );
        } catch (_) {}
      }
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
        activeModel: _repository.activeModel,
        isLoaded: _repository.isLoaded,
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

/// The currently selected model path for viewing/configuring in settings
class SelectedModelPathNotifier extends StateNotifier<String?> {
  final Ref _ref;

  SelectedModelPathNotifier(this._ref) : super(null);

  Future<void> select(String path) async {
    final repo = _ref.read(modelRepositoryProvider);

    // Load the model's saved profile from SQLite FIRST before setting target paths or notifying UI
    final profile = await repo.getModelProfile(path);
    if (!mounted) return;

    _ref.read(modelSettingsProvider.notifier).setWithoutSaving(profile.settings, targetModelPath: path);
    _ref.read(samplingParamsProvider.notifier).setWithoutSaving(profile.samplingParams, targetModelPath: path);
    state = path;

    // Persist this selection to AppSettingsTable via repository so the choice is remembered across sessions
    try {
      await repo.saveLastSelectedModelPath(path);
    } catch (_) {}
  }

  Future<void> initializeIfEmpty(List<ModelInfo> models) async {
    if (state != null || models.isEmpty) return;

    final repo = _ref.read(modelRepositoryProvider);
    final active = repo.activeModel;
    if (active != null) {
      final activeMatch = models.where(
        (m) => m.path == active.path || p.basename(m.path) == p.basename(active.path),
      ).firstOrNull;
      if (activeMatch != null) {
        await select(activeMatch.path);
        return;
      }
    }

    // Check if the user previously explicitly selected a model
    try {
      final savedPath = await repo.getLastSelectedModelPath();
      if (savedPath != null) {
        final match = models.where(
          (m) => m.path == savedPath || p.basename(m.path) == p.basename(savedPath),
        ).firstOrNull;
        if (match != null) {
          await select(match.path);
          return;
        }
      }
    } catch (_) {}

    // If no model is active and no previous selection exists,
    // DO NOT arbitrarily select models.first and claim it is selected or loaded!
    // Leave state as null until the user explicitly selects a model.
  }

  Future<void> clearIfMatches(String path) async {
    if (state == path || (state != null && p.basename(state!) == p.basename(path))) {
      state = null;
      try {
        final repo = _ref.read(modelRepositoryProvider);
        await repo.clearLastSelectedModelPath();
      } catch (_) {}
    }
  }
}

final selectedModelPathProvider = StateNotifierProvider<SelectedModelPathNotifier, String?>((ref) {
  return SelectedModelPathNotifier(ref);
});

class ModelSettingsNotifier extends StateNotifier<ModelSettings> {
  final Ref _ref;
  bool _isExplicitlySet = false;
  String? _targetModelPath;

  ModelSettingsNotifier(this._ref) : super(const ModelSettings());

  bool get isExplicitlySet => _isExplicitlySet;
  String? get targetModelPath => _targetModelPath;

  void setTargetModelPath(String? path) {
    _targetModelPath = path;
  }

  @override
  ModelSettings get state => super.state;

  @override
  set state(ModelSettings value) {
    _isExplicitlySet = true;
    if (super.state != value) {
      super.state = value;
      _autoSave();
    }
  }

  void setWithoutSaving(ModelSettings value, {String? targetModelPath}) {
    _isExplicitlySet = false;
    if (targetModelPath != null) {
      _targetModelPath = targetModelPath;
    }
    if (super.state != value) {
      super.state = value;
    }
  }

  void _autoSave() {
    final repo = _ref.read(modelRepositoryProvider);
    final targetPath = _targetModelPath ?? repo.activeModel?.path ?? _ref.read(selectedModelPathProvider);
    if (targetPath != null) {
      final samplingNotifier = _ref.read(samplingParamsProvider.notifier);
      final sampling = samplingNotifier.isExplicitlySet ? _ref.read(samplingParamsProvider) : null;
      final activeOverride = repo.activeModel?.path == targetPath || (repo.activeModel != null && p.basename(repo.activeModel!.path) == p.basename(targetPath))
          ? repo.activeModel?.promptFormatOverride
          : null;
      final activeTemplate = repo.activeModel?.path == targetPath || (repo.activeModel != null && p.basename(repo.activeModel!.path) == p.basename(targetPath))
          ? repo.activeModel?.customPromptTemplate
          : null;
      repo.saveModelProfile(
        targetPath,
        settings: state,
        samplingParams: sampling,
        promptFormatOverride: activeOverride,
        customPromptTemplate: activeTemplate,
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
  bool _isExplicitlySet = false;
  String? _targetModelPath;

  SamplingParamsNotifier(this._ref) : super(const SamplingParams());

  bool get isExplicitlySet => _isExplicitlySet;
  String? get targetModelPath => _targetModelPath;

  void setTargetModelPath(String? path) {
    _targetModelPath = path;
  }

  @override
  SamplingParams get state => super.state;

  @override
  set state(SamplingParams value) {
    _isExplicitlySet = true;
    if (super.state != value) {
      super.state = value;
      _autoSave();
    }
  }

  void setWithoutSaving(SamplingParams value, {String? targetModelPath}) {
    _isExplicitlySet = false;
    if (targetModelPath != null) {
      _targetModelPath = targetModelPath;
    }
    if (super.state != value) {
      super.state = value;
    }
  }

  void _autoSave() {
    final repo = _ref.read(modelRepositoryProvider);
    final targetPath = _targetModelPath ?? repo.activeModel?.path ?? _ref.read(selectedModelPathProvider);
    if (targetPath != null) {
      final settingsNotifier = _ref.read(modelSettingsProvider.notifier);
      final settings = settingsNotifier.isExplicitlySet ? _ref.read(modelSettingsProvider) : null;
      final activeOverride = repo.activeModel?.path == targetPath || (repo.activeModel != null && p.basename(repo.activeModel!.path) == p.basename(targetPath))
          ? repo.activeModel?.promptFormatOverride
          : null;
      final activeTemplate = repo.activeModel?.path == targetPath || (repo.activeModel != null && p.basename(repo.activeModel!.path) == p.basename(targetPath))
          ? repo.activeModel?.customPromptTemplate
          : null;
      repo.saveModelProfile(
        targetPath,
        settings: settings,
        samplingParams: state,
        promptFormatOverride: activeOverride,
        customPromptTemplate: activeTemplate,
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

/// Tracking stats for active model runs (TTFT, Tok/s, generated tokens, duration)
class InferenceStats {
  final double timeToFirstToken;
  final double tokensPerSecond;
  final int generatedTokens;
  final double totalElapsedSeconds;
  final double promptPrefillSeconds;
  final double windowTokensPerSecond;

  const InferenceStats({
    this.timeToFirstToken = 0.0,
    this.tokensPerSecond = 0.0,
    this.generatedTokens = 0,
    this.totalElapsedSeconds = 0.0,
    this.promptPrefillSeconds = 0.0,
    this.windowTokensPerSecond = 0.0,
  });
}

final inferenceStatsProvider = StateProvider<InferenceStats>((ref) {
  return const InferenceStats();
});

/// The user's roleplay persona name
final userNameProvider = StateProvider<String>((ref) {
  return 'User';
});
