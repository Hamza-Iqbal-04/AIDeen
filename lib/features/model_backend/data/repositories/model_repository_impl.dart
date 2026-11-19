import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../../../core/constants/app_constants.dart';
import '../../../../database/app_database.dart';
import '../../domain/entities/model_info.dart';
import '../../domain/entities/model_settings.dart';
import '../../domain/entities/sampling_params.dart';
import '../../domain/repositories/model_repository.dart';
import '../datasources/llama_cpp_datasource.dart';
import '../datasources/model_discovery_service.dart';
import '../../domain/entities/prompt_format.dart';

class ModelRepositoryImpl implements ModelRepository {
  final ModelDiscoveryService _discoveryService;
  final LlamaCppDatasource _datasource;
  final AppDatabase _db;

  ModelInfo? _activeModel;
  bool _isLoaded = false;
  GenerationOwner _currentOwner = GenerationOwner.none;
  String? _lastLoadTraceReport;

  ModelRepositoryImpl({
    required ModelDiscoveryService discoveryService,
    required LlamaCppDatasource datasource,
    required AppDatabase db,
  })  : _discoveryService = discoveryService,
        _datasource = datasource,
        _db = db;

  @override
  ModelInfo? get activeModel => _activeModel;

  @override
  bool get isLoaded => _isLoaded;

  @override
  String? get lastLoadTraceReport => _lastLoadTraceReport ?? _datasource.lastLoadTraceReport;

  @override
  Map<String, dynamic>? get lastContextDiagnostics => _datasource.lastContextDiagnostics;

  @override
  bool get isGenerating => _datasource.isGenerating;

  @override
  GenerationOwner get currentOwner => _currentOwner;

  ModelConfigsTableData? _findMatchingConfig(List<ModelConfigsTableData> configs, String targetPath) {
    for (final c in configs) {
      if (c.id == targetPath || c.modelPath == targetPath) {
        return c;
      }
    }
    final targetBase = p.basename(targetPath);
    if (targetBase.isNotEmpty) {
      for (final c in configs) {
        if (p.basename(c.id) == targetBase || p.basename(c.modelPath) == targetBase) {
          return c;
        }
      }
    }
    return null;
  }

  @override
  Future<List<ModelInfo>> discoverModels() async {
    final rawModels = await _discoveryService.discover();
    final configs = await _db.select(_db.modelConfigsTable).get();
    
    return rawModels.map((m) {
      final config = _findMatchingConfig(configs, m.path);
      if (config != null) {
        PromptFormat? override;
        if (config.promptFormatOverride != null) {
          override = PromptFormat.values.firstWhere(
            (e) => e.name == config.promptFormatOverride,
            orElse: () => PromptFormat.unknown,
          );
        }
        final bool isSavedCtxValid = config.contextSize >= 512 && config.contextSize <= 32768;
        return m.copyWith(
          contextSize: isSavedCtxValid ? config.contextSize : m.contextSize,
          promptFormatOverride: override,
          customPromptTemplate: config.customPromptTemplate,
        );
      }
      return m;
    }).toList();
  }

