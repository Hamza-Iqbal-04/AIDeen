import '../../../assistant/data/repositories/assistant_profile_repository.dart';
import '../../../lorebook/domain/repositories/lorebook_repository.dart';
import '../../../story_knowledge/domain/repositories/story_knowledge_repository.dart';
import '../../../qdi/data/repositories/islamic_knowledge_repository.dart';
import '../../../qdi/domain/utils/qdi_parser.dart';
import '../../domain/models/evidence_state.dart';
import '../../domain/models/retrieval_context.dart';
import '../../domain/services/contradiction_detector.dart';
import '../../domain/services/islamic_query_analyzer.dart';
import '../../domain/services/islamic_synonym_expander.dart';
import '../../domain/services/madhab_filter.dart';
import '../../domain/services/reciprocal_rank_fusion.dart';
import '../../domain/services/semantic_embedding_service.dart';
import '../../domain/strategies/knowledge_retrieval_strategy.dart';
import 'keyword_matching_strategy.dart';
import 'dart:developer' as developer;

class HybridIslamicRetrievalStrategy implements KnowledgeRetrievalStrategy {
  final IslamicKnowledgeRepository islamicRepo;
  final LorebookRepository loreRepo;
  final StoryKnowledgeRepository skRepo;
  final AssistantProfileRepository? profileRepo;
  final KeywordMatchingStrategy _keywordFallback;

  static const bool debugRetrieval = true;

  HybridIslamicRetrievalStrategy({
    required this.islamicRepo,
    required this.loreRepo,
    required this.skRepo,
    this.profileRepo,
  }) : _keywordFallback = KeywordMatchingStrategy(loreRepo: loreRepo, skRepo: skRepo);

  @override
  String get name => 'HybridIslamicRetrieval';

