import 'package:llamadart/llamadart.dart';

/// Separate diagnostic model carrying KV cache instrumentation while leaving BackendPerfContextData unchanged.
class InferenceAuditData {
  final double loadMs;
  final double promptEvalMs;
  final double evalMs;
  final double sampleMs;
  final double? decodeMs;
  final int promptEvalTokens;
  final int evalTokens;
  final int sampleCount;
  final int reusedGraphs;
  final int? speculativeDraftTokens;
  final int? speculativeAcceptedDraftTokens;
  final double? speculativeDraftMs;
  final double? speculativeVerifyMs;
  final double? promptEvalSyncMs;
  final double? firstTokenSampleMs;
  final double? firstTokenYieldMs;

  final int turnNumber;
  final int incomingPromptTokens;
  int get incomingPromptTokenCount => incomingPromptTokens;
  final int cachedPromptTokensBefore;
  final int sharedPrefixLength;
  final int promptTokensReused;
  final int promptTokensReevaluated;
  final String memorySeqRmArgs;
  final bool cachedPromptTokensUpdatedAfterGen;
  final int cachedPromptTokensAfter;
  final int assistantResponseLength;
  final String terminationReason;
  final int decodeStatus;
  final int nCtxTrain;
  final int nCtx;
  final String? matchedStopSequence;
  final String? lastException;
  final List<DecodeWindowStat> decodeWindows;

  const InferenceAuditData({
    required this.loadMs,
    required this.promptEvalMs,
    required this.evalMs,
    required this.sampleMs,
    this.decodeMs,
    required this.promptEvalTokens,
    required this.evalTokens,
    required this.sampleCount,
    required this.reusedGraphs,
    this.speculativeDraftTokens,
    this.speculativeAcceptedDraftTokens,
    this.speculativeDraftMs,
    this.speculativeVerifyMs,
    this.promptEvalSyncMs,
    this.firstTokenSampleMs,
    this.firstTokenYieldMs,
    this.turnNumber = 0,
    this.incomingPromptTokens = 0,
    this.cachedPromptTokensBefore = 0,
    this.sharedPrefixLength = 0,
    this.promptTokensReused = 0,
    this.promptTokensReevaluated = 0,
    this.memorySeqRmArgs = 'none',
    this.cachedPromptTokensUpdatedAfterGen = false,
    this.cachedPromptTokensAfter = 0,
    this.assistantResponseLength = 0,
    this.terminationReason = 'none',
    this.decodeStatus = 0,
    this.nCtxTrain = 0,
    this.nCtx = 0,
    this.matchedStopSequence,
    this.lastException,
    this.decodeWindows = const [],
  });

