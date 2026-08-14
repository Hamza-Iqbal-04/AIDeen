import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../chat/domain/entities/history_summary.dart';
import '../../../chat/presentation/providers/chat_providers.dart';

/// Displays compressed history stats and allows editing/regenerating summaries.
class HistorySummaryEditor extends ConsumerStatefulWidget {
  final String chatId;

  const HistorySummaryEditor({super.key, required this.chatId});

  @override
  ConsumerState<HistorySummaryEditor> createState() => _HistorySummaryEditorState();
}

class _HistorySummaryEditorState extends ConsumerState<HistorySummaryEditor> {
  List<HistorySummary> _summaries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSummaries();
  }

  Future<void> _loadSummaries() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(chatRepositoryProvider);
      final list = await repo.getHistorySummaries(widget.chatId);
      setState(() => _summaries = list);
    } catch (_) {
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final totalTokens = _summaries.fold<int>(0, (sum, s) => sum + s.tokenCount);
    final totalCompressed = _summaries.fold<int>(0, (sum, s) => sum + s.messagesCompressed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stats row
        Row(
          children: [
            _buildStatBadge('${_summaries.length} summaries'),
            const SizedBox(width: 8),
            _buildStatBadge('$totalTokens tokens'),
            const SizedBox(width: 8),
            _buildStatBadge('$totalCompressed msgs compressed'),
          ],
        ),
        const SizedBox(height: 12),

        if (_summaries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'No compressed history. Summaries appear when messages are truncated from context.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
            ),
          )
        else
          ..._summaries.map((summary) => _buildSummaryCard(summary)),
      ],
    );
  }

  Widget _buildStatBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Text(
        text,
        style: AppTypography.monoSmall.copyWith(color: AppColors.secondary),
      ),
    );
  }

  Widget _buildSummaryCard(HistorySummary summary) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              summary.content,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${summary.tokenCount}t · ${summary.messagesCompressed} msgs',
                  style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted, fontSize: 10),
                ),
                if (summary.isManuallyEdited) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withAlpha(30),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      'EDITED',
                      style: AppTypography.monoSmall.copyWith(color: AppColors.warning, fontSize: 8),
                    ),
                  ),
                ],
                const Spacer(),
                InkWell(
                  onTap: () => _showEditDialog(summary),
                  borderRadius: BorderRadius.circular(4),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.edit_outlined, size: 16, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditDialog(HistorySummary summary) async {
    final controller = TextEditingController(text: summary.content);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Summary'),
        content: TextFormField(
          controller: controller,
          maxLines: 6,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final updated = summary.copyWith(
                content: controller.text.trim(),
                isManuallyEdited: true,
                generatedAt: DateTime.now(),
              );
              final repo = ref.read(chatRepositoryProvider);
              await repo.saveHistorySummary(updated);
              if (context.mounted) Navigator.of(context).pop();
              _loadSummaries();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
