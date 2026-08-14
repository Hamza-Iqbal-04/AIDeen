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
import '../../../model_backend/presentation/providers/model_providers.dart';
import '../../../memory/presentation/widgets/memory_editor.dart';
import '../../../session_stats/presentation/widgets/session_stats_panel.dart';
import '../../../story_knowledge/presentation/providers/story_knowledge_providers.dart';
import '../../../entity_detection/presentation/screens/detected_characters_manager_screen.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/chat_message.dart';
import '../../../voice/presentation/providers/voice_providers.dart';
import '../../../model_backend/presentation/providers/resource_monitor_providers.dart';
import '../../../model_backend/data/services/resource_monitor_service.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;

  const ChatScreen({super.key, required this.chatId});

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
        final charRepo = ref.read(characterRepositoryProvider);
        final character = await charRepo.getCharacterById(chat.characterId);
        if (mounted) {
          setState(() {
            _chatSession = chat;
            _character = character;
            _resolvedCharacter = true;
          });
          
          if (character?.voiceId != null) {
            ref.read(ttsEngineLifecycleServiceProvider).notifyChatOpened(character!.voiceId!);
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

    final charName = _character?.name ?? 'Loading...';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            _buildSmallAvatar(_character),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    charName,
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      if (isGenerating)
                        Text(
                          'Generating...',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontSize: 10,
                          ),
                        )
                      else
                        Text(
                          loadedModel.isLoaded
                              ? 'Model: Active'
                              : 'Model: Disconnected',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      const SizedBox(width: 8),
                      const _ResourceMonitorHeaderBadge(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: AppColors.background,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
        actions: [
          if (isGenerating)
            IconButton(
              icon: const Icon(
                CupertinoIcons.stop_circle,
                color: AppColors.error,
              ),
              tooltip: 'Stop Generation',
              onPressed: () {
                ref.read(chatMessagesProvider(widget.chatId).notifier).stop();
              },
            ),
          IconButton(
            icon: const Icon(
              CupertinoIcons.ellipsis_circle,
              color: AppColors.textPrimary,
            ),
            onPressed: () => _showChatMenuSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Performance Statistics bar when generating
          if (isGenerating) const _PerformanceBar(),
          
          // Background Story Knowledge activity indicator
          _StoryKnowledgeIndicator(chatId: widget.chatId),

          // Message Stream List
          Expanded(
            child: ResponsiveContainer(
              maxWidth: 900,
              child: messages.isEmpty
                  ? Center(
                      child: Text(
                        'Starting conversation...',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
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

  Widget _buildSmallAvatar(Character? character) {
    final avatar = character?.avatarBytes;
    if (avatar != null) {
      return CircleAvatar(radius: 18, backgroundImage: MemoryImage(avatar));
    }
    return CircleAvatar(
      radius: 18,
      backgroundColor: AppColors.surfaceLight,
      child: Text(
        character?.name.isNotEmpty == true
            ? character!.name[0].toUpperCase()
            : '?',
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showChatMenuSheet(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Conversation Options'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showPersonaDialog();
            },
            child: const Text('Edit User Persona'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              context.push('/chats/${widget.chatId}/inspector');
            },
            child: const Text('Prompt Debug'),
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
              context.push('/chats/${widget.chatId}/lore_inspector');
            },
            child: const Text('Lore Inspector'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              context.push('/chats/${widget.chatId}/story_knowledge');
            },
            child: const Text('Story Knowledge'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DetectedCharactersManagerScreen(
                    chatId: widget.chatId,
                    universe: _character?.universe ?? '',
                  ),
                ),
              );
            },
            child: const Text('Detected Characters'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => MemoryEditor(chatId: widget.chatId),
              );
            },
            child: const Text('Memory'),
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
            child: const Text('Session Stats'),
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

  void _showPersonaDialog() {
    if (_chatSession == null) return;

    final controller = TextEditingController(text: _chatSession!.userName);

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('User Persona'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: CupertinoTextField(
            controller: controller,
            placeholder: 'Your Persona Name',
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
  }

  Widget _buildInputBar(bool isGenerating, bool isModelLoaded) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C1E),
        border: Border(top: BorderSide(color: Color(0xFF2C2C2E), width: 0.5)),
      ),
      child: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 900,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C2C2E),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.only(
                    left: 12,
                    right: 6,
                    top: 2,
                    bottom: 2,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          minLines: 1,
                          maxLines: 5,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Send a message',
                            hintStyle: TextStyle(
                              color: Color(0x8AFFFFFF),
                              fontSize: 16,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 8,
                            ),
                            isDense: true,
                          ),
                          onSubmitted: isGenerating
                              ? null
                              : (val) => _handleSend(),
                        ),
                      ),

                      // Inside-capsule iOS Send Arrow
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _inputController,
                        builder: (context, value, _) {
                          final isEmpty = value.text.trim().isEmpty;
                          return GestureDetector(
                            onTap: (isGenerating || isEmpty)
                                ? null
                                : _handleSend,
                            child: isGenerating
                                ? const Padding(
                                    padding: EdgeInsets.only(left: 6, right: 4),
                                    child: SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF0A84FF),
                                      ),
                                    ),
                                  )
                                : Container(
                                    margin: const EdgeInsets.only(left: 6),
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isEmpty
                                          ? Colors.transparent
                                          : const Color(0xFF0A84FF),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        CupertinoIcons.arrow_up,
                                        size: 18,
                                        color: isEmpty
                                            ? const Color(0xFF48484A)
                                            : Colors.white,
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
            ],
          ),
        ),
      ),
    );
  }

  void _handleSend() {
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
              ? const Text(
                  'No timing breakdown recorded yet.\n\nEnsure Debug Mode is enabled in Settings, then send or regenerate a message to capture timing metrics.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                )
              : Container(
                  constraints: const BoxConstraints(maxHeight: 380),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border, width: 0.5),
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

class _PerformanceBar extends ConsumerWidget {
  const _PerformanceBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(inferenceStatsProvider);
    if (stats.tokensPerSecond <= 0) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color: AppColors.surfaceLight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Speed: ${stats.tokensPerSecond.toStringAsFixed(1)} tok/s',
            style: AppTypography.monoSmall.copyWith(
              color: AppColors.secondary,
              fontSize: 11,
            ),
          ),
          Text(
            'TTFT: ${stats.timeToFirstToken.toStringAsFixed(2)}s',
            style: AppTypography.monoSmall.copyWith(
              color: AppColors.secondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryKnowledgeIndicator extends ConsumerWidget {
  final String chatId;
  
  const _StoryKnowledgeIndicator({required this.chatId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(storyKnowledgeStatusProvider(chatId));
    final bool isVisible = status != 'Idle';

    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: isVisible ? 1.0 : 0.0,
        child: isVisible
            ? Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                color: AppColors.background.withValues(alpha: 0.9),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (status.contains('Updating') || status.contains('finish'))
                      const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: SizedBox(
                          width: 10,
                          height: 10,
                          child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.secondary),
                        ),
                      ),
                    Text(
                      status,
                      style: AppTypography.monoSmall.copyWith(
                        color: AppColors.secondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

class _ResourceMonitorHeaderBadge extends ConsumerWidget {
  const _ResourceMonitorHeaderBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(developerResourceStatsProvider);
    final stats = statsAsync.valueOrNull ?? const DeveloperResourceStats();
    final loadedModel = ref.watch(loadedModelProvider);

    if (!loadedModel.isLoaded) return const SizedBox.shrink();

    final residentGb = stats.appResidentMemoryBytes / (1024 * 1024 * 1024);
    final totalGb = stats.totalPhysicalMemoryBytes / (1024 * 1024 * 1024);

    String ramText;
    if (totalGb > 0.1) {
      ramText = '${residentGb.toStringAsFixed(1)} / ${totalGb.toStringAsFixed(1)} GB';
    } else if (residentGb > 0.01) {
      ramText = '${residentGb.toStringAsFixed(1)} GB';
    } else {
      ramText = 'RAM Monitor';
    }

    final String statusDot = stats.isGenerating ? '🟢' : '🔵';

    return InkWell(
      onTap: () => _showDeveloperResourceMonitorDialog(context, ref),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$statusDot $ramText',
              style: AppTypography.monoSmall.copyWith(
                fontSize: 10,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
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
              return '0: Nominal (🟢)';
            case 1:
              return '1: Fair (🟡)';
            case 2:
              return '2: Serious (🟠)';
            case 3:
              return '3: Critical (🔴)';
            default:
              return 'N/A';
          }
        }

        return Dialog(
          backgroundColor: AppColors.surface,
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
                      style: AppTypography.titleLarge.copyWith(color: AppColors.textPrimary),
                    ),
                    IconButton(
                      icon: const Icon(CupertinoIcons.clear_circled, color: AppColors.textMuted),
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
                          title: 'Application Memory',
                          items: [
                            _MonitorItem('Resident Memory (App RAM)', formatBytes(stats.appResidentMemoryBytes)),
                            _MonitorItem('Peak RAM Since Launch', formatBytes(stats.peakRamSinceLaunchBytes)),
                            _MonitorItem('Peak RAM During Last Gen', formatBytes(stats.peakRamDuringLastGenBytes)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildMonitorSection(
                          title: 'System & Hardware Health',
                          items: [
                            _MonitorItem('Available System RAM', formatBytes(stats.availableSystemMemoryBytes)),
                            _MonitorItem('Total Physical RAM', formatBytes(stats.totalPhysicalMemoryBytes)),
                            _MonitorItem('Thermal State', formatThermalState(stats.thermalState)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildMonitorSection(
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
                          title: 'Real-Time Performance',
                          items: [
                            _MonitorItem('Generation Speed', '${stats.tokensPerSecond.toStringAsFixed(1)} tok/s'),
                            _MonitorItem('Time To First Token (TTFT)', '${stats.timeToFirstTokenSeconds.toStringAsFixed(2)} s'),
                            _MonitorItem('Status', stats.isGenerating ? '🟢 Generating' : '⚪ Idle'),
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
                            style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: history.length,
                            separatorBuilder: (context, idx) => const Divider(color: AppColors.border, height: 12),
                            itemBuilder: (context, i) {
                              final h = history[i];
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '#${history.length - i}: ${h.tokensPerSecond.toStringAsFixed(1)} tok/s • TTFT: ${h.timeToFirstTokenSeconds.toStringAsFixed(2)}s',
                                    style: AppTypography.monoSmall.copyWith(color: AppColors.textPrimary, fontSize: 11),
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
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border, width: 0.5),
                          ),
                          child: stats.diagnosticLogs.isEmpty
                              ? Text(
                                  'Waiting for first poll cycle...',
                                  style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted, fontSize: 11),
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

Widget _buildMonitorSection({required String title, required List<_MonitorItem> items}) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.border, width: 0.5),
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
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  if (it.tooltip != null) ...[
                    const SizedBox(width: 4),
                    Tooltip(
                      message: it.tooltip!,
                      child: const Icon(CupertinoIcons.info_circle, size: 14, color: AppColors.textMuted),
                    ),
                  ],
                ],
              ),
              Text(
                it.value,
                style: AppTypography.monoSmall.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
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
