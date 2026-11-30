import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../prompt_engine/presentation/providers/prompt_engine_providers.dart';
import '../../data/datasources/islamic_benchmark_dataset.dart';
import '../../domain/services/islamic_evaluation_runner.dart';

class EvaluationBenchmarkScreen extends ConsumerStatefulWidget {
  const EvaluationBenchmarkScreen({super.key});

  @override
  ConsumerState<EvaluationBenchmarkScreen> createState() =>
      _EvaluationBenchmarkScreenState();
}

class _EvaluationBenchmarkScreenState
    extends ConsumerState<EvaluationBenchmarkScreen> {
  bool _isRunning = false;
  EvaluationScorecard? _scorecard;
  int _currentProgress = 0;
  int _totalProgress = 0;
  String _currentQuery = '';

  Future<void> _runBenchmark() async {
    setState(() {
      _isRunning = true;
      _currentProgress = 0;
      _totalProgress = IslamicBenchmarkDataset.testCases.length;
      _currentQuery = 'Initializing evaluation suite...';
    });

    try {
      final strategy = ref.read(knowledgeRetrievalStrategyProvider);
      final runner = IslamicEvaluationRunner(strategy: strategy);

      final scorecard = await runner.evaluate(
        onProgress: (current, total, testCase) {
          if (mounted) {
            setState(() {
              _currentProgress = current;
              _totalProgress = total;
              _currentQuery = testCase.query;
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _scorecard = scorecard;
          _isRunning = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isRunning = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Benchmark Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      appBar: AppBar(
        title: Text(
          'Islamic Evaluation Harness',
          style: TextStyle(
            color: AppColors.textPrimaryOf(context),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.backgroundOf(context),
        elevation: 0,
        shape: Border(
          bottom: BorderSide(color: AppColors.borderOf(context), width: 0.5),
        ),
      ),
      body: ResponsiveContainer(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeaderCard(isDark),
            const SizedBox(height: 16),
            if (_isRunning) _buildProgressCard(),
            if (_scorecard != null) ...[
              _buildScorecardGrid(_scorecard!),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.only(left: 6, bottom: 8),
                child: Text(
                  'TEST CASE BREAKDOWN (${_scorecard!.passedTests}/${_scorecard!.totalTests} PASSED)',
                  style: TextStyle(
                    color: AppColors.textMutedOf(context),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.borderOf(context),
                    width: 0.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (int i = 0; i < _scorecard!.results.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 0.5,
                          thickness: 0.5,
                          color: AppColors.borderOf(context),
                        ),
                      _buildResultItem(_scorecard!.results[i]),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Theological Verification Benchmark',
            style: TextStyle(
              color: AppColors.textPrimaryOf(context),
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Evaluates Quran precision, Hadith retrieval, Madhhab fidelity, and Humility gating.',
            style: TextStyle(
              color: AppColors.textMutedOf(context),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor:
                    isDark ? Colors.white : const Color(0xFF1C1C1E),
                foregroundColor: isDark ? Colors.black : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _isRunning ? null : _runBenchmark,
              child: _isRunning
                  ? const CupertinoActivityIndicator()
                  : const Text(
                      'Run Suite',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    final progress =
        _totalProgress > 0 ? _currentProgress / _totalProgress : 0.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Running Test $_currentProgress of $_totalProgress',
                style: TextStyle(
                  color: AppColors.textPrimaryOf(context),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.emerald,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.surfaceLightOf(context),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.emerald),
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            _currentQuery,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textMutedOf(context),
              fontSize: 12.5,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScorecardGrid(EvaluationScorecard scorecard) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: 'Pass Rate',
                value: '${scorecard.accuracyPercent.toStringAsFixed(1)}%',
                color: scorecard.accuracyPercent >= 90
                    ? AppColors.emerald
                    : AppColors.warning,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: 'Avg Latency',
                value: '${scorecard.avgLatencyMs.toStringAsFixed(0)} ms',
                color: AppColors.textPrimaryOf(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: 'Quran Recall',
                value: '${scorecard.quranAccuracy.toStringAsFixed(0)}%',
                color: AppColors.textPrimaryOf(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: 'Hadith Accuracy',
                value: '${scorecard.hadithAccuracy.toStringAsFixed(0)}%',
                color: AppColors.textPrimaryOf(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: 'Madhhab Fidelity',
                value: '${scorecard.madhhabFidelity.toStringAsFixed(0)}%',
                color: AppColors.textPrimaryOf(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: 'Humility Gating',
                value: '${scorecard.humilityGateAccuracy.toStringAsFixed(0)}%',
                color: AppColors.textPrimaryOf(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textMutedOf(context),
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(SingleTestEvaluationResult result) {
    final tc = result.testCase;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                result.passed
                    ? CupertinoIcons.check_mark_circled_solid
                    : CupertinoIcons.xmark_circle_fill,
                color: result.passed ? AppColors.emerald : AppColors.error,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tc.query,
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(context),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tc.description,
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLightOf(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${result.latencyMs} ms',
                  style: AppTypography.monoSmall.copyWith(
                    color: AppColors.textMutedOf(context),
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
          if (result.matchedAnchors.isNotEmpty) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 28),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: result.matchedAnchors
                    .map(
                      (a) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          a,
                          style: const TextStyle(
                            color: AppColors.emerald,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          if (result.failureReason != null) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 28),
              child: Text(
                'Failure: ${result.failureReason}',
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
