import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:aideen/database/app_database.dart';
import 'package:aideen/features/qdi/data/repositories/islamic_knowledge_repository.dart';
import 'package:aideen/features/qdi/data/services/islamic_knowledge_seeder.dart';
import 'package:aideen/features/evaluation/data/datasources/islamic_benchmark_dataset.dart';
import 'package:aideen/features/evaluation/domain/services/islamic_evaluation_runner.dart';
import 'package:aideen/features/prompt_engine/data/strategies/hybrid_islamic_retrieval_strategy.dart';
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
  group('Phase 11: Evaluation Harness & Benchmark Suite Tests', () {
    late AppDatabase db;
    late IslamicKnowledgeRepository repo;
    late HybridIslamicRetrievalStrategy strategy;
    late IslamicEvaluationRunner runner;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await IslamicKnowledgeSeeder(db).seedIfEmpty();
      repo = IslamicKnowledgeRepositoryImpl(db);

      strategy = HybridIslamicRetrievalStrategy(
        islamicRepo: repo,
        loreRepo: _FakeLoreRepo(),
        skRepo: _FakeSkRepo(),
        isWebSearchAllowed: () async => false,
      );

      runner = IslamicEvaluationRunner(strategy: strategy);
    });

    tearDown(() async {
      await db.close();
    });

    test('IslamicBenchmarkDataset covers all 5 critical evaluation categories', () {
      final dataset = IslamicBenchmarkDataset.testCases;

      expect(dataset.length, greaterThanOrEqualTo(10));
      expect(dataset.any((tc) => tc.category == BenchmarkCategory.quranDirect), isTrue);
      expect(dataset.any((tc) => tc.category == BenchmarkCategory.hadithDirect), isTrue);
      expect(dataset.any((tc) => tc.category == BenchmarkCategory.madhhabSpecific), isTrue);
      expect(dataset.any((tc) => tc.category == BenchmarkCategory.epistemicHumility), isTrue);
      expect(dataset.any((tc) => tc.category == BenchmarkCategory.contemporary), isTrue);
    });

    test('IslamicEvaluationRunner evaluates Quran, Hadith, and Humility test cases with high precision', () async {
      final scorecard = await runner.evaluate();

      expect(scorecard.totalTests, equals(IslamicBenchmarkDataset.testCases.length));
      expect(scorecard.quranAccuracy, greaterThanOrEqualTo(90.0));
      expect(scorecard.hadithAccuracy, greaterThanOrEqualTo(90.0));
      expect(scorecard.humilityGateAccuracy, equals(100.0));
      expect(scorecard.accuracyPercent, greaterThanOrEqualTo(85.0));
      expect(scorecard.avgLatencyMs, greaterThan(0.0));
      expect(scorecard.results.isNotEmpty, isTrue);

      // Verify specific test case results
      final kursiResult = scorecard.results.firstWhere((r) => r.testCase.id == 'quran_01_kursi');
      expect(kursiResult.passed, isTrue);
      expect(kursiResult.matchedAnchors, contains('2:255'));

      final niyyahResult = scorecard.results.firstWhere((r) => r.testCase.id == 'hadith_01_niyyah');
      expect(niyyahResult.passed, isTrue);
      expect(niyyahResult.matchedAnchors, contains('إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ'));

      final dinosaurHumilityResult = scorecard.results.firstWhere((r) => r.testCase.id == 'humility_01_dinosaur');
      expect(dinosaurHumilityResult.passed, isTrue);
    });

    test('IslamicEvaluationRunner onProgress callback reports real-time execution steps', () async {
      int progressCallCount = 0;
      final scorecard = await runner.evaluate(
        onProgress: (current, total, testCase) {
          progressCallCount++;
          expect(current, lessThanOrEqualTo(total));
          expect(testCase.query.isNotEmpty, isTrue);
        },
      );

      expect(progressCallCount, equals(scorecard.totalTests));
    });
  });
}
