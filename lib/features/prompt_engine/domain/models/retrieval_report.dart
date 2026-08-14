import 'entity_resolver_state.dart';

class ScoredEntry {
  final String title;
  final String content;
  final String category;
  final String source; // 'lorebook' | 'story_knowledge'
  final int score;
  final int tokenCount;
  final String? matchedKeyword;
  final String? matchReason;
  final int baseScore;
  final double specificityMultiplier;
  final bool passedThreshold;
  final String retrievalOrigin;

  const ScoredEntry({
    required this.title,
    required this.content,
    required this.category,
    required this.source,
    required this.score,
    required this.tokenCount,
    this.matchedKeyword,
    this.matchReason,
    int? baseScore,
    this.specificityMultiplier = 1.0,
    this.passedThreshold = true,
    this.retrievalOrigin = 'standard',
  }) : baseScore = baseScore ?? score;
}

class InjectedEntry {
  final ScoredEntry candidate;
  final String originalContent;
  final String injectedPromptFragment;
  final int cumulativeTokens;
  final int remainingBudgetAfter;
  final String injectionReason;

  const InjectedEntry({
    required this.candidate,
    required this.originalContent,
    required this.injectedPromptFragment,
    this.cumulativeTokens = 0,
    this.remainingBudgetAfter = 0,
    this.injectionReason = '',
  });
}

class DiscardedEntry {
  final ScoredEntry candidate;
  final String reason;

  const DiscardedEntry({
    required this.candidate,
    required this.reason,
  });
}

class RetrievalReport {
  final List<ScoredEntry> candidates;
  final List<InjectedEntry> injected;
  final List<DiscardedEntry> discarded;
  final int systemTokens;
  final int historyTokens;
  final int storyKnowledgeTokens;
  final int lorebookTokens;
  final int remainingBudget;
  final int finalPromptTokens;
  final int contextLimit;
  final String injectionPosition;
  final EntityResolverState? entityResolverSnapshot;
  final int dynamicBudget;
  final int loreBudget;

  const RetrievalReport({
    required this.candidates,
    required this.injected,
    required this.discarded,
    required this.systemTokens,
    required this.historyTokens,
    required this.storyKnowledgeTokens,
    required this.lorebookTokens,
    required this.remainingBudget,
    required this.finalPromptTokens,
    required this.contextLimit,
    required this.injectionPosition,
    this.entityResolverSnapshot,
    this.dynamicBudget = 0,
    this.loreBudget = 0,
  });
}

