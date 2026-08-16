import '../strategies/knowledge_retrieval_strategy.dart';

class MadhabFilter {
  static const List<String> supportedMadhabs = [
    'hanafi',
    'maliki',
    'shafii',
    'hanbali',
  ];

  static const Map<String, List<String>> _madhhabAliases = {
    'hanafi': ['hanafi', 'hanfi', 'ahnaf', 'abu hanifa', 'حنفي', 'أبي حنيفة'],
    'maliki': ['maliki', 'malki', 'malik', 'malik ibn anas', 'مالكي', 'مالك'],
    'shafii': ['shafii', 'shafi\'i', 'shafi', 'ash-shafii', 'al-shafii', 'شافعي', 'الشافعي'],
    'hanbali': ['hanbali', 'hanbal', 'ahmad ibn hanbal', 'حنبلي', 'أحمد بن حنبل'],
  };

  /// Normalizes any input string or signal to standard madhhab identifier
  static String normalizeMadhhab(String input) {
    final lower = input.toLowerCase().trim();
    for (final entry in _madhhabAliases.entries) {
      if (entry.value.any((alias) => lower.contains(alias))) {
        return entry.key;
      }
    }
    if (lower == 'compare' || lower == 'comparative') return 'compare';
    return 'general';
  }

  /// Identifies which madhhab an entry belongs to, if any.
  static String? detectEntryMadhhab(RetrievedEntry entry) {
    final combined = '${entry.category} ${entry.title} ${entry.content} ${entry.matchReason ?? ''}'.toLowerCase();
    for (final school in supportedMadhabs) {
      final aliases = _madhhabAliases[school]!;
      if (aliases.any((alias) => combined.contains(alias))) {
        return school;
      }
    }
    return null;
  }

  /// Filters and rescores candidates according to madhhab preference or comparison mode.
  static List<RetrievedEntry> apply({
    required List<RetrievedEntry> entries,
    required String activeMadhhabMode, // 'general', 'hanafi', 'maliki', 'shafii', 'hanbali', 'compare'
    String? queryMadhhabSignal,
  }) {
    if (entries.isEmpty) return entries;

    final targetMode = (queryMadhhabSignal != null && queryMadhhabSignal.isNotEmpty)
        ? normalizeMadhhab(queryMadhhabSignal)
        : normalizeMadhhab(activeMadhhabMode);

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
    final targetAliases = _madhhabAliases[targetMadhhab] ?? [targetMadhhab];

    for (final entry in entries) {
      final categoryLower = entry.category.toLowerCase();
      final titleLower = entry.title.toLowerCase();
      final contentLower = entry.content.toLowerCase();
      final combined = '$categoryLower $titleLower $contentLower';

      final matchesTarget = targetAliases.any((alias) => combined.contains(alias));

      final isOtherMadhhab = supportedMadhabs
          .where((m) => m != targetMadhhab)
          .any((m) {
            final aliases = _madhhabAliases[m] ?? [m];
            return aliases.any((alias) => combined.contains(alias));
          });

      final isFoundational = categoryLower.contains('quran') ||
          categoryLower.contains('hadith') ||
          titleLower.contains('quran') ||
          titleLower.contains('sahih') ||
          entry.source == 'quran' ||
          entry.source == 'hadith';

      int newScore = entry.score;
      String matchReason = entry.matchReason ?? '';

      if (matchesTarget) {
        newScore += 35; // Priority boost for selected school
        matchReason = '$matchReason (Boosted for ${targetMadhhab[0].toUpperCase()}${targetMadhhab.substring(1)} school)'.trim();
      } else if (isOtherMadhhab && !isFoundational) {
        newScore = (newScore * 0.70).round(); // De-prioritize other schools in strict/specific mode
      }

      rescored.add(RetrievedEntry(
        title: entry.title,
        content: entry.content,
        category: matchesTarget && !entry.category.toLowerCase().contains(targetMadhhab)
            ? '[${targetMadhhab.toUpperCase()}] ${entry.category}'
            : entry.category,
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
    // In compare mode, we group by madhhab to ensure diverse, balanced representation across all 4 schools
    final Map<String, List<RetrievedEntry>> madhhabBuckets = {
      for (final m in supportedMadhabs) m: [],
    };
    final List<RetrievedEntry> foundational = [];
    final List<RetrievedEntry> other = [];

    for (final entry in entries) {
      final cat = entry.category.toLowerCase();
      final title = entry.title.toLowerCase();

      if (cat.contains('quran') || cat.contains('hadith') || title.contains('quran') || title.contains('sahih') || entry.source == 'quran' || entry.source == 'hadith') {
        foundational.add(entry);
        continue;
      }

      final detectedSchool = detectEntryMadhhab(entry);
      if (detectedSchool != null && madhhabBuckets.containsKey(detectedSchool)) {
        // Tag entry with explicit uppercase school badge if not already tagged
        final upper = detectedSchool.toUpperCase();
        final taggedCategory = entry.category.toUpperCase().contains(upper)
            ? entry.category
            : '[$upper] ${entry.category}';

        madhhabBuckets[detectedSchool]!.add(RetrievedEntry(
          title: entry.title,
          content: entry.content,
          category: taggedCategory,
          source: entry.source,
          score: entry.score,
          tokenCount: entry.tokenCount,
          matchedKeyword: entry.matchedKeyword,
          matchReason: '${entry.matchReason ?? ''} (Comparative Fiqh: $upper)'.trim(),
          baseScore: entry.baseScore,
          specificityMultiplier: entry.specificityMultiplier,
          passedThreshold: entry.passedThreshold,
          retrievalOrigin: entry.retrievalOrigin,
        ));
      } else {
        other.add(entry);
      }
    }

    final List<RetrievedEntry> result = [];
    // 1. Foundational primary sources (Quran & Sahih Hadiths) always go first
    foundational.sort((a, b) => b.score.compareTo(a.score));
    result.addAll(foundational);

    // 2. Interleave top entries from each of the 4 Madhhabs fairly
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
