import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart' as drift;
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
  bool get isGenerating => _datasource.isGenerating;

  @override
  GenerationOwner get currentOwner => _currentOwner;

  @override
  Future<List<ModelInfo>> discoverModels() async {
    final rawModels = await _discoveryService.discover();
    final configs = await _db.select(_db.modelConfigsTable).get();
    
    return rawModels.map((m) {
      final config = configs.where((c) => c.id == m.path).firstOrNull;
      if (config != null) {
        PromptFormat? override;
        if (config.promptFormatOverride != null) {
          override = PromptFormat.values.firstWhere(
            (e) => e.name == config.promptFormatOverride,
            orElse: () => PromptFormat.unknown,
          );
        }
        return m.copyWith(
          contextSize: config.contextSize > 0 ? config.contextSize : m.contextSize,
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
      (m) => m.path == path,
      orElse: () => ModelInfo(
        path: path,
        name: path,
        fileSize: 0,
        quantization: 'Unknown',
        contextSize: 4096,
      ),
    );

    final row = await (_db.select(_db.modelConfigsTable)..where((t) => t.id.equals(path))).getSingleOrNull();
    if (row != null) {
      final settings = ModelSettings(
        contextSize: row.contextSize > 0 ? row.contextSize : modelInfo.contextSize,
        threads: row.threads > 0 ? row.threads : 4,
        batchSize: row.batchSize > 0 ? row.batchSize : 512,
        gpuLayers: row.gpuLayers >= 0 ? row.gpuLayers : 0,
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
      final settings = ModelSettings(contextSize: modelInfo.contextSize);
      final sampling = const SamplingParams();
      return ModelProfile(
        modelInfo: modelInfo,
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
    final existing = await (_db.select(_db.modelConfigsTable)..where((t) => t.id.equals(path))).getSingleOrNull();
    
    final int contextSize = settings?.contextSize ?? existing?.contextSize ?? 4096;
    final int threads = settings?.threads ?? existing?.threads ?? 4;
    final int batchSize = settings?.batchSize ?? existing?.batchSize ?? 512;
    final int gpuLayers = settings?.gpuLayers ?? existing?.gpuLayers ?? 0;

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

    if (_activeModel?.path == path) {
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
    final existing = await (_db.select(_db.modelConfigsTable)..where((t) => t.id.equals(modelInfo.path))).getSingleOrNull();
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
    _isLoaded = false;
    _activeModel = null;
    
    final existingRow = await (_db.select(_db.modelConfigsTable)..where((t) => t.id.equals(path))).getSingleOrNull();
    
    final profile = await getModelProfile(path);
    ModelSettings effectiveSettings = profile.settings;
    SamplingParams effectiveSampling = profile.samplingParams;
    ModelInfo effectiveModelInfo = profile.modelInfo;

    // If model has never been loaded before, initialize and save defaults or provided fallbacks
    if (existingRow == null) {
      if (settings != null) {
        effectiveSettings = settings.copyWith(contextSize: settings.contextSize > 0 ? settings.contextSize : effectiveModelInfo.contextSize);
      }
      if (samplingParams != null) {
        effectiveSampling = samplingParams;
      }
      effectiveModelInfo = effectiveModelInfo.copyWith(contextSize: effectiveSettings.contextSize);
      await saveModelProfile(
        path,
        settings: effectiveSettings,
        samplingParams: effectiveSampling,
        promptFormatOverride: effectiveModelInfo.promptFormatOverride,
        customPromptTemplate: effectiveModelInfo.customPromptTemplate,
      );
    }

    // Load into datasource
    await _datasource.load(path, effectiveSettings, effectiveSampling);
    
    _activeModel = effectiveModelInfo;
    _isLoaded = true;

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
}

