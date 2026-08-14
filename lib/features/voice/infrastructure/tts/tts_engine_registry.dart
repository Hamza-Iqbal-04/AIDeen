import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'tts_engine.dart';
import 'pocket_tts/pocket_tts_coreml_runner.dart';

final ttsEngineRegistryProvider = Provider<TtsEngineRegistry>((ref) {
  final registry = TtsEngineRegistry();
  registry.register(PocketTtsCoremlRunner());
  return registry;
});

class TtsEngineRegistry {
  final Map<String, TtsEngine> _engines = {};

  void register(TtsEngine engine) => _engines[engine.engineId] = engine;

  TtsEngine? findEngine(String engineId) => _engines[engineId];

  TtsEngine get defaultEngine => _engines['pocket_tts_coreml'] ?? _engines.values.first;

  List<TtsEngine> get allEngines => _engines.values.toList();
}
