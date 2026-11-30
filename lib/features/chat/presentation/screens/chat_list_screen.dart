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
  bool _isEditingList = false;

  Future<void> _handleCreateNewChat() async {
    final profile = await ref.read(assistantProfileRepositoryProvider).getProfile();
    final defaultTitle = 'Consultation with ${profile.displayName}';
    final titleController = TextEditingController(text: defaultTitle);
    final userController = TextEditingController(text: 'User');

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final isDark = AppColors.isDark(ctx);
        return Dialog(
          backgroundColor: AppColors.surfaceOf(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: AppColors.borderOf(ctx), width: 0.5),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Start New Consultation',
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(ctx),
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Set the consultation topic and your name:',
                    style: TextStyle(
                      color: AppColors.textMutedOf(ctx),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chat Name',
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(ctx),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titleController,
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(ctx),
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Fiqh of Prayer, Ramadan Inquiries',
                      hintStyle: TextStyle(
                        color: AppColors.textMutedOf(ctx),
                        fontSize: 13,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceInsetOf(ctx),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.borderOf(ctx),
                          width: 0.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.borderOf(ctx),
                          width: 0.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 1.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your Name',
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(ctx),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: userController,
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(ctx),
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Your Name',
                      hintStyle: TextStyle(
                        color: AppColors.textMutedOf(ctx),
                        fontSize: 13,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceInsetOf(ctx),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.borderOf(ctx),
                          width: 0.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.borderOf(ctx),
                          width: 0.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 1.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.surfaceLightOf(ctx),
                            foregroundColor: AppColors.textPrimaryOf(ctx),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor:
                                isDark ? Colors.white : const Color(0xFF1C1C1E),
                            foregroundColor:
                                isDark ? Colors.black : Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _executeCreateChat(
                              profile.id,
                              titleController.text,
                              userController.text,
                              defaultTitle,
                            );
                          },
                          child: const Text(
                            'Start',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _executeCreateChat(
    String profileId,
    String rawTitle,
    String rawUser,
    String defaultTitle,
  ) async {
    final chosenTitle =
        rawTitle.trim().isNotEmpty ? rawTitle.trim() : defaultTitle;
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

  String _formatShortTimestamp(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) {
      return DateFormat.jm().format(dt);
    }
    if (diff == 1) {
      return 'Yesterday';
    }
    if (diff < 7) {
      return DateFormat('EEEE').format(dt);
    }
    return DateFormat('MMM d').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final chatsAsync = ref.watch(chatListProvider);
    final isDark = AppColors.isDark(context);
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      body: SafeArea(
        bottom: false,
        child: ResponsiveContainer(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Action Bar (Edit + Compose)
              Padding(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 12,
                  top: 8,
                  bottom: 2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () =>
                          setState(() => _isEditingList = !_isEditingList),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          _isEditingList ? 'Done' : 'Edit',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: _isCreating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator.adaptive(
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(
                              isApple
                                  ? CupertinoIcons.square_pencil
                                  : Icons.edit_square,
                              color: AppColors.primary,
                              size: 22,
                            ),
                      tooltip: 'New Consultation',
                      onPressed: _isCreating ? null : _handleCreateNewChat,
                    ),
                  ],
                ),
              ),

              // Apple Large Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Consultations',
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.7,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Search Bar (40px min height, 12px radius, scales cleanly with text size)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.borderOf(context),
                      width: 0.5,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        isApple ? CupertinoIcons.search : Icons.search,
                        size: 17,
                        color: AppColors.textMutedOf(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          onChanged: (val) =>
                              setState(() => _searchQuery = val),
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 15,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search consultations...',
                            hintStyle: TextStyle(
                              color: AppColors.textMutedOf(context),
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Content Area
              Expanded(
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
                          padding: const EdgeInsets.only(
                            left: 32,
                            right: 32,
                            bottom: 80,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isApple
                                    ? CupertinoIcons.book
                                    : Icons.auto_stories_outlined,
                                color: AppColors.textMutedOf(context),
                                size: 46,
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'Private Islamic Consultation',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textPrimaryOf(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 20,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Offline theological consultation grounded in the Holy Quran, Sahih Hadith, and classical jurisprudence.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textMutedOf(context),
                                  fontSize: 14,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: isDark
                                      ? Colors.white
                                      : const Color(0xFF1C1C1E),
                                  foregroundColor:
                                      isDark ? Colors.black : Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                ),
                                onPressed:
                                    _isCreating ? null : _handleCreateNewChat,
                                child: const Text(
                                  'New Inquiry',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (filteredChats.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 80),
                          child: Text(
                            'No matching consultations found.',
                            style: TextStyle(
                              color: AppColors.textMutedOf(context),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        top: 2,
                        bottom: 92 + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(context),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.borderOf(context),
                            width: 0.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: isDark ? 0.35 : 0.04),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (int i = 0; i < filteredChats.length; i++) ...[
                              if (i > 0)
                                Divider(
                                  height: 0.5,
                                  thickness: 0.5,
                                  color: AppColors.borderOf(context),
                                ),
                              _buildConsultationRow(
                                context,
                                filteredChats[i],
                                isDark,
                                isApple,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator.adaptive()),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConsultationRow(
    BuildContext context,
    ChatSession chat,
    bool isDark,
    bool isApple,
  ) {
    final shortTime = _formatShortTimestamp(chat.updatedAt);
    final detailedTime = DateFormat('MMM d, h:mm a').format(chat.updatedAt);

    return InkWell(
      onTap: () {
        if (_isEditingList) {
          _showChatActionsSheet(context, ref, chat);
        } else {
          context.push('/chats/${chat.id}');
        }
      },
      onLongPress: () => _showChatActionsSheet(context, ref, chat),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.title,
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(context),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Consultation for ${chat.userName} · Canonical offline grounding',
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'AIDeen · $detailedTime',
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFF636366)
                          : const Color(0xFFAEAEB2),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (_isEditingList)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      isApple ? CupertinoIcons.pencil : Icons.edit_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    onPressed: () => _handleRenameChat(context, ref, chat),
                  ),
                  IconButton(
                    icon: Icon(
                      isApple ? CupertinoIcons.trash : Icons.delete_outline,
                      size: 18,
                      color: AppColors.error,
                    ),
                    onPressed: () => _handleDeleteChat(context, ref, chat),
                  ),
                ],
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      shortTime,
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      CupertinoIcons.chevron_right,
                      size: 14,
                      color: AppColors.textMutedOf(context),
                    ),
                  ],
                ),
              ),
          ],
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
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
                  leading:
                      const Icon(Icons.edit_outlined, color: AppColors.primary),
                  title: Text(
                    'Rename',
                    style: TextStyle(color: AppColors.textPrimaryOf(context)),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _handleRenameChat(context, ref, chat);
                  },
                ),
                ListTile(
                  leading:
                      const Icon(Icons.delete_outline, color: AppColors.error),
                  title: const Text(
                    'Delete',
                    style: TextStyle(color: AppColors.error),
                  ),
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
              final isDark = AppColors.isDark(context);
              return CupertinoAlertDialog(
                title: const Text('Rename Consultation'),
                content: Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: CupertinoTextField(
                    controller: controller,
                    placeholder: 'Consultation Title',
                    autofocus: true,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceLight
                          : const Color(0xFFE9E9EB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                title: Text(
                  'Rename Consultation',
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                content: TextField(
                  controller: controller,
                  autofocus: true,
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Consultation Title',
                    filled: true,
                    fillColor: AppColors.surfaceInsetOf(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.borderOf(context),
                        width: 0.5,
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: AppColors.textMutedOf(context)),
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(
                'Delete Consultation',
                style: TextStyle(color: AppColors.textPrimaryOf(context)),
              ),
              content: Text(
                'Are you sure you want to delete this consultation? This will remove all messages permanently.',
                style: TextStyle(
                  color: AppColors.textSecondaryOf(context),
                  fontSize: 14,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.textMutedOf(context)),
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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
