import '../strategies/knowledge_retrieval_strategy.dart';

class MadhabFilter {
  static const List<String> supportedMadhabs = [
    'hanafi',
    'maliki',
    'shafii',
    'hanbali',
  ];

  /// Filters and rescores candidates according to madhhab preference or comparison mode.
  static List<RetrievedEntry> apply({
    required List<RetrievedEntry> entries,
    required String activeMadhhabMode, // 'general', 'hanafi', 'maliki', 'shafii', 'hanbali', 'compare'
    String? queryMadhhabSignal,
  }) {
    if (entries.isEmpty) return entries;

    final targetMode = (queryMadhhabSignal != null && queryMadhhabSignal.isNotEmpty)
        ? queryMadhhabSignal
        : activeMadhhabMode.toLowerCase();

    if (targetMode == 'compare') {
      return _applyCompareMode(entries);
    } else if (supportedMadhabs.contains(targetMode)) {
      return _applySpecificMadhhabMode(entries, targetMode);
    } else {
      // General mode - standard sorted order
      return List<RetrievedEntry>.from(entries)
        ..sort((a, b) => b.score.compareTo(a.score));
    }
  }

  static List<RetrievedEntry> _applySpecificMadhhabMode(
    List<RetrievedEntry> entries,
    String targetMadhhab,
  ) {
    final List<RetrievedEntry> rescored = [];

    for (final entry in entries) {
      final categoryLower = entry.category.toLowerCase();
      final titleLower = entry.title.toLowerCase();
      final contentLower = entry.content.toLowerCase();

      final matchesTarget = categoryLower.contains(targetMadhhab) ||
          titleLower.contains(targetMadhhab) ||
          contentLower.contains('[$targetMadhhab]');

      final isOtherMadhhab = supportedMadhabs
          .where((m) => m != targetMadhhab)
          .any((m) => categoryLower.contains(m) || titleLower.contains(m) || contentLower.contains('[$m]'));

      final isFoundational = categoryLower.contains('quran') ||
          categoryLower.contains('hadith') ||
          titleLower.contains('quran') ||
          titleLower.contains('sahih');

      int newScore = entry.score;
      String matchReason = entry.matchReason ?? '';

      if (matchesTarget) {
        newScore += 35; // Priority boost for target school
        matchReason = '$matchReason (Boosted for $targetMadhhab school)';
      } else if (isOtherMadhhab && !isFoundational) {
        newScore = (newScore * 0.75).round(); // Minor de-prioritization for other schools
      }

      rescored.add(RetrievedEntry(
        title: entry.title,
        content: entry.content,
        category: entry.category,
        source: entry.source,
        score: newScore,
        tokenCount: entry.tokenCount,
        matchedKeyword: entry.matchedKeyword,
        matchReason: matchReason,
        baseScore: entry.baseScore,
        specificityMultiplier: entry.specificityMultiplier,
        passedThreshold: entry.passedThreshold,
        retrievalOrigin: entry.retrievalOrigin,
      ));
    }

    rescored.sort((a, b) => b.score.compareTo(a.score));
    return rescored;
  }

  static List<RetrievedEntry> _applyCompareMode(List<RetrievedEntry> entries) {
    // In compare mode, we group by madhhab to ensure diverse representation
    final Map<String, List<RetrievedEntry>> madhhabBuckets = {};
    final List<RetrievedEntry> foundational = [];
    final List<RetrievedEntry> other = [];

    for (final m in supportedMadhabs) {
      madhhabBuckets[m] = [];
    }

    for (final entry in entries) {
      final cat = entry.category.toLowerCase();
      final title = entry.title.toLowerCase();
      final content = entry.content.toLowerCase();

      if (cat.contains('quran') || cat.contains('hadith') || title.contains('quran') || title.contains('sahih')) {
        foundational.add(entry);
        continue;
      }

      bool bucketed = false;
      for (final m in supportedMadhabs) {
        if (cat.contains(m) || title.contains(m) || content.contains('[$m]')) {
          madhhabBuckets[m]!.add(entry);
          bucketed = true;
          break;
        }
      }

      if (!bucketed) {
        other.add(entry);
      }
    }

    final List<RetrievedEntry> result = [];
    // 1. Add foundational primary sources first
    result.addAll(foundational);

    // 2. Interleave top entries from each madhhab
    int maxInAnyBucket = 0;
    for (final list in madhhabBuckets.values) {
      list.sort((a, b) => b.score.compareTo(a.score));
      if (list.length > maxInAnyBucket) maxInAnyBucket = list.length;
    }

    for (int i = 0; i < maxInAnyBucket; i++) {
      for (final m in supportedMadhabs) {
        final bucket = madhhabBuckets[m]!;
        if (i < bucket.length) {
          result.add(bucket[i]);
        }
      }
    }

    // 3. Add other general entries
    other.sort((a, b) => b.score.compareTo(a.score));
    result.addAll(other);

    return result;
  }
}