  @override
  Future<ModelProfile> getModelProfile(String path) async {
    final list = await discoverModels();
    final modelInfo = list.firstWhere(
      (m) => m.path == path || p.basename(m.path) == p.basename(path),
      orElse: () => ModelInfo(
        path: path,
        name: p.basenameWithoutExtension(path),
        fileSize: 0,
        quantization: 'Unknown',
        contextSize: AppConstants.defaultContextSize,
      ),
    );

    final configs = await _db.select(_db.modelConfigsTable).get();
    final row = _findMatchingConfig(configs, path);
    if (row != null) {
      // If the row was saved under an older container UUID path, update it in place to the current active path
      if (row.id != path || row.modelPath != path) {
        try {
          await (_db.delete(_db.modelConfigsTable)..where((t) => t.id.equals(row.id))).go();
          await _db.into(_db.modelConfigsTable).insertOnConflictUpdate(
            row.toCompanion(true).copyWith(
              id: drift.Value(path),
              modelPath: drift.Value(path),
              updatedAt: drift.Value(DateTime.now()),
            ),
          );
        } catch (_) {}
      }

      // Validate row.contextSize:
      // Valid user context size is between 512 and 32768 tokens.
      // If row.contextSize was corrupted by previous bug (e.g. 131072) or <= 0,
      // fallback to conservative AppConstants.defaultContextSize (4096).
      // Valid user settings (e.g. 2048, 4096, 5629, 8192, 16384) are preserved!
      final bool isSavedCtxValid = row.contextSize >= 512 && row.contextSize <= 32768;
      final int resolvedContext = isSavedCtxValid
          ? row.contextSize
          : ((modelInfo.contextSize >= 512 && modelInfo.contextSize <= 32768)
              ? modelInfo.contextSize
              : AppConstants.defaultContextSize);

      final settings = ModelSettings(
        contextSize: resolvedContext,
        threads: row.threads > 0 ? row.threads : 4,
        batchSize: row.batchSize > 0 ? row.batchSize : 512,
        gpuLayers: row.gpuLayers >= 0 ? row.gpuLayers : AppConstants.defaultGpuLayers,
      );
      SamplingParams sampling;
      try {
        if (row.samplingJson.isNotEmpty && row.samplingJson != '{}') {
          final jsonMap = jsonDecode(row.samplingJson);
          if (jsonMap is Map<String, dynamic>) {
            sampling = SamplingParams.fromJson(jsonMap);
          } else {
            sampling = const SamplingParams();
          }
        } else {
          sampling = const SamplingParams();
        }
      } catch (_) {
        sampling = const SamplingParams();
      }
      return ModelProfile(
        modelInfo: modelInfo.copyWith(
          contextSize: settings.contextSize,
          promptFormatOverride: row.promptFormatOverride != null
              ? PromptFormat.values.firstWhere((e) => e.name == row.promptFormatOverride, orElse: () => PromptFormat.unknown)
              : modelInfo.promptFormatOverride,
          customPromptTemplate: row.customPromptTemplate ?? modelInfo.customPromptTemplate,
        ),
        settings: settings,
        samplingParams: sampling,
      );
    } else {
      final int resolvedContext = (modelInfo.contextSize >= 512 && modelInfo.contextSize <= 32768)
          ? modelInfo.contextSize
          : AppConstants.defaultContextSize;
      final settings = ModelSettings(contextSize: resolvedContext);
      final sampling = const SamplingParams();
      return ModelProfile(
        modelInfo: modelInfo.copyWith(contextSize: resolvedContext),
        settings: settings,
        samplingParams: sampling,
      );
    }
  }

  @override
  Future<void> saveModelProfile(
    String path, {
    ModelSettings? settings,
    SamplingParams? samplingParams,
    PromptFormat? promptFormatOverride,
    String? customPromptTemplate,
  }) async {
    final configs = await _db.select(_db.modelConfigsTable).get();
    final existing = _findMatchingConfig(configs, path);
    
    final int rawContext = settings?.contextSize ?? existing?.contextSize ?? AppConstants.defaultContextSize;
    final int contextSize = (rawContext >= 512 && rawContext <= 32768)
        ? rawContext
        : AppConstants.defaultContextSize;
    final int threads = settings?.threads ?? existing?.threads ?? 4;
    final int batchSize = settings?.batchSize ?? existing?.batchSize ?? 512;
    final int gpuLayers = settings?.gpuLayers ?? existing?.gpuLayers ?? AppConstants.defaultGpuLayers;

    String samplingJson = existing?.samplingJson ?? '{}';
    if (samplingParams != null) {
      try {
        samplingJson = jsonEncode(samplingParams.toJson());
      } catch (_) {}
    }

    final String? formatName = promptFormatOverride != null
        ? promptFormatOverride.name
        : existing?.promptFormatOverride;
    final String? templateStr = customPromptTemplate ?? existing?.customPromptTemplate;

    // If an existing row had a different id (e.g. from an older iOS container UUID), clean it up
    if (existing != null && existing.id != path) {
      try {
        await (_db.delete(_db.modelConfigsTable)..where((t) => t.id.equals(existing.id))).go();
      } catch (_) {}
    }

    await _db.into(_db.modelConfigsTable).insertOnConflictUpdate(
      ModelConfigsTableCompanion.insert(
        id: path,
        modelPath: path,
        contextSize: contextSize,
        threads: threads,
        batchSize: batchSize,
        gpuLayers: gpuLayers,
        samplingJson: samplingJson,
        promptFormatOverride: drift.Value(formatName),
        customPromptTemplate: drift.Value(templateStr),
        updatedAt: DateTime.now(),
      ),
    );

    if (_activeModel != null && (_activeModel!.path == path || p.basename(_activeModel!.path) == p.basename(path))) {
      PromptFormat? activeOverride;
      if (formatName != null) {
        activeOverride = PromptFormat.values.firstWhere(
          (e) => e.name == formatName,
          orElse: () => PromptFormat.unknown,
        );
      }
      _activeModel = _activeModel!.copyWith(
        contextSize: contextSize,
        promptFormatOverride: activeOverride,
        customPromptTemplate: templateStr,
      );
    }
  }

