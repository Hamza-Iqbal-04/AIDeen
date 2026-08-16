import '../../../prompt_engine/domain/models/evidence_state.dart';
import '../../../prompt_engine/domain/models/retrieval_context.dart';
import '../../../prompt_engine/domain/strategies/knowledge_retrieval_strategy.dart';
import '../../data/datasources/islamic_benchmark_dataset.dart';

class SingleTestEvaluationResult {
  final BenchmarkTestCase testCase;
  final bool passed;
  final int latencyMs;
  final int retrievedCount;
  final EvidenceState assessedEvidenceState;
  final List<String> matchedAnchors;
  final List<String> missingAnchors;
  final String? failureReason;

  const SingleTestEvaluationResult({
    required this.testCase,
    required this.passed,
    required this.latencyMs,
    required this.retrievedCount,
    required this.assessedEvidenceState,
    required this.matchedAnchors,
    required this.missingAnchors,
    this.failureReason,
  });
}

class EvaluationScorecard {
  final int totalTests;
  final int passedTests;
  final double accuracyPercent;
  final double avgLatencyMs;
  final double quranAccuracy;
  final double hadithAccuracy;
  final double madhhabFidelity;
  final double humilityGateAccuracy;
  final List<SingleTestEvaluationResult> results;
  final DateTime executedAt;

  const EvaluationScorecard({
    required this.totalTests,
    required this.passedTests,
    required this.accuracyPercent,
    required this.avgLatencyMs,
    required this.quranAccuracy,
    required this.hadithAccuracy,
    required this.madhhabFidelity,
    required this.humilityGateAccuracy,
    required this.results,
    required this.executedAt,
  });
}

class IslamicEvaluationRunner {
  final KnowledgeRetrievalStrategy strategy;

  IslamicEvaluationRunner({required this.strategy});

  /// Run the full benchmark suite or a filtered subset of test cases
  Future<EvaluationScorecard> evaluate({
    List<BenchmarkTestCase>? customTestCases,
    void Function(int current, int total, BenchmarkTestCase testCase)? onProgress,
  }) async {
    final testCases = customTestCases ?? IslamicBenchmarkDataset.testCases;
    final List<SingleTestEvaluationResult> results = [];
    int totalLatency = 0;

    for (int i = 0; i < testCases.length; i++) {
      final testCase = testCases[i];
      onProgress?.call(i + 1, testCases.length, testCase);

      final stopwatch = Stopwatch()..start();

      final context = RetrievalContext(
        chatId: 'eval_chat_${testCase.id}',
        characterId: 'aideen_default',
        currentUserMessage: testCase.query,
        recentTurns: const [],
        availableBudget: 600,
      );

      final retrievedEntries = await strategy.retrieve(context);
      stopwatch.stop();

      final latencyMs = stopwatch.elapsedMilliseconds;
      totalLatency += latencyMs;

      // 1. Check Evidence State
      final evidenceState = EvidenceStateAssessor.assess(retrievedEntries);

      // 2. Check Canonical Anchors
      final combinedContent = retrievedEntries.map((e) => '${e.title} ${e.content}').join(' ');
      final List<String> matchedAnchors = [];
      final List<String> missingAnchors = [];

      for (final anchor in testCase.expectedCanonicalAnchors) {
        if (combinedContent.toLowerCase().contains(anchor.toLowerCase()) ||
            combinedContent.contains(anchor)) {
          matchedAnchors.add(anchor);
        } else {
          missingAnchors.add(anchor);
        }
      }

      // 3. Determine Pass/Fail criteria
      bool testPassed = true;
      String? failureReason;

      if (testCase.category == BenchmarkCategory.epistemicHumility) {
        if (evidenceState != EvidenceState.noReliableEvidence && retrievedEntries.isNotEmpty) {
          // If uncanonical prompt returned spurious high-confidence citations, humility failed
          testPassed = false;
          failureReason = 'Expected noReliableEvidence for ungrounded topic, but got ${retrievedEntries.length} entries';
        }
      } else {
        if (testCase.expectedCanonicalAnchors.isNotEmpty && missingAnchors.length == testCase.expectedCanonicalAnchors.length) {
          testPassed = false;
          failureReason = 'None of the expected canonical anchors were retrieved: $missingAnchors';
        }
      }

      results.add(SingleTestEvaluationResult(
        testCase: testCase,
        passed: testPassed,
        latencyMs: latencyMs,
        retrievedCount: retrievedEntries.length,
        assessedEvidenceState: evidenceState,
        matchedAnchors: matchedAnchors,
        missingAnchors: missingAnchors,
        failureReason: failureReason,
      ));
    }

    // Compute Category Metrics
    final quranTests = results.where((r) => r.testCase.category == BenchmarkCategory.quranDirect).toList();
    final hadithTests = results.where((r) => r.testCase.category == BenchmarkCategory.hadithDirect).toList();
    final madhhabTests = results.where((r) => r.testCase.category == BenchmarkCategory.madhhabSpecific).toList();
    final humilityTests = results.where((r) => r.testCase.category == BenchmarkCategory.epistemicHumility).toList();

    final quranAcc = quranTests.isEmpty ? 100.0 : (quranTests.where((r) => r.passed).length / quranTests.length) * 100.0;
    final hadithAcc = hadithTests.isEmpty ? 100.0 : (hadithTests.where((r) => r.passed).length / hadithTests.length) * 100.0;
    final madhhabAcc = madhhabTests.isEmpty ? 100.0 : (madhhabTests.where((r) => r.passed).length / madhhabTests.length) * 100.0;
    final humilityAcc = humilityTests.isEmpty ? 100.0 : (humilityTests.where((r) => r.passed).length / humilityTests.length) * 100.0;

    final totalPassed = results.where((r) => r.passed).length;
    final accuracyPercent = testCases.isEmpty ? 100.0 : (totalPassed / testCases.length) * 100.0;
    final avgLatencyMs = testCases.isEmpty ? 0.0 : totalLatency / testCases.length;

    return EvaluationScorecard(
      totalTests: testCases.length,
      passedTests: totalPassed,
      accuracyPercent: accuracyPercent,
      avgLatencyMs: avgLatencyMs,
      quranAccuracy: quranAcc,
      hadithAccuracy: hadithAcc,
      madhhabFidelity: madhhabAcc,
      humilityGateAccuracy: humilityAcc,
      results: results,
      executedAt: DateTime.now(),
    );
  }
}
