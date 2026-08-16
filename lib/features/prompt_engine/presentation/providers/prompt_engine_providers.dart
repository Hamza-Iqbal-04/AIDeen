import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../assistant/data/repositories/assistant_profile_repository.dart';
import '../../../lorebook/presentation/providers/lorebook_providers.dart';
import '../../../story_knowledge/presentation/providers/story_knowledge_providers.dart';
import '../../../qdi/presentation/providers/qdi_providers.dart';
import '../../../web_search/presentation/providers/web_search_providers.dart';
import '../../data/strategies/hybrid_islamic_retrieval_strategy.dart';
import '../../domain/strategies/knowledge_retrieval_strategy.dart';
import '../../data/services/knowledge_retrieval_engine.dart';
import '../../domain/models/citation_record.dart';
import '../../domain/services/citation_verifier.dart';

final knowledgeRetrievalStrategyProvider = Provider<KnowledgeRetrievalStrategy>((ref) {
  final islamicRepo = ref.watch(islamicKnowledgeRepositoryProvider);
  final loreRepo = ref.watch(lorebookRepositoryProvider);
  final skRepo = ref.watch(storyKnowledgeRepositoryProvider);
  final profileRepo = ref.watch(assistantProfileRepositoryProvider);
  final webSearchService = ref.watch(tavilyIslamicSearchServiceProvider);
  final webVerifier = ref.watch(webEvidenceVerifierProvider);

  return HybridIslamicRetrievalStrategy(
    islamicRepo: islamicRepo,
    loreRepo: loreRepo,
    skRepo: skRepo,
    profileRepo: profileRepo,
    webSearchService: webSearchService,
    webVerifier: webVerifier,
    getTavilyApiKey: () async {
      final keyState = ref.read(tavilyApiKeyProvider);
      return keyState.value ?? '';
    },
    isWebSearchAllowed: () async {
      return ref.read(isWebSearchAllowedProvider);
    },
  );
});

final knowledgeRetrievalEngineProvider = Provider<KnowledgeRetrievalEngine>((ref) {
  final strategy = ref.watch(knowledgeRetrievalStrategyProvider);
  return KnowledgeRetrievalEngine(strategy: strategy);
});

/// Stores verified citations per chat session (keyed by chatId).
final chatCitationsProvider = StateProvider.family<List<CitationRecord>, String>((ref, chatId) {
  return [];
});

/// Tracks the latest citation verification result for debugging and UI inspection.
final latestCitationVerificationProvider = StateProvider.family<CitationVerificationResult?, String>((ref, chatId) {
  return null;
});
