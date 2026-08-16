import '../../../assistant/data/repositories/assistant_profile_repository.dart';
import '../../../lorebook/domain/repositories/lorebook_repository.dart';
import '../../../story_knowledge/domain/repositories/story_knowledge_repository.dart';
import '../../../qdi/data/repositories/islamic_knowledge_repository.dart';
import '../../../qdi/domain/utils/qdi_parser.dart';
import '../../domain/models/evidence_state.dart';
import '../../domain/models/retrieval_context.dart';
import '../../domain/services/contradiction_detector.dart';
import '../../domain/services/islamic_query_analyzer.dart';
import '../../domain/services/madhab_filter.dart';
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
      developer.log('=== HYBRID ISLAMIC RETRIEVAL ===', name: 'IslamicRetrieval');
      developer.log('Query: "$userMessage"', name: 'IslamicRetrieval');
    }

    // 1. Analyze user query
    final analysis = IslamicQueryAnalyzer.analyze(userMessage);
    if (debugRetrieval) {
      developer.log('Analysis: $analysis', name: 'IslamicRetrieval');
    }

    final List<RetrievedEntry> candidates = [];
    final Set<String> seenKeys = {};

    void addCandidate(RetrievedEntry entry) {
      final key = '${entry.title}|${entry.category}'.toLowerCase();
      if (!seenKeys.contains(key)) {
        seenKeys.add(key);
        candidates.add(entry);
      }
    }

    // 2. Direct QDI Citation Resolution (Highest Priority: 120+ pts)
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
        addCandidate(entry);
      }
    }

    // 3. Search QDI Quran & Hadith Database
    final qdiResults = await islamicRepo.searchAll(userMessage, limit: 10);
    for (final entry in qdiResults) {
      addCandidate(entry);
    }

    // Also search specific topic keywords if primary topics detected
    if (qdiResults.isEmpty && analysis.extractedKeywords.isNotEmpty) {
      for (final keyword in analysis.extractedKeywords.take(3)) {
        if (keyword.length > 3) {
          final keywordResults = await islamicRepo.searchAll(keyword, limit: 5);
          for (final entry in keywordResults) {
            addCandidate(entry);
          }
        }
      }
    }

    // 4. Search Custom Lore & Scholarly Books (via KeywordMatchingStrategy)
    final loreAndSkResults = await _keywordFallback.retrieve(context);
    for (final entry in loreAndSkResults) {
      addCandidate(entry);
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
      entries: candidates,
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
