import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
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
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return CupertinoAlertDialog(
          title: const Text('Start New Consultation'),
          content: Padding(
            padding: const EdgeInsets.only(top: 14.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Set the consultation topic and your name:',
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Chat Name',
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                CupertinoTextField(
                  controller: titleController,
                  placeholder: 'e.g. Fiqh of Prayer, Ramadan Inquiries',
                  placeholderStyle: TextStyle(
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    fontSize: 14,
                  ),
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    fontSize: 14,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceLight : const Color(0xFFE9E9EB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      width: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your Name',
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                CupertinoTextField(
                  controller: userController,
                  placeholder: 'Your Name (e.g. Hamza)',
                  placeholderStyle: TextStyle(
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    fontSize: 14,
                  ),
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    fontSize: 14,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceLight : const Color(0xFFE9E9EB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      width: 0.5,
                    ),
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatsAsync = ref.watch(chatListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      appBar: AppBar(
        title: Text(
          'AIDeen',
          style: TextStyle(
            color: AppColors.textPrimaryOf(context),
            fontWeight: FontWeight.w600,
            fontSize: 17,
            letterSpacing: -0.4,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.backgroundOf(context),
        shape: Border(
          bottom: BorderSide(color: AppColors.borderOf(context), width: 0.5),
        ),
        actions: [
          IconButton(
            icon: _isCreating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CupertinoActivityIndicator(color: AppColors.primary),
                  )
                : const Icon(CupertinoIcons.square_pencil, color: AppColors.primary, size: 20),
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
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(context),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.borderOf(context),
                            width: 0.5,
                          ),
                        ),
                        child: Icon(
                          CupertinoIcons.book,
                          color: AppColors.textSecondaryOf(context),
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Welcome to AIDeen',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your private, on-device Islamic AI assistant.\nExplore verified Quran verses, authentic Hadiths, and scholarly jurisprudence.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMutedOf(context),
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 24),
                      CupertinoButton(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        onPressed: _isCreating ? null : _handleCreateNewChat,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isCreating) ...[
                              const CupertinoActivityIndicator(color: Colors.white),
                              const SizedBox(width: 8),
                            ] else ...[
                              const Icon(CupertinoIcons.chat_bubble_fill, size: 16, color: Colors.white),
                              const SizedBox(width: 8),
                            ],
                            const Text(
                              'Start Consultation',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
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
                top: 14,
                bottom: 80,
              ),
              child: Column(
                children: [
                  // Clean Apple Search Bar
                  CupertinoSearchTextField(
                    placeholder: 'Search consultations...',
                    placeholderStyle: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 14,
                    ),
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(context),
                      fontSize: 14,
                    ),
                    backgroundColor: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(12),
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
                        style: TextStyle(
                          color: AppColors.textMutedOf(context),
                          fontSize: 14,
                        ),
                      ),
                    )
                  else
                    // Apple Inset Grouped Squircle Card (22px radius)
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceOf(context),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AppColors.borderOf(context),
                          width: 0.5,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredChats.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 0.5,
                          thickness: 0.5,
                          color: AppColors.borderOf(context),
                          indent: 64,
                        ),
                        itemBuilder: (context, index) {
                          final chat = filteredChats[index];

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            leading: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkSurfaceLight : const Color(0xFFF2F2F7),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.borderOf(context),
                                  width: 0.5,
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  CupertinoIcons.chat_bubble_text,
                                  color: AppColors.textSecondaryOf(context),
                                  size: 19,
                                ),
                              ),
                            ),
                            title: Text(
                              chat.title,
                              style: TextStyle(
                                color: AppColors.textPrimaryOf(context),
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 2.0),
                              child: Text(
                                'AIDeen · ${DateFormat('MMMd').add_jm().format(chat.updatedAt)}',
                                style: TextStyle(
                                  color: AppColors.textMutedOf(context),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    CupertinoIcons.ellipsis_circle,
                                    size: 19,
                                    color: AppColors.textMutedOf(context),
                                  ),
                                  onPressed: () => _showChatActionsSheet(
                                    context,
                                    ref,
                                    chat,
                                  ),
                                ),
                                Icon(
                                  CupertinoIcons.chevron_right,
                                  size: 13,
                                  color: AppColors.textMutedOf(context),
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
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return CupertinoAlertDialog(
          title: const Text('Rename Consultation'),
          content: Padding(
            padding: const EdgeInsets.only(top: 12.0),
            child: CupertinoTextField(
              controller: controller,
              placeholder: 'Consultation Title',
              autofocus: true,
              style: TextStyle(
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceLight : const Color(0xFFE9E9EB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.5,
                ),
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
        );
      },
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