  @override
  Future<void> updateModelConfig(ModelInfo modelInfo) async {
    final configs = await _db.select(_db.modelConfigsTable).get();
    final existing = _findMatchingConfig(configs, modelInfo.path);
    final currentSettings = existing != null
        ? ModelSettings(
            contextSize: modelInfo.contextSize,
            threads: existing.threads,
            batchSize: existing.batchSize,
            gpuLayers: existing.gpuLayers,
          )
        : ModelSettings(contextSize: modelInfo.contextSize);
    await saveModelProfile(
      modelInfo.path,
      settings: currentSettings,
      promptFormatOverride: modelInfo.promptFormatOverride,
      customPromptTemplate: modelInfo.customPromptTemplate,
    );
  }

  @override
  Future<ModelProfile> loadModel(String path, {ModelSettings? settings, SamplingParams? samplingParams}) async {
    final configs = await _db.select(_db.modelConfigsTable).get();
    final existingRow = _findMatchingConfig(configs, path);
    
    // 1. Inspect and log the existing model_configs_table row before loading
    final preLoadLog =
        '══════════════════════════════════════════════\n'
        'PRE-LOAD PERSISTED SQLITE PROFILE AUDIT\n'
        '══════════════════════════════════════════════\n'
        'Model Path: $path\n'
        'Persisted Row Exists: ${existingRow != null}\n'
        'context_size: ${existingRow?.contextSize}\n'
        'threads: ${existingRow?.threads}\n'
        'batch_size: ${existingRow?.batchSize}\n'
        'gpu_layers: ${existingRow?.gpuLayers}\n'
        'sampling_json: ${existingRow?.samplingJson}\n'
        'prompt_format_override: ${existingRow?.promptFormatOverride}\n'
        'custom_prompt_template: ${existingRow?.customPromptTemplate}\n'
        'updated_at: ${existingRow?.updatedAt.toIso8601String()}\n'
        'Timestamp: ${DateTime.now().toIso8601String()}\n'
        '══════════════════════════════════════════════';
    print(preLoadLog);
    await _appLog(preLoadLog);

    final profile = await getModelProfile(path);
    ModelSettings effectiveSettings = profile.settings;
    SamplingParams effectiveSampling = profile.samplingParams;
    ModelInfo effectiveModelInfo = profile.modelInfo;

    // If explicit settings are provided, they take precedence over the saved DB profile.
    if (settings != null) {
      effectiveSettings = effectiveSettings.copyWith(
        contextSize: settings.contextSize > 0 ? settings.contextSize : effectiveSettings.contextSize,
        threads: settings.threads > 0 ? settings.threads : effectiveSettings.threads,
        batchSize: settings.batchSize > 0 ? settings.batchSize : effectiveSettings.batchSize,
        gpuLayers: settings.gpuLayers >= 0 ? settings.gpuLayers : effectiveSettings.gpuLayers,
      );
      effectiveModelInfo = effectiveModelInfo.copyWith(contextSize: effectiveSettings.contextSize);
    }
    if (samplingParams != null) {
      effectiveSampling = samplingParams;
    }

    // Pre-flight context validation before allocating native context or resetting active model:
    if (effectiveSettings.contextSize < 512 || effectiveSettings.contextSize > 32768) {
      throw ArgumentError(
        'Invalid or unsafe context size: ${effectiveSettings.contextSize} tokens. '
        'Context size must be between 512 and 32768 tokens (recommended: 4096). '
        'Please adjust the slider to a supported value before loading.',
      );
    }

    final repoTrace =
        '══════════════════════════════════════════════\n'
        'MODEL REPOSITORY — LOAD MODEL TRACE\n'
        '══════════════════════════════════════════════\n'
        'Model Path: $path\n'
        'Boundary 2 [incoming settings?.contextSize]: ${settings?.contextSize}\n'
        'Boundary 2 [saved profile.settings.contextSize]: ${profile.settings.contextSize}\n'
        'Boundary 2 [effectiveSettings.contextSize]: ${effectiveSettings.contextSize}\n'
        'Boundary 2 [effectiveModelInfo.contextSize]: ${effectiveModelInfo.contextSize}\n'
        'Timestamp: ${DateTime.now().toIso8601String()}\n'
        '══════════════════════════════════════════════';
    print(repoTrace);
    await _appLog(repoTrace);

    // Validation passed, reset loaded state and proceed to load native engine
    _isLoaded = false;
    _activeModel = null;

    // Load into datasource before persisting unverified settings to SQLite.
    // If the native engine fails (e.g. Jetsam OOM on oversized context), the previous valid configuration is preserved.
    await _datasource.load(path, effectiveSettings, effectiveSampling);
    
    _activeModel = effectiveModelInfo;
    _isLoaded = true;

    // Persist defaults on first load, or persist explicit override settings ONLY on successful load
    if (existingRow == null || settings != null || samplingParams != null) {
      await saveModelProfile(
        path,
        settings: effectiveSettings,
        samplingParams: effectiveSampling,
        promptFormatOverride: effectiveModelInfo.promptFormatOverride,
        customPromptTemplate: effectiveModelInfo.customPromptTemplate,
      );
    }

    final diag = _datasource.lastContextDiagnostics;
    int nativeCtx = 0;
    try {
      nativeCtx = await getContextSize();
    } catch (_) {}

    final completeLoadAudit =
        '${_datasource.lastLoadTraceReport ?? ""}\n\n'
        '══════════════════════════════════════════════\n'
        'CONTEXT SIZE PIPELINE TRACE — COMPLETE LOAD AUDIT (B1–B8)\n'
        '══════════════════════════════════════════════\n'
        'Model Path: $path\n'
        'Boundary 1 [incoming settings?.contextSize]: ${settings?.contextSize}\n'
        'Boundary 2 [saved DB profile.settings.contextSize]: ${profile.settings.contextSize}\n'
        'Boundary 2 [effectiveSettings.contextSize]: ${effectiveSettings.contextSize}\n'
        'Boundary 2 [effectiveModelInfo.contextSize]: ${effectiveModelInfo.contextSize}\n'
        'Boundary 3 [LlamaCppDatasource.load settings.contextSize]: ${_datasource.lastRequestedContextSize}\n'
        'Boundary 3 [ModelParams.contextSize passed to Engine]: ${_datasource.lastModelParamsContextSize}\n'
        'Boundary 4 [LlamaEngine modelParams.contextSize]: ${_datasource.lastModelParamsContextSize}\n'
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

    _lastLoadTraceReport = completeLoadAudit;
    print(completeLoadAudit);
    await _appLog(completeLoadAudit);

    return ModelProfile(
      modelInfo: effectiveModelInfo,
      settings: effectiveSettings,
      samplingParams: effectiveSampling,
    );
  }

