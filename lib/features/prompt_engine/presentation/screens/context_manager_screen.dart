import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../session_stats/presentation/providers/session_stats_providers.dart';
import '../../../story_knowledge/presentation/providers/story_knowledge_providers.dart';

class ContextManagerScreen extends ConsumerWidget {
  final String chatId;

  const ContextManagerScreen({
    super.key,
    required this.chatId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(chatMessagesProvider(chatId));
    final stats = ref.watch(sessionStatsProvider);
    final knowledgeAsync = ref.watch(storyKnowledgeEntriesProvider(chatId));
    final skStatus = ref.watch(storyKnowledgeStatusProvider(chatId));
    final skError = ref.watch(storyKnowledgeErrorProvider(chatId));

    final totalHistory = messages.where((m) => m.role != 'system' && !m.isSummary).toList();
    
    // We assume the last 'liveMessages' number of history turns are the active sliding window
    final liveStartIdx = totalHistory.length - stats.liveMessages;
    final liveIds = totalHistory.skip(liveStartIdx < 0 ? 0 : liveStartIdx).map((m) => m.id).toSet();
    
    final truncatedMessages = totalHistory.where((m) => !liveIds.contains(m.id)).toList();
    final pendingProcessingCount = truncatedMessages.where((m) => !m.storyKnowledgeProcessed).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Context Manager (V2)'),
      ),
      body: ResponsiveContainer(
        maxWidth: 900,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overview Stats Row
              Row(
                children: [
                  Expanded(child: _buildMetricCard('Total History', '${totalHistory.length} turns')),
                  const SizedBox(width: 12),
                  Expanded(child: _buildMetricCard('Live Window', '${stats.liveMessages} turns')),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildMetricCard('Truncated', '${truncatedMessages.length} turns')),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      'Pending Processing',
                      '$pendingProcessingCount turns',
                      valueColor: pendingProcessingCount > 0 ? AppColors.warning : AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildMetricCard('Story Knowledge Status', skStatus),
              if (skError != null)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.error),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 150),
                          child: SingleChildScrollView(
                            child: Text(
                              skError,
                              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, size: 16, color: AppColors.error),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: skError));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copied logs to clipboard')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.bolt),
                  label: const Text('Force Extract Story Knowledge'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: pendingProcessingCount > 0
                      ? () {
                          ref.read(chatMessagesProvider(chatId).notifier).forceExtractStoryKnowledge();
                        }
                      : null,
                ),
              ),
              const SizedBox(height: 20),

              // Knowledge Header
              Text(
                'Extracted Consultation Memory',
                style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimaryOf(context)),
              ),
              const SizedBox(height: 4),
              Text(
                'Facts extracted dynamically from earlier messages and injected into the prompt when relevant keywords appear.',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondaryOf(context)),
              ),
              const SizedBox(height: 12),

              // Knowledge list
              Expanded(
                child: knowledgeAsync.when(
                  data: (entries) {
                    if (entries.isEmpty) {
                      return Center(
                        child: Text(
                          'No extracted context memory yet.',
                          style: TextStyle(color: AppColors.textSecondaryOf(context)),
                        ),
                      );
                    }
                    return ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return Card(
                          color: AppColors.surfaceOf(context),
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(
                              entry.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  entry.content,
                                  style: TextStyle(color: AppColors.textSecondaryOf(context)),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    _buildChip('Category', entry.category),
                                    const SizedBox(width: 8),
                                    _buildChip('Keywords', entry.keywords.join(', ')),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Center(child: Text('Error: $e')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, {Color? valueColor}) {
    return Builder(
      builder: (context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderOf(context), width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context))),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTypography.titleMedium.copyWith(color: valueColor ?? AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label, String value) {
    return Builder(
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.surfaceInsetOf(context),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.borderOf(context), width: 0.5),
        ),
        child: Text(
          '$label: $value',
          style: TextStyle(fontSize: 10, color: AppColors.textSecondaryOf(context)),
        ),
      ),
    );
  }
}
