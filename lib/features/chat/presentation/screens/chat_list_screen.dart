import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../presentation/providers/chat_providers.dart';
import '../../domain/entities/chat_session.dart';
import '../../../characters/presentation/providers/character_providers.dart';
import '../../../characters/domain/entities/character.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final chatsAsync = ref.watch(chatListProvider);
    final charactersAsync = ref.watch(characterListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Chats',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.background,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      body: ResponsiveContainer(
        maxWidth: 800,
        child: charactersAsync.when(
        data: (characters) {
          // Build character map for fast local lookup
          final characterMap = {for (final c in characters) c.id: c};

          return chatsAsync.when(
            data: (chats) {
              // Apply search filter
              final filteredChats = chats.where((chat) {
                final character = characterMap[chat.characterId];
                final query = _searchQuery.toLowerCase();
                final titleMatch = chat.title.toLowerCase().contains(query);
                final nameMatch =
                    character?.name.toLowerCase().contains(query) ?? false;
                return titleMatch || nameMatch;
              }).toList();

              if (chats.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        CupertinoIcons.chat_bubble_2,
                        color: AppColors.textMuted,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No active chats.',
                        style: AppTypography.titleLarge.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Go to the Characters tab to start roleplay.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CupertinoButton(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                        onPressed: () {
                          // Route back to characters tab
                          context.go('/characters');
                        },
                        child: const Text(
                          'View Characters',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 12,
                  bottom: 100,
                ),
                child: Column(
                  children: [
                    // Search Bar
                    CupertinoSearchTextField(
                      placeholder: 'Search chats or characters...',
                      placeholderStyle: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textMuted,
                      ),
                      style: const TextStyle(color: AppColors.textPrimary),
                      backgroundColor: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    if (filteredChats.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Text(
                          'No matching chats found.',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      )
                    else
                      // Premium Inset Grouped List Box
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.border,
                            width: 0.5,
                          ),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: filteredChats.length,
                          separatorBuilder: (context, idx) => const Divider(
                            height: 0.5,
                            thickness: 0.5,
                            color: AppColors.border,
                            indent: 76,
                          ),
                          itemBuilder: (context, idx) {
                            final chat = filteredChats[idx];
                            final character = characterMap[chat.characterId];

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              leading: _buildAvatar(character),
                              title: Text(
                                chat.title,
                                style: AppTypography.titleMedium.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  '${character?.name ?? 'Unknown'} · ${DateFormat('MMMd').add_jm().format(chat.updatedAt)}',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      CupertinoIcons.ellipsis_circle,
                                      size: 20,
                                      color: AppColors.textMuted,
                                    ),
                                    onPressed: () => _showChatActionsSheet(
                                      context,
                                      ref,
                                      chat,
                                    ),
                                  ),
                                  const Icon(
                                    CupertinoIcons.chevron_right,
                                    size: 14,
                                    color: AppColors.textMuted,
                                  ),
                                ],
                              ),
                              onTap: () {
                                context.push('/chats/${chat.id}');
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error loading chats: $err')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Center(child: Text('Error loading characters: $err')),
        ),
      ),
    );
  }

  Widget _buildAvatar(Character? character) {
    final avatar = character?.avatarBytes;

    if (avatar != null) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(avatar, fit: BoxFit.cover),
        ),
      );
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 0.5),
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          character?.name.isNotEmpty == true
              ? character!.name[0].toUpperCase()
              : '?',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.background,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showChatActionsSheet(
    BuildContext context,
    WidgetRef ref,
    ChatSession chat,
  ) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text('Chat Options for "${chat.title}"'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _handleRenameChat(context, ref, chat);
            },
            child: const Text('Rename'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              _handleDeleteChat(context, ref, chat);
            },
            child: const Text('Delete'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  Future<void> _handleRenameChat(
    BuildContext context,
    WidgetRef ref,
    ChatSession chat,
  ) async {
    final controller = TextEditingController(text: chat.title);
    final confirm = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Rename Chat'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: CupertinoTextField(
            controller: controller,
            placeholder: 'Chat Title',
            autofocus: true,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (confirm == true && controller.text.trim().isNotEmpty) {
      final repository = ref.read(chatRepositoryProvider);
      await repository.updateChat(chat.copyWith(title: controller.text.trim()));
      ref.invalidate(chatListProvider);
    }
  }

  Future<void> _handleDeleteChat(
    BuildContext context,
    WidgetRef ref,
    ChatSession chat,
  ) async {
    final confirm = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Chat History'),
        content: const Text(
          'Are you sure you want to delete this chat session? This will remove all messages permanently.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final repository = ref.read(chatRepositoryProvider);
      await repository.deleteChat(chat.id);
      ref.invalidate(chatListProvider);
    }
  }
}
