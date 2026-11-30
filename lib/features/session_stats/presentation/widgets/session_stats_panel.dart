import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../providers/session_stats_providers.dart';
import '../../domain/entities/session_statistics.dart';
import '../../../prompt_engine/presentation/providers/generation_snapshot_provider.dart';

/// A compact panel displaying session statistics, accessible from the chat screen.
class SessionStatsPanel extends ConsumerWidget {
  final String? chatId;

  const SessionStatsPanel({super.key, this.chatId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(sessionStatsProvider);
    final snapshot = chatId != null ? ref.watch(generationSnapshotProvider(chatId!)) : null;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.65,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.borderOf(context), width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderOf(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Session Statistics',
              style: AppTypography.titleLarge.copyWith(color: AppColors.textPrimaryOf(context)),
            ),
          ),
          const SizedBox(height: 16),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Model Section
                  _buildSectionHeader('Model'),
                  _buildStatRow(context, 'Name', snapshot?.modelName ?? stats.modelName),
                  _buildStatRow(context, 'Quantization', stats.quantization),
                  const SizedBox(height: 16),

                  // Performance Section
                  _buildSectionHeader('Performance'),
                  _buildStatRow(
                    context,
                    'Time to First Token',
                    '${stats.timeToFirstToken.inMilliseconds}ms',
                  ),
                  _buildStatRow(
                    context,
                    'Tokens/sec',
                    stats.tokensPerSecond > 0
                        ? stats.tokensPerSecond.toStringAsFixed(1)
                        : '—',
                  ),
                  const SizedBox(height: 16),

                  // Context Section
                  _buildSectionHeader('Context'),
                  _buildStatRow(context, 'Context Limit', '${snapshot?.contextSize ?? stats.contextLimit} tokens'),
                  _buildStatRow(context, 'Prompt Tokens', '${snapshot?.totalPromptTokens ?? stats.promptTokens}'),
                  _buildContextBar(context, stats, snapshot?.totalPromptTokens, snapshot?.contextSize),
                  const SizedBox(height: 16),

                  // Token Breakdown Section
                  _buildSectionHeader('Token Breakdown'),
                  _buildStatRow(context, 'System (sys+char)', '${snapshot?.systemTokens ?? stats.systemTokens}'),
                  _buildStatRow(context, 'History (live)', '${snapshot?.historyTokens ?? stats.historyTokens}'),
                  if (snapshot != null) ...[
                    _buildStatRow(context, 'Story Knowledge', '${snapshot.storyKnowledgeTokens}'),
                    _buildStatRow(context, 'Lorebook', '${snapshot.lorebookTokens}'),
                  ] else ...[
                    _buildStatRow(context, 'Knowledge (lore+story)', '${stats.knowledgeTokens}'),
                  ],
                  _buildStatRow(context, 'Memory', '${snapshot?.memoryTokens ?? stats.memoryTokens}'),
                  const SizedBox(height: 16),

                  // Lore Section
                  _buildSectionHeader('Knowledge Retrieval'),
                  _buildStatRow(context, 'Injected Entries', '${snapshot?.injectedKnowledge.length ?? stats.activeLoreEntries}'),
                  if (snapshot != null) ...[
                    _buildStatRow(context, 'Total Scanned', '${snapshot.retrievalReport.candidates.length}'),
                    _buildStatRow(context, 'Dynamic Budget', '${snapshot.dynamicBudget}'),
                  ],
                  const SizedBox(height: 16),

                  // Messages Section
                  _buildSectionHeader('Messages'),
                  _buildStatRow(context, 'Total', '${stats.totalMessages}'),
                  _buildStatRow(context, 'In Context (Live)', '${stats.liveMessages}'),
                  _buildStatRow(context, 'Truncated', '${stats.truncatedMessages}'),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.primary,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondaryOf(context)),
          ),
          Text(
            value,
            style: AppTypography.monoSmall.copyWith(
              color: AppColors.textPrimaryOf(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContextBar(BuildContext context, SessionStatistics stats, int? snapshotPromptTokens, int? snapshotContextLimit) {
    final limit = (snapshotContextLimit ?? stats.contextLimit);
    final prompt = (snapshotPromptTokens ?? stats.promptTokens);
    final usage = limit > 0
        ? prompt / limit
        : 0.0;
    final usagePercent = (usage * 100).clamp(0, 100).toStringAsFixed(1);

    Color barColor;
    if (usage < 0.6) {
      barColor = AppColors.primary;
    } else if (usage < 0.85) {
      barColor = AppColors.warning;
    } else {
      barColor = AppColors.error;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Usage',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondaryOf(context)),
              ),
              Text(
                '$usagePercent%',
                style: AppTypography.monoSmall.copyWith(color: barColor),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: usage.clamp(0.0, 1.0).toDouble(),
              backgroundColor: AppColors.surfaceLightOf(context),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
