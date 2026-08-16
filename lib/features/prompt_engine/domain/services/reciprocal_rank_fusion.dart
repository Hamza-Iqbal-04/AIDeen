import '../strategies/knowledge_retrieval_strategy.dart';

class WeightedRankList {
  final List<RetrievedEntry> entries;
  final double weight;
  final String channelName;

  const WeightedRankList({
    required this.entries,
    this.weight = 1.0,
    required this.channelName,
  });
}

class ReciprocalRankFusion {
  static const int defaultK = 60;

  /// Merges multiple ranked lists of candidates using Reciprocal Rank Fusion (RRF).
  /// RRF Score = SUM_over_lists( weight / (k + rank) )
  static List<RetrievedEntry> fuse({
    required List<WeightedRankList> rankedLists,
    int k = defaultK,
  }) {
    if (rankedLists.isEmpty) return const [];
    if (rankedLists.length == 1) return rankedLists.first.entries;

    final Map<String, RetrievedEntry> entryMap = {};
    final Map<String, double> rrfScores = {};
    final Map<String, List<String>> channelsMatched = {};

    for (final list in rankedLists) {
      for (int i = 0; i < list.entries.length; i++) {
        final entry = list.entries[i];
        final key = _generateEntryKey(entry);

        // Store first instance of entry metadata
        if (!entryMap.containsKey(key)) {
          entryMap[key] = entry;
          channelsMatched[key] = [];
        }

        final rank = i + 1; // 1-based rank
        final scoreAddition = list.weight / (k + rank);
        rrfScores[key] = (rrfScores[key] ?? 0.0) + scoreAddition;
        channelsMatched[key]!.add('${list.channelName} (Rank #$rank)');
      }
    }

    // Convert RRF score to 0..150 scale for prompt assembler compatibility
    final List<RetrievedEntry> fused = [];

    for (final entryKey in rrfScores.keys) {
      final original = entryMap[entryKey]!;
      final rrf = rrfScores[entryKey]!;
      final channels = channelsMatched[entryKey]!.join(', ');

      // Scale RRF score: 2 top-1 ranks produce ~2 / 61 = 0.0328 -> ~130 pts
      final scaledScore = (rrf * 3500).round().clamp(10, 150);

      fused.add(RetrievedEntry(
        title: original.title,
        content: original.content,
        category: original.category,
        source: original.source,
        score: scaledScore,
        tokenCount: original.tokenCount,
        matchedKeyword: original.matchedKeyword,
        matchReason: 'RRF Fusion [Score: ${rrf.toStringAsFixed(4)}] via $channels',
        baseScore: scaledScore,
        specificityMultiplier: original.specificityMultiplier,
        passedThreshold: scaledScore >= 20,
        retrievalOrigin: 'rrf_hybrid_fusion',
      ));
    }

    fused.sort((a, b) => b.score.compareTo(a.score));
    return fused;
  }

  static String _generateEntryKey(RetrievedEntry entry) {
    return '${entry.source}|${entry.category}|${entry.title}'.toLowerCase().trim();
  }
}
