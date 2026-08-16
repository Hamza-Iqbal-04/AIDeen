import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:drift/native.dart';
import 'package:aideen/database/app_database.dart';
import 'package:aideen/features/qdi/data/repositories/islamic_knowledge_repository.dart';
import 'package:aideen/features/qdi/data/services/islamic_knowledge_seeder.dart';
import 'package:aideen/features/web_search/data/services/tavily_islamic_search_service.dart';
import 'package:aideen/features/web_search/data/services/duckduckgo_islamic_search_service.dart';
import 'package:aideen/features/web_search/domain/services/web_evidence_verifier.dart';
import 'package:aideen/features/prompt_engine/data/strategies/hybrid_islamic_retrieval_strategy.dart';
import 'package:aideen/features/prompt_engine/domain/models/retrieval_context.dart';
import 'package:aideen/features/lorebook/domain/repositories/lorebook_repository.dart';
import 'package:aideen/features/story_knowledge/domain/repositories/story_knowledge_repository.dart';
import 'package:aideen/features/lorebook/domain/entities/lorebook.dart';
import 'package:aideen/features/lorebook/domain/entities/lore_entry.dart';
import 'package:aideen/features/story_knowledge/domain/entities/story_knowledge.dart';

class _FakeLoreRepo implements LorebookRepository {
  @override
  Future<List<Lorebook>> getLorebooks({String? characterId}) async => [];
  @override
  Future<List<LoreEntry>> getLoreEntries(String bookId) async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value([]);
}

class _FakeSkRepo implements StoryKnowledgeRepository {
  @override
  Future<List<StoryKnowledge>> getEntries(String chatId) async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value([]);
}

