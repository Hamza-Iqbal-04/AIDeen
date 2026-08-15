import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../assistant/data/repositories/assistant_profile_repository.dart';
import '../../../lorebook/presentation/providers/lorebook_providers.dart';
import '../../../story_knowledge/presentation/providers/story_knowledge_providers.dart';
import '../../../qdi/presentation/providers/qdi_providers.dart';
import '../../data/strategies/hybrid_islamic_retrieval_strategy.dart';
import '../../domain/strategies/knowledge_retrieval_strategy.dart';
import '../../data/services/knowledge_retrieval_engine.dart';

final knowledgeRetrievalStrategyProvider = Provider<KnowledgeRetrievalStrategy>((ref) {
  final islamicRepo = ref.watch(islamicKnowledgeRepositoryProvider);
  final loreRepo = ref.watch(lorebookRepositoryProvider);
  final skRepo = ref.watch(storyKnowledgeRepositoryProvider);
  final profileRepo = ref.watch(assistantProfileRepositoryProvider);

  return HybridIslamicRetrievalStrategy(
    islamicRepo: islamicRepo,
    loreRepo: loreRepo,
    skRepo: skRepo,
    profileRepo: profileRepo,
  );
});

final knowledgeRetrievalEngineProvider = Provider<KnowledgeRetrievalEngine>((ref) {
  final strategy = ref.watch(knowledgeRetrievalStrategyProvider);
  return KnowledgeRetrievalEngine(strategy: strategy);
});
