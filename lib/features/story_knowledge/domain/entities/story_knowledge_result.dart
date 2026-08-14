enum StoryKnowledgeResult {
  success,
  noKnowledge,
  preempted,
  failed,
}

enum StoryKnowledgeClassification {
  success,
  skippedNoKnowledge,
  generationTimeout,
  generationCancelled,
  backendError,
  parserError,
  validationRejectedAll,
  databaseWriteFailed,
}

extension StoryKnowledgeClassificationName on StoryKnowledgeClassification {
  String get label {
    switch (this) {
      case StoryKnowledgeClassification.success:
        return 'Success';
      case StoryKnowledgeClassification.skippedNoKnowledge:
        return 'Skipped (no meaningful knowledge)';
      case StoryKnowledgeClassification.generationTimeout:
        return 'Generation Timeout';
      case StoryKnowledgeClassification.generationCancelled:
        return 'Generation Cancelled';
      case StoryKnowledgeClassification.backendError:
        return 'Backend Error';
      case StoryKnowledgeClassification.parserError:
        return 'Parser Error';
      case StoryKnowledgeClassification.validationRejectedAll:
        return 'Validation Rejected All Entries';
      case StoryKnowledgeClassification.databaseWriteFailed:
        return 'Database Write Failed';
    }
  }
}

class StoryKnowledgeDiagnosticException implements Exception {
  final StoryKnowledgeClassification classification;
  final String message;
  final Object? originalError;
  final String rawPrompt;
  final String rawResponse;

  StoryKnowledgeDiagnosticException(
    this.classification,
    this.message, {
    this.originalError,
    this.rawPrompt = '',
    this.rawResponse = '',
  });

  @override
  String toString() => '$message${originalError != null ? " ($originalError)" : ""}';
}