  @override
  Future<void> unloadModel() async {
    await _datasource.unload();
    _activeModel = null;
    _isLoaded = false;
  }

  @override
  Stream<String> generate(String prompt, SamplingParams params, {List<String> stopSequences = const [], GenerationOwner owner = GenerationOwner.assistant}) {
    if (!_isLoaded) {
      return Stream.error(Exception('No model loaded. Call loadModel first.'));
    }

    if (_datasource.isGenerating) {
      if (owner == GenerationOwner.storyKnowledge && _currentOwner == GenerationOwner.assistant) {
        return Stream.error(GenerationPreemptedException('Inference engine is currently busy with Assistant. Story Knowledge skipped.'));
      }
      if (owner == GenerationOwner.assistant && _currentOwner == GenerationOwner.storyKnowledge) {
        // Preempt Story Knowledge
        _datasource.stop();
      }
    }

    _currentOwner = owner;

    final controller = StreamController<String>();
    
    _datasource.generate(prompt, params, stopSequences: stopSequences).listen(
      (data) {
        final text = data['text'] as String;
        if (text.isNotEmpty) {
          controller.add(text);
        }
      },
      onError: (err) {
        if (_currentOwner == owner) _currentOwner = GenerationOwner.none;
        controller.addError(err);
      },
      onDone: () {
        if (_currentOwner == owner) _currentOwner = GenerationOwner.none;
        controller.close();
      },
      cancelOnError: true,
    );

    return controller.stream;
  }

