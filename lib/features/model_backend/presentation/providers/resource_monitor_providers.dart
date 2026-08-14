import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/resource_monitor_service.dart';
import 'model_providers.dart';

final resourceMonitorServiceProvider = Provider<ResourceMonitorService>((ref) {
  final datasource = ref.watch(llamaCppDatasourceProvider);
  final service = ResourceMonitorService(datasource);
  ref.onDispose(() => service.dispose());
  return service;
});

final developerResourceStatsProvider = AutoDisposeStreamProvider<DeveloperResourceStats>((ref) {
  final service = ref.watch(resourceMonitorServiceProvider);
  final loadedState = ref.watch(loadedModelProvider);

  // Initial read for current generation status
  final initialIsGenerating = ref.read(isGeneratingProvider);
  final initialInferenceStats = ref.read(inferenceStatsProvider);
  service.recordGenerationProgress(
    tps: initialInferenceStats.tokensPerSecond,
    ttft: initialInferenceStats.timeToFirstToken,
    isGenerating: initialIsGenerating,
  );

  // Listen to volatile progress updates reactively without triggering provider rebuilds
  ref.listen<bool>(isGeneratingProvider, (_, isGenerating) {
    final inferenceStats = ref.read(inferenceStatsProvider);
    service.recordGenerationProgress(
      tps: inferenceStats.tokensPerSecond,
      ttft: inferenceStats.timeToFirstToken,
      isGenerating: isGenerating,
    );
  });

  ref.listen<InferenceStats>(inferenceStatsProvider, (_, inferenceStats) {
    final isGenerating = ref.read(isGeneratingProvider);
    service.recordGenerationProgress(
      tps: inferenceStats.tokensPerSecond,
      ttft: inferenceStats.timeToFirstToken,
      isGenerating: isGenerating,
    );
  });

  service.startMonitoring(activeModel: loadedState.activeModel);
  ref.onDispose(() => service.stopMonitoring());

  return service.statsStream;
});

final benchmarkHistoryProvider = Provider<List<GenerationBenchmarkRecord>>((ref) {
  final service = ref.watch(resourceMonitorServiceProvider);
  // Also watch stats provider so history updates reactively
  ref.watch(developerResourceStatsProvider);
  return service.currentStats.benchmarkHistory;
});

final resourceMonitorLogsProvider = Provider<List<String>>((ref) {
  final service = ref.watch(resourceMonitorServiceProvider);
  ref.watch(developerResourceStatsProvider);
  return service.diagnosticLogs;
});
