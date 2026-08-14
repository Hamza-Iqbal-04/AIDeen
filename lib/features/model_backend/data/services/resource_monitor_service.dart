import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../datasources/llama_cpp_datasource.dart';
import '../../domain/entities/model_info.dart';

class GenerationBenchmarkRecord {
  final DateTime timestamp;
  final double tokensPerSecond;
  final double timeToFirstTokenSeconds;
  final int peakMemoryBytes;
  final int promptTokens;
  final int generatedTokens;

  const GenerationBenchmarkRecord({
    required this.timestamp,
    required this.tokensPerSecond,
    required this.timeToFirstTokenSeconds,
    required this.peakMemoryBytes,
    this.promptTokens = 0,
    this.generatedTokens = 0,
  });
}

class DeveloperResourceStats {
  // Static / Model metrics
  final int ggufModelBytes;
  final int kvCacheStateBytes; // Context State (Serialized)
  final int currentContextTokens;
  final int maxContextTokens;

  // System memory metrics
  final int appResidentMemoryBytes;
  final int availableSystemMemoryBytes;
  final int totalPhysicalMemoryBytes;
  final int peakRamSinceLaunchBytes;
  final int peakRamDuringLastGenBytes;

  // System status
  final int thermalState; // 0: nominal, 1: fair, 2: serious, 3: critical, -1: unsupported
  final double tokensPerSecond;
  final double timeToFirstTokenSeconds;
  final bool isGenerating;

  // Build & Model info
  final String appVersion;
  final String buildNumber;
  final String engineVersion;
  final String modelName;
  final String activeBackendName;
  final String quantization;

  // Benchmark history & In-app diagnostics
  final List<GenerationBenchmarkRecord> benchmarkHistory;
  final List<String> diagnosticLogs;

  const DeveloperResourceStats({
    this.ggufModelBytes = 0,
    this.kvCacheStateBytes = 0,
    this.currentContextTokens = 0,
    this.maxContextTokens = 0,
    this.appResidentMemoryBytes = 0,
    this.availableSystemMemoryBytes = 0,
    this.totalPhysicalMemoryBytes = 0,
    this.peakRamSinceLaunchBytes = 0,
    this.peakRamDuringLastGenBytes = 0,
    this.thermalState = -1,
    this.tokensPerSecond = 0.0,
    this.timeToFirstTokenSeconds = 0.0,
    this.isGenerating = false,
    this.appVersion = '1.0.0',
    this.buildNumber = '1',
    this.engineVersion = 'llamadart v0.8.10',
    this.modelName = 'None',
    this.activeBackendName = 'Native (GGUF)',
    this.quantization = 'N/A',
    this.benchmarkHistory = const [],
    this.diagnosticLogs = const [],
  });
}

class ResourceMonitorService {
  static const _channel = MethodChannel('private_tavern/system_monitor');
  final LlamaCppDatasource _datasource;

  final _statsController = StreamController<DeveloperResourceStats>.broadcast();
  Stream<DeveloperResourceStats> get statsStream => _statsController.stream;

  Timer? _pollingTimer;
  ModelInfo? _activeModel;
  int _peakRamSinceLaunchBytes = 0;
  int _peakRamDuringGenBytes = 0;
  bool _wasGenerating = false;
  double _lastTps = 0.0;
  double _lastTtft = 0.0;

  final List<GenerationBenchmarkRecord> _benchmarkHistory = [];
  final List<String> _diagnosticLogs = [];
  List<String> get diagnosticLogs => List.unmodifiable(_diagnosticLogs);

  DeveloperResourceStats _currentStats = const DeveloperResourceStats();
  DeveloperResourceStats get currentStats => _currentStats;

  ResourceMonitorService(this._datasource);

