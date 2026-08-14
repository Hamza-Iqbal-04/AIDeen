import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ProviderLifecycleLogEntry {
  final DateTime timestamp;
  final String providerHash;
  final String messageId;
  final String event; // 'Created', 'Disposed', 'Subscribed', 'Unsubscribed'

  ProviderLifecycleLogEntry({
    required this.timestamp,
    required this.providerHash,
    required this.messageId,
    required this.event,
  });

  String get formattedTime => DateFormat('HH:mm:ss').format(timestamp);
}

class ProviderInvocationLogEntry {
  final DateTime timestamp;
  final String messageId;
  final bool isNewMessage;
  final bool usedCacheFastPath;
  final String? detectionPhase; // DB, Lorebook, Story Knowledge, Regex, Cache
  final List<String> detectedEntities;
  final bool processCalled;
  final bool yieldedToUi;
  final String? emptyYieldReason;

  // Cache hit diagnostics
  final bool isCacheHit;
  final bool? cachedWhileStreaming;
  final int? messageLengthWhenCached;
  final bool? generationComplete;

  ProviderInvocationLogEntry({
    required this.timestamp,
    required this.messageId,
    required this.isNewMessage,
    required this.usedCacheFastPath,
    this.detectionPhase,
    required this.detectedEntities,
    required this.processCalled,
    required this.yieldedToUi,
    this.emptyYieldReason,
    this.isCacheHit = false,
    this.cachedWhileStreaming,
    this.messageLengthWhenCached,
    this.generationComplete,
  });

  String get formattedTime => DateFormat('HH:mm:ss').format(timestamp);
}

class PipelineLogEntry {
  final DateTime timestamp;
  final String characterName;
  final String detectionSource; // Database, Lorebook, Story Knowledge, Regex
  final String? universe;
  final String? fandomRequestUrl;
  final int? httpStatus;
  final String? imageUrlReturned;
  final String? filePathWritten;
  final bool fileExists;
  final String? dbLocalImagePath;
  final String? dbSearchStatus;
  final String uiState; // Portrait, Placeholder, Hidden

  PipelineLogEntry({
    required this.timestamp,
    required this.characterName,
    required this.detectionSource,
    this.universe,
    this.fandomRequestUrl,
    this.httpStatus,
    this.imageUrlReturned,
    this.filePathWritten,
    this.fileExists = false,
    this.dbLocalImagePath,
    this.dbSearchStatus,
    required this.uiState,
  });

  String get formattedTime => DateFormat('HH:mm:ss').format(timestamp);
}

class PipelineDiagnosticsLogger {
  final List<PipelineLogEntry> _logs = [];
  final List<ProviderInvocationLogEntry> _providerLogs = [];
  final List<ProviderLifecycleLogEntry> _lifecycleLogs = [];

  List<PipelineLogEntry> get logs => List.unmodifiable(_logs);
  List<ProviderInvocationLogEntry> get providerLogs => List.unmodifiable(_providerLogs);
  List<ProviderLifecycleLogEntry> get lifecycleLogs => List.unmodifiable(_lifecycleLogs);

  void addLifecycleLog(ProviderLifecycleLogEntry entry) {
    _lifecycleLogs.insert(0, entry);
    if (_lifecycleLogs.length > 200) {
      _lifecycleLogs.removeLast();
    }
  }

  void addLog(PipelineLogEntry entry) {
    _logs.insert(0, entry);
    if (_logs.length > 100) {
      _logs.removeLast();
    }
  }

  void addProviderLog(ProviderInvocationLogEntry entry) {
    _providerLogs.insert(0, entry);
    if (_providerLogs.length > 100) {
      _providerLogs.removeLast();
    }
  }

  void clear() {
    _logs.clear();
    _providerLogs.clear();
    _lifecycleLogs.clear();
  }
}

final pipelineDiagnosticsLoggerProvider = Provider<PipelineDiagnosticsLogger>((ref) {
  return PipelineDiagnosticsLogger();
});
