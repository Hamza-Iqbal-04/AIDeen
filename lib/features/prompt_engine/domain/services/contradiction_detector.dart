import '../strategies/knowledge_retrieval_strategy.dart';
import 'madhab_filter.dart';

class ContradictionAnalysis {
  final bool hasMultiplePositions;
  final Set<String> detectedSchools;
  final List<RetrievedEntry> taggedEntries;

  const ContradictionAnalysis({
    required this.hasMultiplePositions,
    required this.detectedSchools,
    required this.taggedEntries,
  });
}

class ContradictionDetector {
  static ContradictionAnalysis analyze(List<RetrievedEntry> entries) {
    final Set<String> detectedSchools = {};
    final List<RetrievedEntry> tagged = [];

    for (final entry in entries) {
      final detectedSchool = MadhabFilter.detectEntryMadhhab(entry);

      if (detectedSchool != null) {
        detectedSchools.add(detectedSchool);
        final upperTag = '[${detectedSchool.toUpperCase()}]';
        final newCategory = entry.category.toUpperCase().contains(upperTag)
            ? entry.category
            : '$upperTag ${entry.category}';

        tagged.add(RetrievedEntry(
          title: entry.title,
          content: entry.content,
          category: newCategory,
          source: entry.source,
          score: entry.score,
          tokenCount: entry.tokenCount,
          matchedKeyword: entry.matchedKeyword,
          matchReason: entry.matchReason,
          baseScore: entry.baseScore,
          specificityMultiplier: entry.specificityMultiplier,
          passedThreshold: entry.passedThreshold,
          retrievalOrigin: entry.retrievalOrigin,
        ));
      } else {
        tagged.add(entry);
      }
    }

    final hasMultiple = detectedSchools.length > 1;

    return ContradictionAnalysis(
      hasMultiplePositions: hasMultiple,
      detectedSchools: detectedSchools,
      taggedEntries: tagged,
    );
  }
}