  @override
  Future<List<RetrievedEntry>> retrieve(RetrievalContext context) async {
    final userMessage = context.currentUserMessage.trim();
    if (userMessage.isEmpty) {
      return const [];
    }

    if (debugRetrieval) {
      developer.log('=== HYBRID ISLAMIC RETRIEVAL (PHASE 8: SEMANTIC + RRF) ===', name: 'IslamicRetrieval');
      developer.log('Query: "$userMessage"', name: 'IslamicRetrieval');
    }

    // 1. Analyze user query
    final analysis = IslamicQueryAnalyzer.analyze(userMessage);
    if (debugRetrieval) {
      developer.log('Analysis: $analysis', name: 'IslamicRetrieval');
    }

    final List<RetrievedEntry> directChannel = [];
    final List<RetrievedEntry> synonymChannel = [];
    final List<RetrievedEntry> scholarlyChannel = [];

    // --- CHANNEL 1: Direct QDI Citation & Exact Keyword Matches ---
    if (analysis.hasDirectCitation) {
      final directText = await islamicRepo.resolveCitation(userMessage);
      if (directText != null) {
        final citation = analysis.directCitation!;
        final title = citation.type == IslamicSourceType.quran
            ? 'Quran Citation ${citation.chapterOrSurah}:${citation.verseOrHadith}'
            : 'Hadith Citation [${citation.collection ?? 'Hadith'}, #${citation.verseOrHadith}]';

        final entry = RetrievedEntry(
          title: title,
          content: directText,
          category: citation.type == IslamicSourceType.quran ? 'Quran' : 'Hadith',
          source: citation.type == IslamicSourceType.quran ? 'quran' : 'hadith',
          score: 150, // Absolute top priority for explicit citation requests
          tokenCount: (directText.length / 3.8).ceil(),
          matchedKeyword: userMessage,
          matchReason: 'Direct verified QDI citation match',
          baseScore: 150,
          specificityMultiplier: 1.5,
          passedThreshold: true,
          retrievalOrigin: 'qdi_direct_citation',
        );
        directChannel.add(entry);
      }
    }

    final exactQdiResults = await islamicRepo.searchAll(userMessage, limit: 10);
    directChannel.addAll(exactQdiResults);

    // --- CHANNEL 2: Islamic Synonym & Concept Expansion ---
    final expandedSynonyms = IslamicSynonymExpander.expandKeywords(userMessage);
    for (final synonym in expandedSynonyms.take(4)) {
      if (synonym.toLowerCase() != userMessage.toLowerCase() && synonym.length > 2) {
        final synResults = await islamicRepo.searchAll(synonym, limit: 5);
        synonymChannel.addAll(synResults);
      }
    }

    // --- CHANNEL 3: Scholarly Knowledge & Lore ---
    final loreAndSkResults = await _keywordFallback.retrieve(context);
    scholarlyChannel.addAll(loreAndSkResults);

    // --- FUSION: Multi-Channel Reciprocal Rank Fusion (RRF) ---
    final rankedLists = <WeightedRankList>[
      if (directChannel.isNotEmpty)
        WeightedRankList(entries: directChannel, weight: 1.3, channelName: 'QDI Direct'),
      if (synonymChannel.isNotEmpty)
        WeightedRankList(entries: synonymChannel, weight: 1.0, channelName: 'Synonym Expansion'),
      if (scholarlyChannel.isNotEmpty)
        WeightedRankList(entries: scholarlyChannel, weight: 0.9, channelName: 'Scholarly Lore'),
    ];

    List<RetrievedEntry> fusedCandidates = rankedLists.isNotEmpty
        ? ReciprocalRankFusion.fuse(rankedLists: rankedLists)
        : [];

    // --- CHANNEL 4: Dense Semantic Similarity Rescoring ---
    final List<RetrievedEntry> semanticScored = [];
    for (final entry in fusedCandidates) {
      final semanticScore = SemanticEmbeddingService.calculateRelevance(userMessage, entry.content);
      // Blend 70% RRF score + 30% semantic score
      final blendedScore = ((entry.score * 0.70) + (semanticScore * 0.30)).round();

      semanticScored.add(RetrievedEntry(
        title: entry.title,
        content: entry.content,
        category: entry.category,
        source: entry.source,
        score: blendedScore,
        tokenCount: entry.tokenCount,
        matchedKeyword: entry.matchedKeyword,
        matchReason: '${entry.matchReason ?? ''} [Semantic Sim: ${semanticScore.toStringAsFixed(1)}%]'.trim(),
        baseScore: blendedScore,
        specificityMultiplier: entry.specificityMultiplier,
        passedThreshold: blendedScore >= 15,
        retrievalOrigin: entry.retrievalOrigin,
      ));
    }

    // 5. Apply Madhhab Filtering & Prioritization
    String activeMadhhab = 'general';
    String perspectiveMode = 'general';
    if (profileRepo != null) {
      try {
        final profile = await profileRepo!.getProfile();
        activeMadhhab = profile.defaultMadhhab;
        perspectiveMode = profile.perspectiveMode;
      } catch (e) {
        // Fallback to general if profile fetch fails
      }
    }

    final effectiveMode = (perspectiveMode == 'compare') ? 'compare' : activeMadhhab;

    final filteredByMadhhab = MadhabFilter.apply(
      entries: semanticScored,
      activeMadhhabMode: effectiveMode,
      queryMadhhabSignal: analysis.madhhabSignal,
    );

    // 6. Contradiction & Multi-Perspective Tagging
    final contradictionAnalysis = ContradictionDetector.analyze(filteredByMadhhab);
    final finalCandidates = contradictionAnalysis.taggedEntries;

    // 7. Sort candidates: in compare mode, preserve balanced interleaving across schools; in other modes, sort by score descending
    if (effectiveMode != 'compare') {
      finalCandidates.sort((a, b) => b.score.compareTo(a.score));
    }

    // 8. Assess Evidence Confidence State
    final evidenceState = EvidenceStateAssessor.assess(finalCandidates);

    if (debugRetrieval) {
      developer.log(
        'Retrieved ${finalCandidates.length} candidate entries. EvidenceState: ${evidenceState.label}, HasContradiction: ${contradictionAnalysis.hasMultiplePositions}',
        name: 'IslamicRetrieval',
      );
      for (final entry in finalCandidates.take(5)) {
        developer.log('  -> [${entry.score} pts] ${entry.title} (${entry.category})', name: 'IslamicRetrieval');
      }
    }

    return finalCandidates;
  }
}
