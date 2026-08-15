import '../strategies/knowledge_retrieval_strategy.dart';

enum EvidenceState {
  highEvidence,
  mediumEvidence,
  lowEvidence,
  noReliableEvidence;

  String get label {
    switch (this) {
      case EvidenceState.highEvidence:
        return 'HIGH_EVIDENCE';
      case EvidenceState.mediumEvidence:
        return 'MEDIUM_EVIDENCE';
      case EvidenceState.lowEvidence:
        return 'LOW_EVIDENCE';
      case EvidenceState.noReliableEvidence:
        return 'NO_RELIABLE_EVIDENCE';
    }
  }
}

class EvidenceStateAssessor {
  static EvidenceState assess(List<RetrievedEntry> entries) {
    if (entries.isEmpty) {
      return EvidenceState.noReliableEvidence;
    }

    final validEntries = entries.where((e) => e.passedThreshold).toList();
    if (validEntries.isEmpty) {
      return EvidenceState.noReliableEvidence;
    }

    final hasPrimarySource = validEntries.any((e) =>
        e.category.toLowerCase().contains('quran') ||
        e.category.toLowerCase().contains('hadith') ||
        e.source.toLowerCase().contains('quran') ||
        e.source.toLowerCase().contains('hadith') ||
        e.title.toLowerCase().contains('quran') ||
        e.title.toLowerCase().contains('sahih'));

    final hasHighScores = validEntries.where((e) => e.score >= 50).length;

    if (validEntries.length >= 3 && hasPrimarySource) {
      return EvidenceState.highEvidence;
    }

    if (validEntries.isNotEmpty && (hasPrimarySource || hasHighScores > 0)) {
      return EvidenceState.mediumEvidence;
    }

    return EvidenceState.lowEvidence;
  }
}
