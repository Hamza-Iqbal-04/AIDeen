import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../lorebook/presentation/providers/lorebook_providers.dart';
import '../../../story_knowledge/presentation/providers/story_knowledge_providers.dart';
import '../../data/strategies/keyword_matching_strategy.dart';
import '../../domain/strategies/knowledge_retrieval_strategy.dart';
import '../../data/services/knowledge_retrieval_engine.dart';

final knowledgeRetrievalStrategyProvider = Provider<KnowledgeRetrievalStrategy>((ref) {
  final loreRepo = ref.watch(lorebookRepositoryProvider);
  final skRepo = ref.watch(storyKnowledgeRepositoryProvider);
  return KeywordMatchingStrategy(loreRepo: loreRepo, skRepo: skRepo);
});

final knowledgeRetrievalEngineProvider = Provider<KnowledgeRetrievalEngine>((ref) {
  final strategy = ref.watch(knowledgeRetrievalStrategyProvider);
  return KnowledgeRetrievalEngine(strategy: strategy);
});
