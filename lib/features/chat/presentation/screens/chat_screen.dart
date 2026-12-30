import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../providers/chat_providers.dart';
import '../providers/last_generation_timings_provider.dart';
import '../widgets/message_bubble.dart';
import '../../../characters/presentation/providers/character_providers.dart';
import '../../../characters/domain/entities/character.dart';
import '../../../assistant/data/repositories/assistant_profile_repository.dart';
import '../../../model_backend/presentation/providers/model_providers.dart';
import '../../../session_stats/presentation/widgets/session_stats_panel.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/chat_message.dart';
import '../../../voice/presentation/providers/voice_providers.dart';
import '../../../model_backend/presentation/providers/resource_monitor_providers.dart';
import '../../../model_backend/data/services/resource_monitor_service.dart';
import '../../../../core/privacy/domain/entities/privacy_settings.dart';
import '../../../../core/privacy/presentation/providers/privacy_mode_provider.dart';
import '../../../web_search/presentation/providers/web_search_providers.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final String? initialPrompt;

  const ChatScreen({
    super.key,
    required this.chatId,
    this.initialPrompt,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _resolvedCharacter = false;
  Character? _character;
  ChatSession? _chatSession;

  @override
  void initState() {
    super.initState();
    if (widget.initialPrompt != null && widget.initialPrompt!.trim().isNotEmpty) {
      _inputController.text = widget.initialPrompt!.trim();
    }
    // Resolve character once after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveCharacter());
  }

  @override
  void dispose() {
    if (_character?.voiceId != null) {
      ref.read(ttsEngineLifecycleServiceProvider).notifyChatClosed();
    }
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _resolveCharacter() async {
    if (_resolvedCharacter) return;

    try {
      final repository = ref.read(chatRepositoryProvider);
      final chat = await repository.getChatById(widget.chatId);
      if (chat != null) {
        final profile = await ref.read(assistantProfileRepositoryProvider).getProfile();
        final charRepo = ref.read(characterRepositoryProvider);
        final character = await charRepo.getCharacterById(chat.characterId);
        if (mounted) {
          setState(() {
            _chatSession = chat;
            _character = character ?? Character(
              id: profile.id,
              name: profile.displayName,
              description: 'Islamic AI Assistant',
              personality: 'Knowledgeable, humble, respectful Islamic assistant',
              scenario: 'Islamic knowledge consultation',
              greetings: const ['As-salamu alaykum. How may I assist you with Quran, Hadith, or Islamic jurisprudence today?'],
              exampleMessages: '',
              creatorNotes: '',
              systemPrompt: profile.customSystemPrompt ?? '',
              tags: const ['Islamic', 'Quran', 'Hadith', 'Fiqh'],
              createdAt: profile.createdAt,
              updatedAt: profile.updatedAt,
            );
            _resolvedCharacter = true;
          });
          
          if (_character?.voiceId != null) {
            ref.read(ttsEngineLifecycleServiceProvider).notifyChatOpened(_character!.voiceId!);
          }
        }
      }
    } catch (_) {}
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // _resolveCharacter is called once from initState, NOT here

    final messages = ref.watch(chatMessagesProvider(widget.chatId))
        .where((m) => m.id != 'debug-log-transient')
        .toList();
    final isGenerating = ref.watch(isGeneratingProvider);
    final loadedModel = ref.watch(loadedModelProvider);

    // Scroll to bottom whenever messages change (not on every build)
    final msgCount = messages.length;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (msgCount == messages.length) _scrollToBottom();
    });

    final charName = _character?.name ?? 'AIDeen';
    final chatTitle = (_chatSession?.title.trim().isNotEmpty == true)
        ? _chatSession!.title
        : charName;
    final isDark = AppColors.isDark(context);
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      body: Column(
        children: [
          // Adaptive Frosted Top Navigation Bar
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                decoration: BoxDecoration(
                  color:
                      (isDark ? const Color(0xFF000000) : const Color(0xFFF2F2F7))
                          .withValues(alpha: 0.90),
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.borderOf(context),
                      width: 0.5,
                    ),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale =
                          MediaQuery.textScalerOf(context).scale(1.0);
                      final String backLabel;
                      if (constraints.maxWidth >= 430 && textScale <= 1.1) {
                        backLabel = 'Consultations';
                      } else if (constraints.maxWidth >= 320 &&
                          textScale <= 1.35) {
                        backLabel = 'Chats';
                      } else {
                        backLabel = '';
                      }

                      final headerHeight =
                          (52.0 * textScale.clamp(1.0, 1.35)).ceilToDouble();

                      return SizedBox(
                        height: headerHeight,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: NavigationToolbar(
                            centerMiddle: true,
                            middleSpacing: 6,
                            leading: Semantics(
                              button: true,
                              label: 'Back to Consultations',
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => Navigator.pop(context),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isApple
                                            ? CupertinoIcons.chevron_back
                                            : Icons.arrow_back,
                                        size: 20,
                                        color: AppColors.primary,
                                      ),
                                      if (backLabel.isNotEmpty) ...[
                                        const SizedBox(width: 2),
                                        Text(
                                          backLabel,
                                          maxLines: 1,
                                          softWrap: false,
                                          overflow: TextOverflow.fade,
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            middle: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  chatTitle,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textPrimaryOf(context),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  isGenerating
                                      ? 'Generating...'
                                      : (loadedModel.isLoaded
                                          ? 'Model: Active · 4 Madhhabs'
                                          : 'Model: Standby'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isGenerating
                                        ? AppColors.primary
                                        : AppColors.textMutedOf(context),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isGenerating)
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(
                                      CupertinoIcons.stop_circle,
                                      color: AppColors.error,
                                    ),
                                    tooltip: 'Stop Generation',
                                    onPressed: () {
                                      ref
                                          .read(
                                            chatMessagesProvider(widget.chatId)
                                                .notifier,
                                          )
                                          .stop();
                                    },
                                  ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    isApple
                                        ? CupertinoIcons.ellipsis_circle
                                        : Icons.more_vert,
                                    color: AppColors.primary,
                                    size: isApple ? 21 : 23,
                                  ),
                                  onPressed: () => _showChatMenuSheet(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // Message Stream List
          Expanded(
            child: ResponsiveContainer(
              maxWidth: 680,
              child: messages.isEmpty
                  ? Center(
                      child: Text(
                        'Starting consultation...',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textMutedOf(context),
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      itemCount: messages.length,
                      itemBuilder: (context, idx) {
                        final msg = messages[idx];

                        final bool isGreeting =
                            _character?.greetings.isNotEmpty == true &&
                            idx ==
                                messages.indexWhere(
                                  (m) => m.role == 'assistant',
                                );

                        int? greetingIndex;
                        int? totalGreetings;
                        VoidCallback? onPrev;
                        VoidCallback? onNext;

                        if (isGreeting &&
                            _character != null &&
                            _character!.greetings.length > 1) {
                          totalGreetings = _character!.greetings.length;
                          greetingIndex = _character!.greetings.indexOf(
                            msg.content,
                          );
                          if (greetingIndex == -1) greetingIndex = 0;

                          void swap(int dir) {
                            final newIdx =
                                (greetingIndex! + dir) % totalGreetings!;
                            final newContent =
                                _character!.greetings[newIdx < 0
                                    ? newIdx + totalGreetings
                                    : newIdx];
                            ref
                                .read(
                                  chatMessagesProvider(widget.chatId).notifier,
                                )
                                .editMessage(msg.id, newContent);
                          }

                          onPrev = () => swap(-1);
                          onNext = () => swap(1);
                        }

                        return MessageBubble(
                          message: msg,
                          characterName: charName,
                          onEdit: () => _showEditMessageDialog(msg),
                          onDelete: () => _handleDeleteMessage(msg.id),
                          onRegenerate: () => _handleRegenerateMessage(msg.id),
                          greetingIndex: greetingIndex,
                          totalGreetings: totalGreetings,
                          onPreviousGreeting: onPrev,
                          onNextGreeting: onNext,
                          enableOnlineImages: _character?.enableOnlineImages ?? false,
                          universe: _character?.universe ?? '',
                          mediaType: _character?.mediaType,
                          fandomWiki: _character?.fandomWiki,
                          chatTitle: _chatSession?.title,
                          characterId: _character?.id,
                          voiceId: _character?.voiceId,
                        );
                      },
                    ),
            ),
          ),

          // Message input bar
          _buildInputBar(isGenerating, loadedModel.isLoaded),
        ],
      ),
    );
  }

  void _showChatMenuSheet(BuildContext context) {
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    if (isApple) {
      showCupertinoModalPopup(
        context: context,
        builder: (context) => CupertinoActionSheet(
          title: const Text('Consultation Options'),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                _showUserNameDialog();
              },
              child: const Text('Your Name / Addressing'),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                context.push('/chats/${widget.chatId}/inspector');
              },
              child: const Text('Prompt & Evidence Inspector'),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                _showGenerationTimingsDialog();
              },
              child: const Text('Generation Timings'),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                context.push('/chats/${widget.chatId}/context');
              },
              child: const Text('Context Manager'),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                ref
                    .read(chatMessagesProvider(widget.chatId).notifier)
                    .updateSessionStats();
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => SessionStatsPanel(chatId: widget.chatId),
                );
              },
              child: const Text('Consultation Stats'),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                _showDeveloperResourceMonitorDialog(context, ref);
              },
              child: const Text('Resource Monitor'),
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
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Consultation Options',
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ListTile(
                  leading: const Icon(Icons.person_outline, color: AppColors.primary),
                  title: Text('Your Name / Addressing', style: TextStyle(color: AppColors.textPrimaryOf(context))),
                  onTap: () {
                    Navigator.pop(context);
                    _showUserNameDialog();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.find_in_page_outlined, color: AppColors.primary),
                  title: Text('Prompt & Evidence Inspector', style: TextStyle(color: AppColors.textPrimaryOf(context))),
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/chats/${widget.chatId}/inspector');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.timer_outlined, color: AppColors.primary),
                  title: Text('Generation Timings', style: TextStyle(color: AppColors.textPrimaryOf(context))),
                  onTap: () {
                    Navigator.pop(context);
                    _showGenerationTimingsDialog();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.tune_outlined, color: AppColors.primary),
                  title: Text('Context Manager', style: TextStyle(color: AppColors.textPrimaryOf(context))),
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/chats/${widget.chatId}/context');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.bar_chart_outlined, color: AppColors.primary),
                  title: Text('Consultation Stats', style: TextStyle(color: AppColors.textPrimaryOf(context))),
                  onTap: () {
                    Navigator.pop(context);
                    ref
                        .read(chatMessagesProvider(widget.chatId).notifier)
                        .updateSessionStats();
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => SessionStatsPanel(chatId: widget.chatId),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.memory_outlined, color: AppColors.primary),
                  title: Text('Resource Monitor', style: TextStyle(color: AppColors.textPrimaryOf(context))),
                  onTap: () {
                    Navigator.pop(context);
                    _showDeveloperResourceMonitorDialog(context, ref);
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  void _showUserNameDialog() {
    if (_chatSession == null) return;

    final controller = TextEditingController(text: _chatSession!.userName);
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    if (isApple) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Your Name'),
          content: Padding(
            padding: const EdgeInsets.only(top: 12.0),
            child: CupertinoTextField(
              controller: controller,
              placeholder: 'e.g. Abdullah, Fatima',
              autofocus: true,
              style: TextStyle(color: AppColors.textPrimaryOf(context)),
              decoration: BoxDecoration(
                color: AppColors.surfaceLightOf(context),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderOf(context), width: 0.5),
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
                final newName = controller.text.trim();
                if (newName.isNotEmpty && newName != _chatSession!.userName) {
                  final repo = ref.read(chatRepositoryProvider);
                  final updatedSession = _chatSession!.copyWith(
                    userName: newName,
                  );
                  await repo.updateChat(updatedSession);

                  if (mounted) {
                    setState(() {
                      _chatSession = updatedSession;
                    });
                  }
                }
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surfaceOf(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('Your Name', style: TextStyle(color: AppColors.textPrimaryOf(context))),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 14),
            decoration: InputDecoration(
              hintText: 'e.g. Abdullah, Fatima',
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
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: AppColors.textMutedOf(context))),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final newName = controller.text.trim();
                if (newName.isNotEmpty && newName != _chatSession!.userName) {
                  final repo = ref.read(chatRepositoryProvider);
                  final updatedSession = _chatSession!.copyWith(
                    userName: newName,
                  );
                  await repo.updateChat(updatedSession);

                  if (mounted) {
                    setState(() {
                      _chatSession = updatedSession;
                    });
                  }
                }
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildInputBar(bool isGenerating, bool isModelLoaded) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalInset = screenWidth < 360 ? 12.0 : 16.0;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalInset,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: (isDark ? const Color(0xFF000000) : const Color(0xFFF2F2F7))
                .withValues(alpha: 0.94),
            border: Border(top: BorderSide(color: AppColors.borderOf(context), width: 0.5)),
          ),
          child: SafeArea(
            top: false,
            child: ResponsiveContainer(
              maxWidth: 680,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // 1. Rounded Plus Button (42x42 circle)
                  GestureDetector(
                    onTap: () => _showChatMenuSheet(context),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceOf(context),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          isApple ? CupertinoIcons.add : Icons.add,
                          size: 20,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // 2. Input Capsule (22px pill, auto-grows cleanly up to 4 lines)
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 42, maxHeight: 132),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceOf(context),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      child: TextField(
                        controller: _inputController,
                        minLines: 1,
                        maxLines: 4,
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 16,
                          height: 1.35,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Ask a question...',
                          hintStyle: TextStyle(
                            color: AppColors.textMutedOf(context),
                            fontSize: 15.5,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onSubmitted: isGenerating ? null : (val) => _handleSend(),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // 3. Solid Circular Send Button (42x42 circle)
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _inputController,
                    builder: (context, value, _) {
                      final isEmpty = value.text.trim().isEmpty;
                      final canSend = !isGenerating && !isEmpty;

                      return GestureDetector(
                        onTap: canSend ? _handleSend : null,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isGenerating || isEmpty
                                ? AppColors.surfaceLightOf(context)
                                : (isDark ? Colors.white : const Color(0xFF1C1C1E)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Center(
                            child: isGenerating
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.emerald,
                                    ),
                                  )
                                : Icon(
                                    isApple ? CupertinoIcons.arrow_up : Icons.arrow_upward,
                                    size: 18,
                                    color: isEmpty
                                        ? AppColors.textMutedOf(context)
                                        : (isDark ? Colors.black : Colors.white),
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSend() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    // Check if model is loaded before sending
    final isLoaded = ref.read(loadedModelProvider).isLoaded;
    if (!isLoaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please load a GGUF model in Settings first to start chatting.',
          ),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Check privacy settings if web permission is required for this turn
    final privacy = ref.read(privacySettingsProvider).value;
    if (privacy != null && privacy.mode == PrivacyMode.askBeforeWeb) {
      final bool? allow = await showCupertinoDialog<bool>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Allow Web Search?'),
          content: Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Text(
              'Privacy Mode is set to "Ask for Permission".\n\nAllow AIDeen to search verified Islamic web sources for evidence regarding:\n\n"$text"?',
              style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 13),
            ),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Offline Only'),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Allow Search'),
            ),
          ],
        ),
      );
      ref.read(turnWebSearchPermissionProvider.notifier).state = (allow == true);
    }

    _inputController.clear();
    FocusScope.of(context).unfocus();

    ref
        .read(chatMessagesProvider(widget.chatId).notifier)
        .sendMessage(text)
        .catchError((err) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Generation failed: $err')));
          }
        });
  }

  void _showEditMessageDialog(ChatMessage message) {
    final controller = TextEditingController(text: message.content);
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Edit Message'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: CupertinoTextField(
            controller: controller,
            maxLines: null,
            style: TextStyle(color: AppColors.textPrimaryOf(context)),
            decoration: BoxDecoration(
              color: AppColors.surfaceLightOf(context),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderOf(context), width: 0.5),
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
            onPressed: () {
              ref
                  .read(chatMessagesProvider(widget.chatId).notifier)
                  .editMessage(message.id, controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _handleDeleteMessage(String messageId) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Message'),
        content: const Text(
          'Are you sure you want to delete this message? This action cannot be undone.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              ref
                  .read(chatMessagesProvider(widget.chatId).notifier)
                  .deleteMessage(messageId);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _handleRegenerateMessage(String messageId) {
    ref
        .read(chatMessagesProvider(widget.chatId).notifier)
        .regenerateFrom(messageId)
        .catchError((err) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Regeneration failed: $err')),
            );
          }
        });
  }

  void _showGenerationTimingsDialog() {
    final timingsText = ref.read(lastGenerationTimingsProvider);

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Generation Timings'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: timingsText == null
              ? Text(
                  'No timing breakdown recorded yet.\n\nEnsure Debug Mode is enabled in Settings, then send or regenerate a message to capture timing metrics.',
                  style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 13),
                )
              : Container(
                  constraints: const BoxConstraints(maxHeight: 380),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      timingsText,
                      style: AppTypography.monoSmall.copyWith(
                        color: AppColors.primary,
                        fontSize: 11,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
        ),
        actions: [
          if (timingsText != null)
            CupertinoDialogAction(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: timingsText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Timings copied to clipboard')),
                );
              },
              child: const Text('Copy'),
            ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

void _showDeveloperResourceMonitorDialog(BuildContext context, WidgetRef ref) {
  showDialog(
    context: context,
    builder: (context) => Consumer(
      builder: (context, ref, child) {
        final statsAsync = ref.watch(developerResourceStatsProvider);
        final stats = statsAsync.valueOrNull ?? const DeveloperResourceStats();
        final history = ref.watch(benchmarkHistoryProvider);

        String formatBytes(int bytes) {
          if (bytes <= 0) return '0 MB';
          final gb = bytes / (1024 * 1024 * 1024);
          if (gb >= 0.1) return '${gb.toStringAsFixed(2)} GB';
          final mb = bytes / (1024 * 1024);
          return '${mb.toStringAsFixed(1)} MB';
        }

        String formatThermalState(int state) {
          switch (state) {
            case 0:
              return 'Nominal';
            case 1:
              return 'Fair';
            case 2:
              return 'Serious';
            case 3:
              return 'Critical';
            default:
              return 'N/A';
          }
        }

        return Dialog(
          backgroundColor: AppColors.surfaceOf(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Developer Resource Monitor',
                      style: AppTypography.titleLarge.copyWith(color: AppColors.textPrimaryOf(context)),
                    ),
                    IconButton(
                      icon: Icon(CupertinoIcons.clear_circled, color: AppColors.textMutedOf(context)),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMonitorSection(
                          context: context,
                          title: 'Model Memory',
                          items: [
                            _MonitorItem('GGUF Model Size (Weights)', formatBytes(stats.ggufModelBytes)),
                            _MonitorItem(
                              'Context State (Serialized)',
                              formatBytes(stats.kvCacheStateBytes),
                              tooltip: 'Note: Represents serialized context state buffer size from llama_state_get_size() in llamadart, not live KV allocation unless natively exposed.',
                            ),
                            _MonitorItem(
                              'Context Limit Capacity',
                              '${stats.maxContextTokens} tokens',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildMonitorSection(
                          context: context,
                          title: 'Application Memory',
                          items: [
                            _MonitorItem('Resident Memory (App RAM)', formatBytes(stats.appResidentMemoryBytes)),
                            _MonitorItem('Peak RAM Since Launch', formatBytes(stats.peakRamSinceLaunchBytes)),
                            _MonitorItem('Peak RAM During Last Gen', formatBytes(stats.peakRamDuringLastGenBytes)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildMonitorSection(
                          context: context,
                          title: 'System & Hardware Health',
                          items: [
                            _MonitorItem('Available System RAM', formatBytes(stats.availableSystemMemoryBytes)),
                            _MonitorItem('Total Physical RAM', formatBytes(stats.totalPhysicalMemoryBytes)),
                            _MonitorItem('Thermal State', formatThermalState(stats.thermalState)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildMonitorSection(
                          context: context,
                          title: 'Build & Engine Info',
                          items: [
                            _MonitorItem('App Version / Build', '${stats.appVersion}+${stats.buildNumber}'),
                            _MonitorItem('Engine Version', stats.engineVersion),
                            _MonitorItem('Active Backend', stats.activeBackendName),
                            _MonitorItem('Model Name', stats.modelName),
                            _MonitorItem('Quantization', stats.quantization),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildMonitorSection(
                          context: context,
                          title: 'Real-Time Performance',
                          items: [
                            _MonitorItem('Generation Speed', '${stats.tokensPerSecond.toStringAsFixed(1)} tok/s'),
                            _MonitorItem('Time To First Token (TTFT)', '${stats.timeToFirstTokenSeconds.toStringAsFixed(2)} s'),
                            _MonitorItem('Status', stats.isGenerating ? 'Generating' : 'Idle'),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Benchmark History (Last 20 Generations)',
                          style: AppTypography.titleMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        if (history.isEmpty)
                          Text(
                            'No completed generations yet.',
                            style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: history.length,
                            separatorBuilder: (context, idx) => Divider(color: AppColors.borderOf(context), height: 12),
                            itemBuilder: (context, i) {
                              final h = history[i];
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '#${history.length - i}: ${h.tokensPerSecond.toStringAsFixed(1)} tok/s • TTFT: ${h.timeToFirstTokenSeconds.toStringAsFixed(2)}s',
                                    style: AppTypography.monoSmall.copyWith(color: AppColors.textPrimaryOf(context), fontSize: 11),
                                  ),
                                  Text(
                                    'Peak: ${formatBytes(h.peakMemoryBytes)}',
                                    style: AppTypography.monoSmall.copyWith(color: AppColors.secondary, fontSize: 11),
                                  ),
                                ],
                              );
                            },
                          ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Live Lifecycle & Polling Trace',
                              style: AppTypography.titleMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                            ),
                            if (stats.diagnosticLogs.isNotEmpty)
                              TextButton.icon(
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: stats.diagnosticLogs.join('\n')));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Resource Monitor logs copied to clipboard')),
                                  );
                                },
                                icon: const Icon(Icons.copy, size: 14),
                                label: const Text('Copy Trace'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxHeight: 180),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundOf(context),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                          ),
                          child: stats.diagnosticLogs.isEmpty
                              ? Text(
                                  'Waiting for first poll cycle...',
                                  style: AppTypography.monoSmall.copyWith(color: AppColors.textMutedOf(context), fontSize: 11),
                                )
                              : SingleChildScrollView(
                                  reverse: true,
                                  child: SelectableText(
                                    stats.diagnosticLogs.join('\n'),
                                    style: AppTypography.monoSmall.copyWith(
                                      color: AppColors.primary,
                                      fontSize: 10,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Widget _buildMonitorSection({required BuildContext context, required String title, required List<_MonitorItem> items}) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.backgroundOf(context),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderOf(context), width: 0.5),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.titleSmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...items.map((it) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    it.label,
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondaryOf(context)),
                  ),
                  if (it.tooltip != null) ...[
                    const SizedBox(width: 4),
                    Tooltip(
                      message: it.tooltip!,
                      child: Icon(CupertinoIcons.info_circle, size: 14, color: AppColors.textMutedOf(context)),
                    ),
                  ],
                ],
              ),
              Text(
                it.value,
                style: AppTypography.monoSmall.copyWith(color: AppColors.textPrimaryOf(context), fontWeight: FontWeight.w600),
              ),
            ],
          ),
        )),
      ],
    ),
  );
}

class _MonitorItem {
  final String label;
  final String value;
  final String? tooltip;

  _MonitorItem(this.label, this.value, {this.tooltip});
}