  void _log(String message) {
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}.${now.millisecond.toString().padLeft(3, '0')}';
    final entry = '[$timeStr] $message';
    _diagnosticLogs.add(entry);
    if (_diagnosticLogs.length > 200) {
      _diagnosticLogs.removeAt(0);
    }
    debugPrint('[ResourceMonitor] $message');
  }

  void clearLogs() {
    _diagnosticLogs.clear();
  }

  void startMonitoring({ModelInfo? activeModel}) {
    if (activeModel != null) {
      _activeModel = activeModel;
    }
    _log('ResourceMonitor START');
    if (_pollingTimer != null) {
      _log('Polling timer already active, triggering poll');
      _poll();
      return;
    }
    _log('Polling timer created');
    _poll();
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _poll();
    });
  }

  void stopMonitoring() {
    _log('ResourceMonitor STOP');
    if (_pollingTimer != null) {
      _log('Polling timer cancelled');
      _pollingTimer?.cancel();
      _pollingTimer = null;
    }
  }

  void updateModelInfo(ModelInfo? activeModel) {
    _activeModel = activeModel;
    if (_pollingTimer != null) {
      _poll();
    }
  }

  void recordGenerationProgress({required double tps, required double ttft, required bool isGenerating}) {
    _lastTps = tps;
    _lastTtft = ttft;
    if (_wasGenerating && !isGenerating) {
      // Generation finished, record history
      final record = GenerationBenchmarkRecord(
        timestamp: DateTime.now(),
        tokensPerSecond: tps,
        timeToFirstTokenSeconds: ttft,
        peakMemoryBytes: _peakRamDuringGenBytes > 0 ? _peakRamDuringGenBytes : _currentStats.appResidentMemoryBytes,
      );
      _benchmarkHistory.insert(0, record);
      if (_benchmarkHistory.length > 20) {
        _benchmarkHistory.removeLast();
      }
      _peakRamDuringGenBytes = 0;
    }
    _wasGenerating = isGenerating;
    if (isGenerating && _currentStats.appResidentMemoryBytes > _peakRamDuringGenBytes) {
      _peakRamDuringGenBytes = _currentStats.appResidentMemoryBytes;
    }
  }

  Future<void> _poll() async {
    final sw = Stopwatch()..start();
    _log('Poll started');

    int ggufModelBytes = 0;
    int kvCacheStateBytes = 0;
    int maxContextTokens = 0;
    String activeBackend = 'Native (GGUF)';

    try {
      final mem = await _datasource.getModelMemoryUsage();
      ggufModelBytes = mem.modelBytes;
      kvCacheStateBytes = mem.contextBytes;
      maxContextTokens = await _datasource.getContextSize();
      activeBackend = await _datasource.getActiveBackendName();
    } catch (e) {
      _log('Datasource error during poll: $e');
    }

    int residentMemory = 0;
    int availableMemory = 0;
    int physicalMemory = 0;
    int thermalState = -1;

    if (Platform.isIOS || Platform.isMacOS) {
      try {
        final result = await _channel.invokeMethod<Map<Object?, Object?>>('getSystemResourceMetrics');
        _log('Native metrics returned: resident=${result?['residentMemoryBytes']}, avail=${result?['availableMemoryBytes']}, total=${result?['physicalMemoryBytes']}, thermal=${result?['thermalState']}');
        if (result != null) {
          residentMemory = (result['residentMemoryBytes'] as num?)?.toInt() ?? 0;
          availableMemory = (result['availableMemoryBytes'] as num?)?.toInt() ?? 0;
          physicalMemory = (result['physicalMemoryBytes'] as num?)?.toInt() ?? 0;
          thermalState = (result['thermalState'] as num?)?.toInt() ?? -1;
        }
      } catch (e) {
        _log('Platform channel error: $e');
      }
    } else {
      // Fallback estimate for non-iOS platforms
      if (ggufModelBytes > 0 || kvCacheStateBytes > 0) {
        residentMemory = ggufModelBytes + kvCacheStateBytes + (256 * 1024 * 1024);
      }
    }

    if (residentMemory > _peakRamSinceLaunchBytes) {
      _peakRamSinceLaunchBytes = residentMemory;
    }
    if (_datasource.isGenerating && residentMemory > _peakRamDuringGenBytes) {
      _peakRamDuringGenBytes = residentMemory;
    }

    _log('Publishing stats (resident: ${(residentMemory / (1024 * 1024)).toStringAsFixed(1)}MB, gguf: ${(ggufModelBytes / (1024 * 1024)).toStringAsFixed(1)}MB, tok/s: $_lastTps)');

    _currentStats = DeveloperResourceStats(
      ggufModelBytes: ggufModelBytes,
      kvCacheStateBytes: kvCacheStateBytes,
      currentContextTokens: 0,
      maxContextTokens: maxContextTokens > 0 ? maxContextTokens : (_activeModel?.contextSize ?? 2048),
      appResidentMemoryBytes: residentMemory,
      availableSystemMemoryBytes: availableMemory,
      totalPhysicalMemoryBytes: physicalMemory,
      peakRamSinceLaunchBytes: _peakRamSinceLaunchBytes,
      peakRamDuringLastGenBytes: _peakRamDuringGenBytes,
      thermalState: thermalState,
      tokensPerSecond: _lastTps,
      timeToFirstTokenSeconds: _lastTtft,
      isGenerating: _datasource.isGenerating,
      activeBackendName: activeBackend,
      modelName: _activeModel?.name ?? 'None Loaded',
      quantization: _activeModel?.quantization ?? 'N/A',
      benchmarkHistory: List.unmodifiable(_benchmarkHistory),
      diagnosticLogs: List.unmodifiable(_diagnosticLogs),
    );

    if (!_statsController.isClosed) {
      _statsController.add(_currentStats);
    }

    sw.stop();
    _log('Poll completed (Poll duration: ${sw.elapsedMilliseconds} ms)');
  }

  void dispose() {
    stopMonitoring();
    _statsController.close();
  }
}
