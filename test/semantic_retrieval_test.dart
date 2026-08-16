import 'package:flutter_test/flutter_test.dart';
import 'package:aideen/features/prompt_engine/domain/strategies/knowledge_retrieval_strategy.dart';
import 'package:aideen/features/prompt_engine/domain/services/semantic_embedding_service.dart';
import 'package:aideen/features/prompt_engine/domain/services/islamic_synonym_expander.dart';
import 'package:aideen/features/prompt_engine/domain/services/reciprocal_rank_fusion.dart';

void main() {
  group('Phase 8: Semantic Retrieval & Embeddings Tests', () {
    test('VectorUtils calculates correct cosine similarity', () {
      final vecA = [1.0, 0.0, 1.0, 0.0];
      final vecB = [1.0, 0.0, 1.0, 0.0];
      final vecC = [0.0, 1.0, 0.0, 1.0];

      // Exact same vectors = 1.0
      expect(VectorUtils.cosineSimilarity(vecA, vecB), closeTo(1.0, 0.001));

      // Orthogonal vectors = 0.0
      expect(VectorUtils.cosineSimilarity(vecA, vecC), closeTo(0.0, 0.001));

      // Empty vectors handle gracefully
      expect(VectorUtils.cosineSimilarity([], []), equals(0.0));
    });

    test('SemanticEmbeddingService generates unit-normalized vectors and scores related texts higher', () {
      final query = 'verse of the throne Ayat al-Kursi Allah';
      final textRelated = 'Allahu la ilaha illa Huwa Ayat al-Kursi the living eternal';
      final textUnrelated = 'Cooking recipe for baking bread in oven with flour';

      final vQuery = SemanticEmbeddingService.generateEmbedding(query);
      final vRelated = SemanticEmbeddingService.generateEmbedding(textRelated);
      final vUnrelated = SemanticEmbeddingService.generateEmbedding(textUnrelated);

      // Verify unit length
      expect(VectorUtils.magnitude(vQuery), closeTo(1.0, 0.01));
      expect(VectorUtils.magnitude(vRelated), closeTo(1.0, 0.01));
      expect(VectorUtils.magnitude(vUnrelated), closeTo(1.0, 0.01));

      final scoreRelated = SemanticEmbeddingService.calculateRelevance(query, textRelated);
      final scoreUnrelated = SemanticEmbeddingService.calculateRelevance(query, textUnrelated);

      expect(scoreRelated, greaterThan(scoreUnrelated));
      expect(scoreRelated, greaterThan(25.0));
    });

    test('IslamicSynonymExpander expands canonical Islamic concepts and transliterations', () {
      // Test Ayat al-Kursi / Throne Verse
      final throneSynonyms = IslamicSynonymExpander.expandKeywords('Tell me about the verse of the throne');
      expect(throneSynonyms, contains('ayat al-kursi'));
      expect(throneSynonyms, contains('throne verse'));
      expect(IslamicSynonymExpander.identifyConcept('what is ayatul kursi?'), equals('ayat_al_kursi'));

      // Test Wudu / Ablution
      final wuduSynonyms = IslamicSynonymExpander.expandKeywords('how to perform ablution before prayer');
      expect(wuduSynonyms, contains('wudu'));
      expect(wuduSynonyms, contains('taharah'));
      expect(IslamicSynonymExpander.identifyConcept('steps of wudu'), equals('wudu'));

      // Test Salah / Prayer
      final salahSynonyms = IslamicSynonymExpander.expandKeywords('rules of namaz in congregation');
      expect(salahSynonyms, contains('salah'));
      expect(salahSynonyms, contains('prayer'));

      // Test Fasting / Sawm
      final sawmSynonyms = IslamicSynonymExpander.expandKeywords('eating during ramadan roza fast');
      expect(sawmSynonyms, contains('sawm'));
      expect(sawmSynonyms, contains('fasting'));
    });

    test('ReciprocalRankFusion merges multiple ranked search channels fairly', () {
      final docA = RetrievedEntry(
        title: 'Ayat al-Kursi (Quran 2:255)',
        content: 'Allahu la ilaha illa Huwa...',
        category: 'Quran',
        source: 'quran',
        score: 100,
        tokenCount: 30,
      );

      final docB = RetrievedEntry(
        title: 'Hadith on Virtues of Ayat al-Kursi',
        content: 'Whoever recites Ayat al-Kursi after every prayer...',
        category: 'Hadith',
        source: 'hadith',
        score: 90,
        tokenCount: 25,
      );

      final docC = RetrievedEntry(
        title: 'Tafsir Ibn Kathir 2:255',
        content: 'Explanation of the Throne verse...',
        category: 'Tafsir',
        source: 'lore',
        score: 80,
        tokenCount: 50,
      );

      // Channel 1: QDI Direct matches Doc A first, then Doc B
      final list1 = WeightedRankList(
        entries: [docA, docB],
        weight: 1.2,
        channelName: 'QDI Direct',
      );

      // Channel 2: Synonym search matches Doc A first, then Doc C
      final list2 = WeightedRankList(
        entries: [docA, docC],
        weight: 1.0,
        channelName: 'Synonym Search',
      );

      final fused = ReciprocalRankFusion.fuse(
        rankedLists: [list1, list2],
      );

      // Doc A was ranked #1 in both channels, so it should be #1 with the highest fused score
      expect(fused.first.title, equals(docA.title));
      expect(fused.first.score, greaterThan(fused[1].score));
      expect(fused.first.matchReason, contains('RRF Fusion'));
      expect(fused.first.matchReason, contains('QDI Direct'));
      expect(fused.first.matchReason, contains('Synonym Search'));
    });
  });
}