void main() {
  group('Phase 10: Web Mode (Tavily Islamic Search & Privacy Guard) Tests', () {
    late AppDatabase db;
    late IslamicKnowledgeRepository repo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await IslamicKnowledgeSeeder(db).seedIfEmpty();
      repo = IslamicKnowledgeRepositoryImpl(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('TavilyIslamicSearchService formulates enriched Islamic queries', () {
      final query1 = TavilyIslamicSearchService.formulateIslamicQuery('crypto staking halal?');
      expect(query1, contains('crypto staking halal?'));
      expect(query1, contains('Islamic ruling'));

      final query2 = TavilyIslamicSearchService.formulateIslamicQuery('wudu bleeding', targetMadhhab: 'hanafi');
      expect(query2, contains('hanafi fiqh'));
    });

    test('TavilyIslamicSearchService executes mock HTTP search and parses results', () async {
      final mockClient = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['api_key'], equals('tvly-test-123'));
        expect(body['include_domains'], isNotEmpty);

        final fakeResponse = {
          'results': [
            {
              'title': 'Ruling on Medical Inhalers while Fasting - SeekersGuidance',
              'url': 'https://seekersguidance.org/answers/fasting/inhalers-ramadan',
              'content': 'According to contemporary fiqh councils, the use of asthma inhalers does not invalidate the fast according to several major scholars.',
              'score': 0.92,
            },
            {
              'title': 'Ayat al-Kursi Explanation and Virtues',
              'url': 'https://quran.com/2/255',
              'content': 'Quran 2:255 is the greatest verse in the Book of Allah.',
              'score': 0.95,
            }
          ]
        };
        return http.Response(jsonEncode(fakeResponse), 200, headers: {'content-type': 'application/json'});
      });

      final service = TavilyIslamicSearchService(client: mockClient);
      final results = await service.search(apiKey: 'tvly-test-123', query: 'asthma inhaler fasting');

      expect(results.length, equals(2));
      expect(results[0].title, contains('SeekersGuidance'));
      expect(results[0].domain, equals('seekersguidance.org'));
      expect(results[1].domain, equals('quran.com'));
    });

    test('WebEvidenceVerifier cross-checks web snippets with canonical QDI and attaches verification', () async {
      final verifier = WebEvidenceVerifier(knowledgeRepo: repo);

      final webResults = [
        const TavilySearchResult(
          title: 'Ayat al-Kursi Explanation',
          url: 'https://quran.com/2/255',
          content: 'The Prophet said the greatest verse is Quran 2:255.',
          score: 0.95,
          domain: 'quran.com',
        ),
        const TavilySearchResult(
          title: 'Ruling on Modern Stock Trading',
          url: 'https://islamqa.info/en/answers/1067',
          content: 'Trading in equities is permissible subject to financial screening ratios.',
          score: 0.85,
          domain: 'islamqa.info',
        ),
      ];

      final verified = await verifier.verifyAndConvert(webResults);

      expect(verified.length, equals(2));
      // First result contains "Quran 2:255" and should match canonical QDI
      expect(verified[0].hasVerifiedCanonicalAnchor, isTrue);
      expect(verified[0].entry.category, equals('Verified Online Scholarly Source'));
      expect(verified[0].entry.content, contains('VERIFIED CANONICAL CITATION FOUND'));
      expect(verified[0].entry.content, contains('Al-Baqarah'));

      // Second result is general contemporary ruling
      expect(verified[1].hasVerifiedCanonicalAnchor, isFalse);
      expect(verified[1].entry.category, equals('Contemporary / Web Resource'));
    });

    test('HybridIslamicRetrievalStrategy respects Privacy Guard when offline mode is enforced', () async {
      bool mockCalled = false;
      final mockClient = MockClient((request) async {
        mockCalled = true;
        return http.Response('{}', 200);
      });

      final webService = TavilyIslamicSearchService(client: mockClient);

      final strategy = HybridIslamicRetrievalStrategy(
        islamicRepo: repo,
        loreRepo: _FakeLoreRepo(),
        skRepo: _FakeSkRepo(),
        webSearchService: webService,
        getTavilyApiKey: () async => 'tvly-test-123',
        isWebSearchAllowed: () async => false, // 100% Offline Privacy Mode
      );

      final context = RetrievalContext(
        chatId: 'test_chat',
        characterId: 'aideen_default',
        currentUserMessage: 'Is synthetic lab-grown meat halal according to contemporary scholars?',
        recentTurns: const [],
        availableBudget: 500,
      );

      final results = await strategy.retrieve(context);

      // Web search MUST NOT be called when privacy mode is privateOnly
      expect(mockCalled, isFalse);
      expect(results, isNotNull);
    });

    test('HybridIslamicRetrievalStrategy performs Web Search when privacy allows and fuses results', () async {
      final mockClient = MockClient((request) async {
        final fakeResponse = {
          'results': [
            {
              'title': 'Contemporary Ruling on Lab-Grown Cultivated Meat',
              'url': 'https://seekersguidance.org/answers/halal/lab-meat-ruling',
              'content': 'Contemporary scholars hold that if the initial stem cells are sourced from a halal-slaughtered animal and the growth medium is pure, it is permissible.',
              'score': 0.90,
            }
          ]
        };
        return http.Response(jsonEncode(fakeResponse), 200, headers: {'content-type': 'application/json'});
      });

      final webService = TavilyIslamicSearchService(client: mockClient);

      final strategy = HybridIslamicRetrievalStrategy(
        islamicRepo: repo,
        loreRepo: _FakeLoreRepo(),
        skRepo: _FakeSkRepo(),
        webSearchService: webService,
        getTavilyApiKey: () async => 'tvly-test-123',
        isWebSearchAllowed: () async => true, // Online Web Search Enabled
      );

      final context = RetrievalContext(
        chatId: 'test_chat',
        characterId: 'aideen_default',
        currentUserMessage: 'Is synthetic lab-grown meat halal according to contemporary scholars?',
        recentTurns: const [],
        availableBudget: 500,
      );

      final results = await strategy.retrieve(context);

      expect(results.any((e) => e.source == 'web' || e.retrievalOrigin == 'tavily_web_search'), isTrue);
      expect(results.any((e) => e.title.toLowerCase().contains('seekersguidance')), isTrue);
    });

    test('DuckDuckGoIslamicSearchService formulates query and parses keyless HTML results', () async {
      final query = DuckDuckGoIslamicSearchService.formulateDuckDuckGoQuery('is dropshipping permissible');
      expect(query, contains('site:quran.com'));
      expect(query, contains('site:sunnah.com'));
      expect(query, contains('site:seekersguidance.org'));
      expect(query, contains('is dropshipping permissible'));

      final mockHtml = '''
        <div class="result results_links results_links_deep web-result">
          <div class="result__body">
            <h2 class="result__title">
              <a class="result__url" href="https://seekersguidance.org/answers/hanafi-fiqh/dropshipping-conditions"></a>
              <a class="result__snippet" href="https://seekersguidance.org/answers/hanafi-fiqh/dropshipping-conditions">
                Dropshipping is permissible provided agency or salam contract conditions are met.
              </a>
            </h2>
          </div>
        </div>
      ''';

      final mockClient = MockClient((request) async {
        expect(request.body.contains('dropshipping'), isTrue);
        return http.Response(mockHtml, 200);
      });

      final ddgService = DuckDuckGoIslamicSearchService(client: mockClient);
      final results = await ddgService.search(query: 'is dropshipping permissible');

      expect(results, isNotEmpty);
      expect(results[0].url, contains('seekersguidance.org'));
      expect(results[0].domain, equals('seekersguidance.org'));
      expect(results[0].content, contains('Dropshipping is permissible'));
    });
  });
}
