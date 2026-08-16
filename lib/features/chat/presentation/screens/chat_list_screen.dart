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
import '../../../assistant/data/repositories/assistant_profile_repository.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  String _searchQuery = '';
  bool _isCreating = false;

  Future<void> _handleCreateNewChat() async {
    final profile = await ref.read(assistantProfileRepositoryProvider).getProfile();
    final defaultTitle = 'Consultation with ${profile.displayName}';
    final titleController = TextEditingController(text: defaultTitle);
    final userController = TextEditingController(text: 'User');

    if (!mounted) return;

    await showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Start New Consultation'),
        content: Padding(
          padding: const EdgeInsets.only(top: 14.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Set the consultation topic and your name:',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 12),
              const Text(
                'Chat Name',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              CupertinoTextField(
                controller: titleController,
                placeholder: 'e.g. Fiqh of Prayer, Ramadan Inquiries',
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your Name',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              CupertinoTextField(
                controller: userController,
                placeholder: 'Your Name (e.g. Hamza)',
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () async {
              final chosenTitle = titleController.text.trim().isNotEmpty
                  ? titleController.text.trim()
                  : defaultTitle;
              final chosenUser = userController.text.trim().isNotEmpty
                  ? userController.text.trim()
                  : 'User';

              Navigator.pop(ctx);

              setState(() => _isCreating = true);
              try {
                final repository = ref.read(chatRepositoryProvider);
                final session = await repository.createChat(
                  profile.id,
                  chosenTitle,
                  userName: chosenUser,
                );
                ref.invalidate(chatListProvider);

                if (mounted) {
                  context.push('/chats/${session.id}');
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to start consultation: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              } finally {
                if (mounted) {
                  setState(() => _isCreating = false);
                }
              }
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatsAsync = ref.watch(chatListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'AIDeen',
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
        actions: [
          IconButton(
            icon: _isCreating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CupertinoActivityIndicator(color: AppColors.primary),
                  )
                : const Icon(CupertinoIcons.square_pencil, color: AppColors.primary),
            tooltip: 'New Consultation',
            onPressed: _isCreating ? null : _handleCreateNewChat,
          ),
        ],
      ),
      body: ResponsiveContainer(
        maxWidth: 800,
        child: chatsAsync.when(
          data: (chats) {
            final query = _searchQuery.toLowerCase().trim();
            final filteredChats = chats.where((chat) {
              if (query.isEmpty) return true;
              return chat.title.toLowerCase().contains(query) ||
                  query.contains('aideen') ||
                  query.contains('consultation');
            }).toList();

            if (chats.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(30),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary.withAlpha(80),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          CupertinoIcons.sparkles,
                          color: AppColors.secondary,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Welcome to AIDeen',
                        style: AppTypography.titleLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Your private, on-device Islamic AI assistant.\nExplore verified Quran verses, authentic Hadiths, and scholarly jurisprudence.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 28),
                      CupertinoButton(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                        onPressed: _isCreating ? null : _handleCreateNewChat,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isCreating) ...[
                              const CupertinoActivityIndicator(color: Colors.white),
                              const SizedBox(width: 8),
                            ] else ...[
                              const Icon(CupertinoIcons.chat_bubble_fill, size: 18, color: Colors.white),
                              const SizedBox(width: 8),
                            ],
                            const Text(
                              'Start Consultation',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
                    placeholder: 'Search consultations...',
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
                        'No matching consultations found.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.border,
                          width: 0.5,
                        ),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredChats.length,
                        separatorBuilder: (context, index) => const Divider(
                          height: 1,
                          color: AppColors.border,
                          indent: 72,
                        ),
                        itemBuilder: (context, index) {
                          final chat = filteredChats[index];

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border, width: 0.5),
                                gradient: const LinearGradient(
                                  colors: [AppColors.primary, AppColors.secondary],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: const Center(
                                child: Icon(
                                  CupertinoIcons.sparkles,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                            ),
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
                                'AIDeen · ${DateFormat('MMMd').add_jm().format(chat.updatedAt)}',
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
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Error loading consultations: $err',
                style: const TextStyle(color: AppColors.error),
                textAlign: TextAlign.center,
              ),
            ),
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
        title: Text('Options for "${chat.title}"'),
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
        title: const Text('Rename Consultation'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: CupertinoTextField(
            controller: controller,
            placeholder: 'Consultation Title',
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
        title: const Text('Delete Consultation'),
        content: const Text(
          'Are you sure you want to delete this consultation? This will remove all messages permanently.',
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
