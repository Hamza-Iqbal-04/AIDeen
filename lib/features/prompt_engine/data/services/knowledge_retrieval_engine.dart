import '../../domain/models/retrieval_context.dart';
import '../../domain/strategies/knowledge_retrieval_strategy.dart';

class KnowledgeRetrievalEngine {
  final KnowledgeRetrievalStrategy strategy;

  KnowledgeRetrievalEngine({required this.strategy});

  /// The only method the PromptAssembler calls.
  Future<List<RetrievedEntry>> retrieveRelevantKnowledge(RetrievalContext context) {
    return strategy.retrieve(context);
  }
}
