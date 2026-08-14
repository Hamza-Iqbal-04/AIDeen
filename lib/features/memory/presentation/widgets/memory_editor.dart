import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/memory_entry.dart';
import '../providers/memory_providers.dart';

/// A bottom sheet widget for managing persistent memory entries within a chat.
class MemoryEditor extends ConsumerStatefulWidget {
  final String chatId;

  const MemoryEditor({super.key, required this.chatId});

  @override
  ConsumerState<MemoryEditor> createState() => _MemoryEditorState();
}

class _MemoryEditorState extends ConsumerState<MemoryEditor> {
  @override
  Widget build(BuildContext context) {
    final memoriesAsync = ref.watch(memoriesForChatProvider(widget.chatId));
    final tokenCountAsync = ref.watch(memoryTokenCountProvider(widget.chatId));

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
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
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Persistent Memory',
                      style: AppTypography.titleLarge.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    tokenCountAsync.when(
                      data: (count) => Text(
                        '$count tokens in memory',
                        style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted),
                      ),
                      loading: () => const SizedBox.shrink(),
                      error: (e, st) => const SizedBox.shrink(),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                  tooltip: 'Add Memory',
                  onPressed: () => _showAddMemoryDialog(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Memory entries are always injected into the prompt context. Pinned entries have highest priority.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 12),

          // Memory list
          Flexible(
            child: memoriesAsync.when(
              data: (memories) {
                if (memories.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.psychology_outlined, size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 8),
                        Text(
                          'No memories yet.',
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Add facts, rules, or context that the AI should always remember.',
                          style: AppTypography.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shrinkWrap: true,
                  itemCount: memories.length,
                  itemBuilder: (context, idx) {
                    final memory = memories[idx];
                    return _MemoryTile(
                      memory: memory,
                      onEdit: () => _showEditMemoryDialog(memory),
                      onDelete: () => _handleDelete(memory),
                      onTogglePin: () => _handleTogglePin(memory),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text('Error: $err', style: TextStyle(color: AppColors.error)),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _showAddMemoryDialog() async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Memory'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'e.g. The user prefers to be called "Commander". Rachel is allergic to magic.',
              border: OutlineInputBorder(),
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Memory content is required.' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (formKey.currentState?.validate() == true) {
                final now = DateTime.now();
                final content = controller.text.trim();
                final entry = MemoryEntry(
                  id: const Uuid().v4(),
                  chatId: widget.chatId,
                  content: content,
                  pinned: false,
                  tokenCount: content.split(' ').length, // approximate until model counts
                  createdAt: now,
                  updatedAt: now,
                );
                final repo = ref.read(memoryRepositoryProvider);
                await repo.saveMemory(entry);
                ref.invalidate(memoriesForChatProvider(widget.chatId));
                ref.invalidate(memoryTokenCountProvider(widget.chatId));
                if (context.mounted) Navigator.of(context).pop();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditMemoryDialog(MemoryEntry memory) async {
    final controller = TextEditingController(text: memory.content);
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Memory'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            maxLines: 4,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            validator: (val) => val == null || val.trim().isEmpty ? 'Memory content is required.' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (formKey.currentState?.validate() == true) {
                final content = controller.text.trim();
                final updated = memory.copyWith(
                  content: content,
                  tokenCount: content.split(' ').length,
                  updatedAt: DateTime.now(),
                );
                final repo = ref.read(memoryRepositoryProvider);
                await repo.saveMemory(updated);
                ref.invalidate(memoriesForChatProvider(widget.chatId));
                ref.invalidate(memoryTokenCountProvider(widget.chatId));
                if (context.mounted) Navigator.of(context).pop();
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDelete(MemoryEntry memory) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Memory'),
        content: const Text('Remove this memory entry? It will no longer be injected into context.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final repo = ref.read(memoryRepositoryProvider);
      await repo.deleteMemory(memory.id);
      ref.invalidate(memoriesForChatProvider(widget.chatId));
      ref.invalidate(memoryTokenCountProvider(widget.chatId));
    }
  }

  Future<void> _handleTogglePin(MemoryEntry memory) async {
    final repo = ref.read(memoryRepositoryProvider);
    await repo.setPinned(memory.id, !memory.pinned);
    ref.invalidate(memoriesForChatProvider(widget.chatId));
  }
}

class _MemoryTile extends StatelessWidget {
  final MemoryEntry memory;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTogglePin;

  const _MemoryTile({
    required this.memory,
    required this.onEdit,
    required this.onDelete,
    required this.onTogglePin,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: memory.pinned ? AppColors.primary.withAlpha(100) : AppColors.border,
          width: memory.pinned ? 1.0 : 0.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (memory.pinned)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(Icons.push_pin, size: 14, color: AppColors.primary),
                  ),
                Expanded(
                  child: Text(
                    memory.content,
                    style: AppTypography.bodyMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${memory.tokenCount}t',
                  style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted),
                ),
                const Spacer(),
                InkWell(
                  onTap: onTogglePin,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      memory.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                      size: 16,
                      color: memory.pinned ? AppColors.primary : AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onEdit,
                  borderRadius: BorderRadius.circular(4),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.edit_outlined, size: 16, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(4),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.delete_outline, size: 16, color: AppColors.error),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
