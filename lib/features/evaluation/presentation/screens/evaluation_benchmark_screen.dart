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
  ConsumerState<EvaluationBenchmarkScreen> createState() => _EvaluationBenchmarkScreenState();
}

class _EvaluationBenchmarkScreenState extends ConsumerState<EvaluationBenchmarkScreen> {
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
          SnackBar(content: Text('Benchmark Error: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Islamic Evaluation Harness',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      body: ResponsiveContainer(
        maxWidth: 800,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 16),
            if (_isRunning) _buildProgressCard(),
            if (_scorecard != null) ...[
              _buildScorecardGrid(_scorecard!),
              const SizedBox(height: 24),
              Text(
                'Test Case Breakdown (${_scorecard!.passedTests}/${_scorecard!.totalTests} Passed)',
                style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ..._scorecard!.results.map(_buildResultItem),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(CupertinoIcons.chart_bar_square_fill, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Canonical Ground-Truth Benchmark',
                      style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Evaluates Quran precision, Hadith retrieval, Madhhab fidelity, and Humility gating.',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
              onPressed: _isRunning ? null : _runBenchmark,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isRunning)
                    const CupertinoActivityIndicator(color: Colors.white)
                  else
                    const Icon(CupertinoIcons.play_arrow_solid, size: 16, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    _isRunning ? 'Evaluating...' : 'Run Islamic Benchmark Suite',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    final progress = _totalProgress > 0 ? _currentProgress / _totalProgress : 0.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withAlpha(80), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Running Test $_currentProgress of $_totalProgress',
                style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTypography.monoSmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.border,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            _currentQuery,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted, fontStyle: FontStyle.italic),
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
                title: 'Overall Pass Rate',
                value: '${scorecard.accuracyPercent.toStringAsFixed(1)}%',
                color: scorecard.accuracyPercent >= 90 ? Colors.green : Colors.orange,
                icon: CupertinoIcons.checkmark_seal_fill,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                title: 'Avg Latency',
                value: '${scorecard.avgLatencyMs.toStringAsFixed(0)} ms',
                color: AppColors.primary,
                icon: CupertinoIcons.timer,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: 'Quran Precision',
                value: '${scorecard.quranAccuracy.toStringAsFixed(0)}%',
                color: AppColors.primary,
                icon: CupertinoIcons.book_fill,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                title: 'Hadith Accuracy',
                value: '${scorecard.hadithAccuracy.toStringAsFixed(0)}%',
                color: AppColors.primary,
                icon: CupertinoIcons.doc_text_fill,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: 'Madhhab Fidelity',
                value: '${scorecard.madhhabFidelity.toStringAsFixed(0)}%',
                color: AppColors.primary,
                icon: CupertinoIcons.shield_fill,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                title: 'Humility Gating',
                value: '${scorecard.humilityGateAccuracy.toStringAsFixed(0)}%',
                color: AppColors.primary,
                icon: CupertinoIcons.lock_shield_fill,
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
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                title,
                style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(SingleTestEvaluationResult result) {
    final tc = result.testCase;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: result.passed ? AppColors.border : AppColors.error.withAlpha(120),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                result.passed ? CupertinoIcons.check_mark_circled_solid : CupertinoIcons.xmark_circle_fill,
                color: result.passed ? Colors.green : AppColors.error,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tc.query,
                      style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tc.description,
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${result.latencyMs} ms',
                  style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted, fontSize: 10),
                ),
              ),
            ],
          ),
          if (result.matchedAnchors.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              children: result.matchedAnchors.map((a) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withAlpha(20),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.green.withAlpha(60), width: 0.5),
                ),
                child: Text(
                  '✓ $a',
                  style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.w600),
                ),
              )).toList(),
            ),
          ],
          if (result.failureReason != null) ...[
            const SizedBox(height: 4),
            Text(
              'Failure: ${result.failureReason}',
              style: AppTypography.labelSmall.copyWith(color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }
}
