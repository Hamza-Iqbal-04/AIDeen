import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../settings/presentation/providers/chat_defaults_provider.dart';
import '../../domain/entities/story_knowledge.dart';
import '../providers/story_knowledge_providers.dart';

class StoryKnowledgeScreen extends ConsumerStatefulWidget {
  final String chatId;

  const StoryKnowledgeScreen({super.key, required this.chatId});

  @override
  ConsumerState<StoryKnowledgeScreen> createState() => _StoryKnowledgeScreenState();
}

class _StoryKnowledgeScreenState extends ConsumerState<StoryKnowledgeScreen> {
  String _selectedCategoryFilter = 'all';

  final List<String> _categories = ['all', 'character', 'location', 'item', 'event', 'general'];

  Future<void> _triggerCompaction(BuildContext context) async {
    final statusNotifier = ref.read(storyKnowledgeStatusProvider(widget.chatId).notifier);
    statusNotifier.state = 'Compacting Story Memory...';

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Compacting Story Knowledge...'), duration: Duration(seconds: 2)),
    );

    try {
      final compactor = ref.read(storyKnowledgeCompactorProvider);
      final chatDefaults = ref.read(chatDefaultsProvider);

      final result = await compactor.compactAll(
        chatId: widget.chatId,
        thresholdTokens: chatDefaults.skCompactionThreshold,
        targetMaxTokens: chatDefaults.skCompactionTarget,
        chatDefaults: chatDefaults,
      );

      if (mounted) {
        if (result.compacted > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Compaction complete. ${result.compacted} entries compacted, ${result.tokensSaved} tokens saved.')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nothing to compact.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Compaction failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        statusNotifier.state = 'Idle';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(storyKnowledgeEntriesProvider(widget.chatId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Story Knowledge',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
        backgroundColor: AppColors.background,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.compress, color: AppColors.primary),
            onPressed: () {
              final status = ref.read(storyKnowledgeStatusProvider(widget.chatId));
              if (status == 'Idle' || status.contains('✓') || status.contains('No new')) {
                _triggerCompaction(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Cannot compact while background task is running ($status)')),
                );
              }
            },
            tooltip: 'Compact Now',
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.plus, color: AppColors.primary),
            onPressed: () => _showEditDialog(context, null),
            tooltip: 'Add Entry',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Category filter chips
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategoryFilter == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        cat[0].toUpperCase() + cat.substring(1),
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textMuted,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surfaceLight,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategoryFilter = cat;
                          });
                        }
                      },
                    ),
                  );
                },
              ),
            ),

            // Entries list
            Expanded(
              child: ResponsiveContainer(
                maxWidth: 900,
                child: entriesAsync.when(
                  data: (entries) {
                    final filtered = entries.where((e) {
                      if (_selectedCategoryFilter == 'all') return true;
                      return e.category.toLowerCase() == _selectedCategoryFilter.toLowerCase();
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.square_stack_3d_down_right,
                              size: 48,
                              color: AppColors.textMuted.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No story knowledge entries found.',
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final entry = filtered[index];
                        return _buildEntryCard(context, entry);
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(
                    child: Text('Error loading story knowledge: $err', style: const TextStyle(color: AppColors.error)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryCard(BuildContext context, StoryKnowledge entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row (Category, Pin, Edit, Delete)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 4),
            child: Row(
              children: [
                // Category Tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    entry.category.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Importance rating tag
                _buildImportanceTag(entry.importance),
                const Spacer(),
                // Pin button
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    entry.pinned ? CupertinoIcons.pin_fill : CupertinoIcons.pin,
                    color: entry.pinned ? AppColors.primary : AppColors.textMuted,
                    size: 18,
                  ),
                  onPressed: () async {
                    final updated = entry.copyWith(pinned: !entry.pinned);
                    await ref.read(storyKnowledgeRepositoryProvider).saveEntry(updated);
                  },
                ),
                const SizedBox(width: 12),
                // Edit button
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(CupertinoIcons.pencil, color: AppColors.textMuted, size: 18),
                  onPressed: () => _showEditDialog(context, entry),
                ),
                const SizedBox(width: 12),
                // Delete button
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(CupertinoIcons.trash, color: AppColors.error, size: 18),
                  onPressed: () => _confirmDelete(context, entry),
                ),
              ],
            ),
          ),

          // Title & Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  entry.content,
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),

          // Keywords list
          if (entry.keywords.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: entry.keywords.map((kw) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: Text(
                      kw,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  );
                }).toList(),
              ),
            )
          else
            const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildImportanceTag(Importance importance) {
    final color = switch (importance) {
      Importance.critical => AppColors.error,
      Importance.high => Colors.orange,
      Importance.medium => AppColors.primary,
      Importance.low => AppColors.textMuted,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3), width: 0.5),
      ),
      child: Text(
        importance.name.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, StoryKnowledge? existing) {
    final isEdit = existing != null;
    final titleController = TextEditingController(text: existing?.title ?? '');
    final contentController = TextEditingController(text: existing?.content ?? '');
    final keywordsController = TextEditingController(text: existing?.keywords.join(', ') ?? '');
    
    String category = existing?.category ?? 'general';
    Importance importance = existing?.importance ?? Importance.medium;

    showCupertinoDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => CupertinoAlertDialog(
          title: Text(isEdit ? 'Edit Story Knowledge' : 'Add Story Knowledge'),
          content: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  CupertinoTextField(
                    controller: titleController,
                    placeholder: 'Title',
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border, width: 0.5),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Content
                  CupertinoTextField(
                    controller: contentController,
                    placeholder: 'Content facts...',
                    maxLines: 4,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border, width: 0.5),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Keywords
                  CupertinoTextField(
                    controller: keywordsController,
                    placeholder: 'Keywords (comma-separated)',
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border, width: 0.5),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Category dropdown/selector
                  const Text('Category:', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: AppColors.surface,
                        value: category.toLowerCase(),
                        items: ['character', 'location', 'item', 'event', 'general'].map((c) {
                          return DropdownMenuItem<String>(
                            value: c,
                            child: Text(
                              c[0].toUpperCase() + c.substring(1),
                              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              category = val;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Importance selector
                  const Text('Importance:', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Importance>(
                        dropdownColor: AppColors.surface,
                        value: importance,
                        items: Importance.values.map((i) {
                          return DropdownMenuItem<Importance>(
                            value: i,
                            child: Text(
                              i.name.toUpperCase(),
                              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              importance = val;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () async {
                final title = titleController.text.trim();
                final content = contentController.text.trim();
                if (title.isEmpty || content.isEmpty) return;

                final List<String> keywords = keywordsController.text
                    .split(',')
                    .map((k) => k.trim())
                    .where((k) => k.isNotEmpty)
                    .toList();
                if (keywords.isEmpty) {
                  keywords.add(title);
                }

                final entry = StoryKnowledge(
                  id: existing?.id ?? '', // Repo generates UUID if empty
                  chatId: widget.chatId,
                  category: category,
                  title: title,
                  content: content,
                  keywords: keywords,
                  importance: importance,
                  pinned: existing?.pinned ?? false,
                  source: existing?.source ?? 'user',
                  confidence: existing?.confidence ?? 1.0,
                  lastChunkIndex: existing?.lastChunkIndex ?? 0,
                  createdAt: existing?.createdAt ?? DateTime.now(),
                  updatedAt: DateTime.now(),
                );

                await ref.read(storyKnowledgeRepositoryProvider).saveEntry(entry);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, StoryKnowledge entry) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Entry'),
        content: Text('Are you sure you want to delete "${entry.title}"? This cannot be undone.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              await ref.read(storyKnowledgeRepositoryProvider).deleteEntry(entry.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
