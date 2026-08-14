import '../models/retrieval_context.dart';

abstract class KnowledgeRetrievalStrategy {
  /// Human-readable name for logging and debug output.
  String get name;

  /// Retrieve and rank entries relevant to the given context.
  /// Returns a list sorted by score descending.
  Future<List<RetrievedEntry>> retrieve(RetrievalContext context);
}

class RetrievedEntry {
  final String title;
  final String content;
  final String category;  // e.g. 'character', 'location', or 'Lore' for lore entries
  final String source;     // 'lorebook' | 'story_knowledge'
  final int score;
  final int tokenCount;
  final String? matchedKeyword;
  final String? matchReason;
  final int baseScore;
  final double specificityMultiplier;
  final bool passedThreshold;
  final String retrievalOrigin;

  const RetrievedEntry({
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