  @override
  Future<void> stopGeneration({GenerationOwner? owner}) async {
    if (owner != null && _currentOwner != owner) {
      return; // Ignore stop request if it's not from the current owner
    }
    await _datasource.stop();
    _currentOwner = GenerationOwner.none;
  }

  @override
  Future<List<int>> tokenize(String text) async {
    return _datasource.tokenize(text);
  }

  @override
  Future<String> detokenize(List<int> tokens) async {
    return _datasource.detokenize(tokens);
  }

  @override
  Future<int> countTokens(String text) async {
    if (text.isEmpty) return 0;
    final tokens = await tokenize(text);
    return tokens.length;
  }

  @override
  Future<String> getEosToken() => _datasource.getEosToken();

  @override
  Future<Map<String, dynamic>> getRawMetadata() => _datasource.getRawMetadata();

  @override
  Future<dynamic> getPerformanceContext() async {
    return await _datasource.getPerformanceContext();
  }

  @override
  Future<int> getContextSize() async {
    return await _datasource.getContextSize();
  }

  @override
  Future<Map<String, dynamic>?> inspectPersistedModelConfig(String path) async {
    final configs = await _db.select(_db.modelConfigsTable).get();
    final row = _findMatchingConfig(configs, path);
    if (row == null) return null;
    return {
      'id': row.id,
      'modelPath': row.modelPath,
      'contextSize': row.contextSize,
      'threads': row.threads,
      'batchSize': row.batchSize,
      'gpuLayers': row.gpuLayers,
      'samplingJson': row.samplingJson,
      'promptFormatOverride': row.promptFormatOverride,
      'customPromptTemplate': row.customPromptTemplate,
      'updatedAt': row.updatedAt.toIso8601String(),
    };
  }

  /// Deletes only the model profile row for [path]; all other tables are untouched.
  /// This is a surgical reset — it does NOT touch chats, messages, characters, or lorebooks.
  @override
  Future<void> clearModelProfile(String path) async {
    final configs = await _db.select(_db.modelConfigsTable).get();
    final targetBase = p.basename(path);
    final matching = configs.where((t) =>
      t.id == path ||
      t.modelPath == path ||
      (targetBase.isNotEmpty && (p.basename(t.id) == targetBase || p.basename(t.modelPath) == targetBase))
    ).toList();
    for (final row in matching) {
      await (_db.delete(_db.modelConfigsTable)..where((t) => t.id.equals(row.id))).go();
    }
  }

  @override
  Future<void> saveLastSelectedModelPath(String path) async {
    try {
      await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
        AppSettingsTableCompanion.insert(
          key: 'last_selected_model_path',
          value: path,
        ),
      );
    } catch (_) {}
  }

  @override
  Future<String?> getLastSelectedModelPath() async {
    try {
      final row = await (_db.select(_db.appSettingsTable)..where((t) => t.key.equals('last_selected_model_path'))).getSingleOrNull();
      return row?.value;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearLastSelectedModelPath() async {
    try {
      await (_db.delete(_db.appSettingsTable)..where((t) => t.key.equals('last_selected_model_path'))).go();
    } catch (_) {}
  }

  Future<void> _appLog(String message) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/inference_audit.log');
      await file.writeAsString(
        '${DateTime.now().toIso8601String()}: $message\n\n',
        mode: FileMode.append,
        flush: true,
      );
    } catch (_) {}
  }
}

