import '../strategies/knowledge_retrieval_strategy.dart';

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
  static const List<String> _knownSchools = ['hanafi', 'maliki', 'shafii', 'hanbali'];

  static ContradictionAnalysis analyze(List<RetrievedEntry> entries) {
    final Set<String> detectedSchools = {};
    final List<RetrievedEntry> tagged = [];

    for (final entry in entries) {
      final combined = '${entry.category} ${entry.title} ${entry.content}'.toLowerCase();
      String? foundSchool;

      for (final school in _knownSchools) {
        if (combined.contains(school)) {
          detectedSchools.add(school);
          foundSchool = school;
          break;
        }
      }

      if (foundSchool != null) {
        final upperTag = '[${foundSchool.toUpperCase()}]';
        final newCategory = entry.category.toUpperCase().contains(foundSchool.toUpperCase())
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