  factory InferenceAuditData.fromBackendPerf(dynamic perf) {
    if (perf == null) {
      return const InferenceAuditData(
        loadMs: 0.0,
        promptEvalMs: 0.0,
        evalMs: 0.0,
        sampleMs: 0.0,
        promptEvalTokens: 0,
        evalTokens: 0,
        sampleCount: 0,
        reusedGraphs: 0,
      );
    }
    if (perf is InferenceAuditData) return perf;

    dynamic get(String key) {
      if (perf is Map) {
        if (key == 'incomingPromptTokens') {
          return perf['incomingPromptTokens'] ?? perf['incomingPromptTokenCount'];
        }
        return perf[key];
      }
      try {
        switch (key) {
          case 'turnNumber': return (perf as dynamic).turnNumber;
          case 'incomingPromptTokens': return (perf as dynamic).incomingPromptTokens ?? (perf as dynamic).incomingPromptTokenCount;
          case 'cachedPromptTokensBefore': return (perf as dynamic).cachedPromptTokensBefore;
          case 'sharedPrefixLength': return (perf as dynamic).sharedPrefixLength;
          case 'promptTokensReused': return (perf as dynamic).promptTokensReused;
          case 'promptTokensReevaluated': return (perf as dynamic).promptTokensReevaluated;
          case 'memorySeqRmArgs': return (perf as dynamic).memorySeqRmArgs;
          case 'cachedPromptTokensUpdatedAfterGen': return (perf as dynamic).cachedPromptTokensUpdatedAfterGen;
          case 'cachedPromptTokensAfter': return (perf as dynamic).cachedPromptTokensAfter;
          case 'assistantResponseLength': return (perf as dynamic).assistantResponseLength;
          case 'loadMs': return (perf as dynamic).loadMs;
          case 'promptEvalMs': return (perf as dynamic).promptEvalMs;
          case 'evalMs': return (perf as dynamic).evalMs;
          case 'sampleMs': return (perf as dynamic).sampleMs;
          case 'decodeMs': return (perf as dynamic).decodeMs;
          case 'promptEvalTokens': return (perf as dynamic).promptEvalTokens;
          case 'evalTokens': return (perf as dynamic).evalTokens;
          case 'sampleCount': return (perf as dynamic).sampleCount;
          case 'reusedGraphs': return (perf as dynamic).reusedGraphs;
          case 'speculativeDraftTokens': return (perf as dynamic).speculativeDraftTokens;
          case 'speculativeAcceptedDraftTokens': return (perf as dynamic).speculativeAcceptedDraftTokens;
          case 'speculativeDraftMs': return (perf as dynamic).speculativeDraftMs;
          case 'speculativeVerifyMs': return (perf as dynamic).speculativeVerifyMs;
          case 'promptEvalSyncMs': return (perf as dynamic).promptEvalSyncMs;
          case 'firstTokenSampleMs': return (perf as dynamic).firstTokenSampleMs;
          case 'firstTokenYieldMs': return (perf as dynamic).firstTokenYieldMs;
          case 'terminationReason': return (perf as dynamic).terminationReason;
          case 'decodeStatus': return (perf as dynamic).decodeStatus;
          case 'nCtxTrain': return (perf as dynamic).nCtxTrain;
          case 'nCtx': return (perf as dynamic).nCtx;
          case 'matchedStopSequence': return (perf as dynamic).matchedStopSequence;
          case 'lastException': return (perf as dynamic).lastException;
          case 'decodeWindows': return (perf as dynamic).decodeWindows;
        }
      } catch (_) {}
      return null;
    }

    final turnNumber = (get('turnNumber') as num?)?.toInt() ?? 0;
    final incomingPromptTokens = (get('incomingPromptTokens') as num?)?.toInt() ?? 0;
    final cachedPromptTokensBefore = (get('cachedPromptTokensBefore') as num?)?.toInt() ?? 0;
    final sharedPrefixLength = (get('sharedPrefixLength') as num?)?.toInt() ?? 0;
    final promptTokensReused = (get('promptTokensReused') as num?)?.toInt() ?? 0;
    final promptTokensReevaluated = (get('promptTokensReevaluated') as num?)?.toInt() ?? 0;
    final memorySeqRmArgs = get('memorySeqRmArgs')?.toString() ?? 'none';
    final cachedPromptTokensUpdatedAfterGen = get('cachedPromptTokensUpdatedAfterGen') as bool? ?? false;
    final cachedPromptTokensAfter = (get('cachedPromptTokensAfter') as num?)?.toInt() ?? 0;
    final assistantResponseLength = (get('assistantResponseLength') as num?)?.toInt() ?? 0;

    final loadMs = (get('loadMs') as num?)?.toDouble() ?? 0.0;
    final promptEvalMs = (get('promptEvalMs') as num?)?.toDouble() ?? 0.0;
    final evalMs = (get('evalMs') as num?)?.toDouble() ?? 0.0;
    final sampleMs = (get('sampleMs') as num?)?.toDouble() ?? 0.0;
    final decodeMs = (get('decodeMs') as num?)?.toDouble();
    final promptEvalTokens = (get('promptEvalTokens') as num?)?.toInt() ?? 0;
    final evalTokens = (get('evalTokens') as num?)?.toInt() ?? 0;
    final sampleCount = (get('sampleCount') as num?)?.toInt() ?? 0;
    final reusedGraphs = (get('reusedGraphs') as num?)?.toInt() ?? 0;
    final speculativeDraftTokens = (get('speculativeDraftTokens') as num?)?.toInt();
    final speculativeAcceptedDraftTokens = (get('speculativeAcceptedDraftTokens') as num?)?.toInt();
    final speculativeDraftMs = (get('speculativeDraftMs') as num?)?.toDouble();
    final speculativeVerifyMs = (get('speculativeVerifyMs') as num?)?.toDouble();
    final promptEvalSyncMs = (get('promptEvalSyncMs') as num?)?.toDouble();
    final firstTokenSampleMs = (get('firstTokenSampleMs') as num?)?.toDouble();
    final firstTokenYieldMs = (get('firstTokenYieldMs') as num?)?.toDouble();

    final terminationReason = get('terminationReason')?.toString() ?? 'none';
    final decodeStatus = (get('decodeStatus') as num?)?.toInt() ?? 0;
    final nCtxTrain = (get('nCtxTrain') as num?)?.toInt() ?? 0;
    final nCtx = (get('nCtx') as num?)?.toInt() ?? 0;
    final matchedStopSequence = get('matchedStopSequence')?.toString();
    final lastException = get('lastException')?.toString();
    List<DecodeWindowStat> decodeWindows = const [];
    try {
      final rawWindows = get('decodeWindows');
      if (rawWindows is List) {
        decodeWindows = rawWindows.whereType<DecodeWindowStat>().toList();
      }
    } catch (_) {}

    return InferenceAuditData(
      loadMs: loadMs,
      promptEvalMs: promptEvalMs,
      evalMs: evalMs,
      sampleMs: sampleMs,
      decodeMs: decodeMs,
      promptEvalTokens: promptEvalTokens,
      evalTokens: evalTokens,
      sampleCount: sampleCount,
      reusedGraphs: reusedGraphs,
      speculativeDraftTokens: speculativeDraftTokens,
      speculativeAcceptedDraftTokens: speculativeAcceptedDraftTokens,
      speculativeDraftMs: speculativeDraftMs,
      speculativeVerifyMs: speculativeVerifyMs,
      promptEvalSyncMs: promptEvalSyncMs,
      firstTokenSampleMs: firstTokenSampleMs,
      firstTokenYieldMs: firstTokenYieldMs,
      turnNumber: turnNumber,
      incomingPromptTokens: incomingPromptTokens,
      cachedPromptTokensBefore: cachedPromptTokensBefore,
      sharedPrefixLength: sharedPrefixLength,
      promptTokensReused: promptTokensReused,
      promptTokensReevaluated: promptTokensReevaluated,
      memorySeqRmArgs: memorySeqRmArgs,
      cachedPromptTokensUpdatedAfterGen: cachedPromptTokensUpdatedAfterGen,
      cachedPromptTokensAfter: cachedPromptTokensAfter,
      assistantResponseLength: assistantResponseLength,
      terminationReason: terminationReason,
      decodeStatus: decodeStatus,
      nCtxTrain: nCtxTrain,
      nCtx: nCtx,
      matchedStopSequence: matchedStopSequence,
      lastException: lastException,
      decodeWindows: decodeWindows,
    );
  }
}
