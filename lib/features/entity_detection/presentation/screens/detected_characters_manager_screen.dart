import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/chat_detected_entity.dart';
import '../../data/repositories/chat_detected_entities_repository_impl.dart';
import 'character_details_screen.dart';
import 'pipeline_diagnostics_screen.dart';

class DetectedCharactersManagerScreen extends ConsumerWidget {
  final String chatId;
  final String universe;

  const DetectedCharactersManagerScreen({
    super.key,
    required this.chatId,
    required this.universe,
  });

  String _formatDate(int timestamp) {
    if (timestamp == 0) return 'Never';
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.month}/${date.day}/${date.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(chatDetectedEntitiesRepositoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'Detected Characters',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report, color: Colors.orange),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PipelineDiagnosticsScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<ChatDetectedEntity>>(
        stream: repository.watchEntitiesForChat(chatId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final entities = snapshot.data ?? [];

          if (entities.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.person_2, size: 64, color: AppColors.textMuted.withOpacity(0.5)),
                    const SizedBox(height: 16),
                    const Text(
                      'No Characters Detected Yet',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'As you roleplay and characters are mentioned in messages, their portraits will be detected, downloaded, and managed here automatically.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.4),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: entities.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final entity = entities[index];
              final localFile = entity.localImageFile;

              return InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CharacterDetailsScreen(
                        entity: entity,
                        chatId: chatId,
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      // Thumbnail portrait
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 52,
                          height: 52,
                          color: AppColors.surfaceLight,
                          child: localFile != null
                              ? Image.file(localFile, fit: BoxFit.cover)
                              : entity.searchStatus == 'loading'
                                  ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                                  : const Icon(CupertinoIcons.person, color: AppColors.textSecondary, size: 28),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entity.characterName,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (entity.isLocked) ...[
                                  const SizedBox(width: 6),
                                  const Icon(CupertinoIcons.lock_fill, size: 14, color: AppColors.primary),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${entity.universe != null && entity.universe!.isNotEmpty ? entity.universe! : "Unknown Universe"} • Seen ${_formatDate(entity.lastSeen)}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (entity.aliases.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Aliases: ${entity.aliases.join(", ")}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11.5,
                                  fontStyle: FontStyle.italic,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(CupertinoIcons.chevron_right, size: 18, color: AppColors.textMuted),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
