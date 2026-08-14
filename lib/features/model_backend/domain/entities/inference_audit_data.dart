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

    int turnNumber = 0;
    int incomingPromptTokens = 0;
    int cachedPromptTokensBefore = 0;
    int sharedPrefixLength = 0;
    int promptTokensReused = 0;
    int promptTokensReevaluated = 0;
    String memorySeqRmArgs = 'none';
    bool cachedPromptTokensUpdatedAfterGen = false;
    int cachedPromptTokensAfter = 0;
    int assistantResponseLength = 0;

    try {
      turnNumber = (perf as dynamic).turnNumber ?? 0;
    } catch (_) {}
    try {
      incomingPromptTokens = (perf as dynamic).incomingPromptTokens ?? (perf as dynamic).incomingPromptTokenCount ?? 0;
    } catch (_) {}
    try {
      cachedPromptTokensBefore = (perf as dynamic).cachedPromptTokensBefore ?? 0;
    } catch (_) {}
    try {
      sharedPrefixLength = (perf as dynamic).sharedPrefixLength ?? 0;
    } catch (_) {}
    try {
      promptTokensReused = (perf as dynamic).promptTokensReused ?? 0;
    } catch (_) {}
    try {
      promptTokensReevaluated = (perf as dynamic).promptTokensReevaluated ?? 0;
    } catch (_) {}
    try {
      memorySeqRmArgs = (perf as dynamic).memorySeqRmArgs ?? 'none';
    } catch (_) {}
    try {
      cachedPromptTokensUpdatedAfterGen = (perf as dynamic).cachedPromptTokensUpdatedAfterGen ?? false;
    } catch (_) {}
    try {
      cachedPromptTokensAfter = (perf as dynamic).cachedPromptTokensAfter ?? 0;
    } catch (_) {}
    try {
      assistantResponseLength = (perf as dynamic).assistantResponseLength ?? 0;
    } catch (_) {}

    double loadMs = 0.0;
    double promptEvalMs = 0.0;
    double evalMs = 0.0;
    double sampleMs = 0.0;
    double? decodeMs;
    int promptEvalTokens = 0;
    int evalTokens = 0;
    int sampleCount = 0;
    int reusedGraphs = 0;
    int? speculativeDraftTokens;
    int? speculativeAcceptedDraftTokens;
    double? speculativeDraftMs;
    double? speculativeVerifyMs;

    try { loadMs = ((perf as dynamic).loadMs as num?)?.toDouble() ?? 0.0; } catch (_) {}
    try { promptEvalMs = ((perf as dynamic).promptEvalMs as num?)?.toDouble() ?? 0.0; } catch (_) {}
    try { evalMs = ((perf as dynamic).evalMs as num?)?.toDouble() ?? 0.0; } catch (_) {}
    try { sampleMs = ((perf as dynamic).sampleMs as num?)?.toDouble() ?? 0.0; } catch (_) {}
    try { decodeMs = ((perf as dynamic).decodeMs as num?)?.toDouble(); } catch (_) {}
    try { promptEvalTokens = ((perf as dynamic).promptEvalTokens as num?)?.toInt() ?? 0; } catch (_) {}
    try { evalTokens = ((perf as dynamic).evalTokens as num?)?.toInt() ?? 0; } catch (_) {}
    try { sampleCount = ((perf as dynamic).sampleCount as num?)?.toInt() ?? 0; } catch (_) {}
    try { reusedGraphs = ((perf as dynamic).reusedGraphs as num?)?.toInt() ?? 0; } catch (_) {}
    try { speculativeDraftTokens = ((perf as dynamic).speculativeDraftTokens as num?)?.toInt(); } catch (_) {}
    try { speculativeAcceptedDraftTokens = ((perf as dynamic).speculativeAcceptedDraftTokens as num?)?.toInt(); } catch (_) {}
    try { speculativeDraftMs = ((perf as dynamic).speculativeDraftMs as num?)?.toDouble(); } catch (_) {}
    try { speculativeVerifyMs = ((perf as dynamic).speculativeVerifyMs as num?)?.toDouble(); } catch (_) {}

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
    );
  }
}
