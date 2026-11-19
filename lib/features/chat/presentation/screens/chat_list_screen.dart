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

    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    if (isApple) {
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
                onPressed: () {
                  Navigator.pop(ctx);
                  _executeCreateChat(profile.id, titleController.text, userController.text, defaultTitle);
                },
                child: const Text('Start'),
              ),
            ],
          );
        },
      );
    } else {
      // Android Material 3 Adaptive Dialog
      await showDialog<void>(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            backgroundColor: AppColors.surfaceOf(ctx),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text(
              'Start New Consultation',
              style: TextStyle(
                color: AppColors.textPrimaryOf(ctx),
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Set the consultation topic and your name:',
                    style: TextStyle(
                      color: AppColors.textSecondaryOf(ctx),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    style: TextStyle(color: AppColors.textPrimaryOf(ctx), fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Chat Name',
                      labelStyle: TextStyle(color: AppColors.textMutedOf(ctx), fontSize: 13),
                      hintText: 'e.g. Fiqh of Prayer',
                      hintStyle: TextStyle(color: AppColors.textMutedOf(ctx), fontSize: 13),
                      filled: true,
                      fillColor: AppColors.surfaceLightOf(ctx),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.borderOf(ctx), width: 0.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.borderOf(ctx), width: 0.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: userController,
                    style: TextStyle(color: AppColors.textPrimaryOf(ctx), fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Your Name',
                      labelStyle: TextStyle(color: AppColors.textMutedOf(ctx), fontSize: 13),
                      hintText: 'Your Name (e.g. Hamza)',
                      hintStyle: TextStyle(color: AppColors.textMutedOf(ctx), fontSize: 13),
                      filled: true,
                      fillColor: AppColors.surfaceLightOf(ctx),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.borderOf(ctx), width: 0.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.borderOf(ctx), width: 0.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancel', style: TextStyle(color: AppColors.textMutedOf(ctx))),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  _executeCreateChat(profile.id, titleController.text, userController.text, defaultTitle);
                },
                child: const Text('Start'),
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> _executeCreateChat(String profileId, String rawTitle, String rawUser, String defaultTitle) async {
    final chosenTitle = rawTitle.trim().isNotEmpty ? rawTitle.trim() : defaultTitle;
    final chosenUser = rawUser.trim().isNotEmpty ? rawUser.trim() : 'User';

    setState(() => _isCreating = true);
    try {
      final repository = ref.read(chatRepositoryProvider);
      final session = await repository.createChat(
        profileId,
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
  }

  @override
  Widget build(BuildContext context) {
    final chatsAsync = ref.watch(chatListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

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
        centerTitle: isApple,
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
                    child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                  )
                : Icon(
                    isApple ? CupertinoIcons.square_pencil : Icons.edit_square,
                    color: AppColors.primary,
                    size: 20,
                  ),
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
                          isApple ? CupertinoIcons.book : Icons.auto_stories_outlined,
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
                              const CircularProgressIndicator.adaptive(strokeWidth: 2),
                              const SizedBox(width: 8),
                            ] else ...[
                              Icon(
                                isApple ? CupertinoIcons.chat_bubble_fill : Icons.chat_bubble,
                                size: 16,
                                color: Colors.white,
                              ),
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
                  // Adaptive Search Bar
                  isApple
                      ? CupertinoSearchTextField(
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
                        )
                      : Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceOf(context),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.borderOf(context),
                              width: 0.5,
                            ),
                          ),
                          child: TextField(
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                              });
                            },
                            style: TextStyle(
                              color: AppColors.textPrimaryOf(context),
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search consultations...',
                              hintStyle: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 14,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: AppColors.textMutedOf(context),
                                size: 20,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                          ),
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
                    // Squircle Grouped Card (22px radius)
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
                                  isApple ? CupertinoIcons.chat_bubble_text : Icons.chat_bubble_outline_rounded,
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
                                    isApple ? CupertinoIcons.ellipsis_circle : Icons.more_vert,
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
                                  isApple ? CupertinoIcons.chevron_right : Icons.chevron_right,
                                  size: 14,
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
          loading: () => const Center(child: CircularProgressIndicator.adaptive()),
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
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    if (isApple) {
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
    } else {
      // Android Grounded Bottom Sheet with ripple feedback
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.borderOf(context),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      chat.title,
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: AppColors.primary),
                  title: Text('Rename', style: TextStyle(color: AppColors.textPrimaryOf(context))),
                  onTap: () {
                    Navigator.pop(context);
                    _handleRenameChat(context, ref, chat);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: AppColors.error),
                  title: const Text('Delete', style: TextStyle(color: AppColors.error)),
                  onTap: () {
                    Navigator.pop(context);
                    _handleDeleteChat(context, ref, chat);
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  Future<void> _handleRenameChat(
    BuildContext context,
    WidgetRef ref,
    ChatSession chat,
  ) async {
    final controller = TextEditingController(text: chat.title);
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    final confirm = await (isApple
        ? showCupertinoDialog<bool>(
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
          )
        : showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                backgroundColor: AppColors.surfaceOf(context),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                title: Text(
                  'Rename Consultation',
                  style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 18, fontWeight: FontWeight.w600),
                ),
                content: TextField(
                  controller: controller,
                  autofocus: true,
                  style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 14),
                  decoration: InputDecoration(
                    labelText: 'Consultation Title',
                    filled: true,
                    fillColor: AppColors.surfaceLightOf(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.borderOf(context), width: 0.5),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text('Cancel', style: TextStyle(color: AppColors.textMutedOf(context))),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Save'),
                  ),
                ],
              );
            },
          ));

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
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    final confirm = await (isApple
        ? showCupertinoDialog<bool>(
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
          )
        : showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.surfaceOf(context),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text('Delete Consultation', style: TextStyle(color: AppColors.textPrimaryOf(context))),
              content: Text(
                'Are you sure you want to delete this consultation? This will remove all messages permanently.',
                style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 14),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text('Cancel', style: TextStyle(color: AppColors.textMutedOf(context))),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ));

    if (confirm == true) {
      final repository = ref.read(chatRepositoryProvider);
      await repository.deleteChat(chat.id);
      ref.invalidate(chatListProvider);
    }
  }
}
