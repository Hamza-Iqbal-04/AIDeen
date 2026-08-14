import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Displays a visual split bar showing live vs compressed history stats.
class HistoryStatsCard extends StatelessWidget {
  final int liveMessageCount;
  final int liveTokenCount;
  final int compressedMessageCount;
  final int compressedTokenCount;

  const HistoryStatsCard({
    super.key,
    required this.liveMessageCount,
    required this.liveTokenCount,
    required this.compressedMessageCount,
    required this.compressedTokenCount,
  });

  @override
  Widget build(BuildContext context) {
    final totalMessages = liveMessageCount + compressedMessageCount;
    final totalTokens = liveTokenCount + compressedTokenCount;
    final liveRatio = totalTokens > 0 ? liveTokenCount / totalTokens : 1.0;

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
          Text(
            'History Breakdown',
            style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),

          // Visual split bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  Flexible(
                    flex: (liveRatio * 100).round().clamp(1, 100),
                    child: Container(color: AppColors.primary),
                  ),
                  Flexible(
                    flex: ((1 - liveRatio) * 100).round().clamp(0, 99),
                    child: Container(color: AppColors.warning.withAlpha(150)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Legend
          Row(
            children: [
              _buildLegendItem(
                color: AppColors.primary,
                label: 'Live',
                messages: liveMessageCount,
                tokens: liveTokenCount,
              ),
              const SizedBox(width: 24),
              _buildLegendItem(
                color: AppColors.warning,
                label: 'Compressed',
                messages: compressedMessageCount,
                tokens: compressedTokenCount,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Total
          Row(
            children: [
              Text(
                'Total: $totalMessages msgs · $totalTokens tokens',
                style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
    required int messages,
    required int tokens,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary),
            ),
            Text(
              '$messages msgs · $tokens t',
              style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted, fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }
}
