import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/chat_message.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/content_segment_renderer.dart';
import '../../../voice/presentation/providers/voice_providers.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../voice/presentation/widgets/voice_model_download_sheet.dart';
import '../../../voice/presentation/providers/voice_model_download_provider.dart';
import '../../../voice/domain/exceptions/model_not_downloaded_exception.dart';
import '../../../prompt_engine/presentation/providers/prompt_engine_providers.dart';
import '../../../prompt_engine/domain/models/citation_record.dart';
import '../../../prompt_engine/domain/services/citation_verifier.dart';
import '../../../settings/presentation/providers/chat_defaults_provider.dart';
import '../providers/chat_providers.dart';
import 'citation_chips_widget.dart';
class MessageBubble extends ConsumerWidget {
  final ChatMessage message;
  final String characterName;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onRegenerate;

  final int? greetingIndex;
  final int? totalGreetings;
  final VoidCallback? onPreviousGreeting;
  final VoidCallback? onNextGreeting;
  final bool enableOnlineImages;
  final String universe;
  final String? mediaType;
  final String? fandomWiki;
  final String? chatTitle;
  final String? characterId;
  final String? voiceId;

  const MessageBubble({
    super.key,
    required this.message,
    required this.characterName,
    this.onEdit,
    this.onDelete,
    this.onRegenerate,
    this.greetingIndex,
    this.totalGreetings,
    this.onPreviousGreeting,
    this.onNextGreeting,
    this.enableOnlineImages = false,
    this.universe = '',
    this.mediaType,
    this.fandomWiki,
    this.chatTitle,
    this.characterId,
    this.voiceId,
  });

  void _showMessageActionSheet(BuildContext context) {
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    if (isApple) {
      showCupertinoModalPopup(
        context: context,
        builder: (ctx) => CupertinoActionSheet(
          title: const Text('Message Actions'),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(ctx);
                Clipboard.setData(ClipboardData(text: message.content));
              },
              child: const Text('Copy Text'),
            ),
            if (onEdit != null)
              CupertinoActionSheetAction(
                onPressed: () {
                  Navigator.pop(ctx);
                  onEdit!();
                },
                child: const Text('Edit Message'),
              ),
            if (onRegenerate != null && message.role == 'assistant')
              CupertinoActionSheetAction(
                onPressed: () {
                  Navigator.pop(ctx);
                  onRegenerate!();
                },
                child: const Text('Regenerate Message'),
              ),
            if (onDelete != null)
              CupertinoActionSheetAction(
                isDestructiveAction: true,
                onPressed: () {
                  Navigator.pop(ctx);
                  onDelete!();
                },
                child: const Text('Delete Message'),
              ),
          ],
          cancelButton: CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (ctx) => Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(ctx),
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
                      color: AppColors.borderOf(ctx),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Message Actions',
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(ctx),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ListTile(
                  leading: const Icon(Icons.copy_rounded, color: AppColors.primary),
                  title: Text('Copy Text', style: TextStyle(color: AppColors.textPrimaryOf(ctx))),
                  onTap: () {
                    Navigator.pop(ctx);
                    Clipboard.setData(ClipboardData(text: message.content));
                  },
                ),
                if (onEdit != null)
                  ListTile(
                    leading: const Icon(Icons.edit_outlined, color: AppColors.primary),
                    title: Text('Edit Message', style: TextStyle(color: AppColors.textPrimaryOf(ctx))),
                    onTap: () {
                      Navigator.pop(ctx);
                      onEdit!();
                    },
                  ),
                if (onRegenerate != null && message.role == 'assistant')
                  ListTile(
                    leading: const Icon(Icons.refresh_rounded, color: AppColors.primary),
                    title: Text('Regenerate Message', style: TextStyle(color: AppColors.textPrimaryOf(ctx))),
                    onTap: () {
                      Navigator.pop(ctx);
                      onRegenerate!();
                    },
                  ),
                if (onDelete != null)
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                    title: const Text('Delete Message', style: TextStyle(color: AppColors.error)),
                    onTap: () {
                      Navigator.pop(ctx);
                      onDelete!();
                    },
                  ),
              ],
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUser = message.role == 'user';
    final isSystem = message.role == 'system';

    if (isSystem) {
      return _buildSystemMessage(context);
    }

    final bool isTyping = !isUser && message.content.isEmpty;
    final allCitations = !isUser ? ref.watch(chatCitationsProvider(message.chatId)) : const <CitationRecord>[];
    List<CitationRecord> messageCitations = allCitations.where((c) => c.messageId == message.id).toList();

    // Fallback: When re-entering a chat from history, recover verified citations dynamically from content
    if (!isUser && messageCitations.isEmpty && message.content.isNotEmpty) {
      final dynamicResult = CitationVerifier.verify(
        generatedText: message.content,
        sourceMap: const {},
        chatId: message.chatId,
        messageId: message.id,
      );
      messageCitations = dynamicResult.records;
      if (messageCitations.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final repo = ref.read(chatRepositoryProvider);
          repo.saveCitations(dynamicResult.records);
          final current = ref.read(chatCitationsProvider(message.chatId));
          if (!current.any((c) => c.messageId == message.id)) {
            ref.read(chatCitationsProvider(message.chatId).notifier).state = [
              ...current,
              ...dynamicResult.records,
            ];
          }
        });
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bubbleWidget = isTyping
        ? const CupertinoTypingIndicator()
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isUser
                  ? (isDark ? const Color(0xFF2C2C2E) : const Color(0xFF1C1C1E))
                  : (isDark ? const Color(0xFF1C1C1E) : Colors.white),
              border: isUser
                  ? null
                  : Border.all(
                      color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                      width: 0.5,
                    ),
              borderRadius: isUser
                  ? const BorderRadius.only(
                      topLeft: Radius.circular(22),
                      topRight: Radius.circular(22),
                      bottomLeft: Radius.circular(22),
                      bottomRight: Radius.circular(6),
                    )
                  : const BorderRadius.only(
                      topLeft: Radius.circular(22),
                      topRight: Radius.circular(22),
                      bottomLeft: Radius.circular(6),
                      bottomRight: Radius.circular(22),
                    ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ContentSegmentRenderer(
                  text: message.content,
                  baseStyle: TextStyle(
                    color: isUser
                        ? Colors.white
                        : (isDark ? Colors.white : const Color(0xFF1C1C1E)),
                    fontSize: 15.5,
                    height: 1.45,
                  ),
                ),
                if (!isUser && messageCitations.isNotEmpty)
                  CitationChipsWidget(citations: messageCitations),
              ],
            ),
          );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // The actual message bubble with long-press action sheet trigger
            GestureDetector(
              onLongPress: isTyping ? null : () => _showMessageActionSheet(context),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (MediaQuery.of(context).size.width * 0.75).clamp(0.0, 650.0),
                ),
                child: bubbleWidget,
              ),
            ),
            if (!isUser && totalGreetings != null && totalGreetings! > 1) ...[
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (MediaQuery.of(context).size.width * 0.85).clamp(0.0, 650.0),
                ),
                child: Material(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: AppColors.border, width: 1),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: onPreviousGreeting,
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(CupertinoIcons.chevron_left, size: 16, color: AppColors.primary),
                                  SizedBox(width: 4),
                                  Text(
                                    'Prev',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              'Greeting ${(greetingIndex ?? 0) + 1} of $totalGreetings',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: onNextGreeting,
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text(
                                    'Next',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(CupertinoIcons.chevron_right, size: 16, color: AppColors.primary),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
            
            // Subtle iMessage footer under the bubble
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Row(
                mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('jm').format(message.createdAt),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                  ),
                  const SizedBox(width: 6),
                  if (!isUser && message.content.isNotEmpty)
                    VoiceControlsWidget(
                      messageId: message.id,
                      content: message.content,
                      voiceId: voiceId ?? ref.watch(chatDefaultsProvider).selectedVoiceId,
                      characterId: characterId,
                    ),
                  if (message.tokenCount > 0) ...[
                    GestureDetector(
                      onTap: () => _showTokenDetails(context),
                      child: Text(
                        '${message.tokenCount}t',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5, fontFamily: 'monospace'),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Apple Action Buttons (from ios27_aideen_chat.html)
            if (!isUser && message.content.isNotEmpty) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 2.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildPillAction(
                      context: context,
                      label: 'Copy',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: message.content));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Copied to clipboard'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),
                    _buildPillAction(
                      context: context,
                      label: 'Share',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: message.content));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Copied for sharing'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),
                    _buildPillAction(
                      context: context,
                      label: 'Tafsir Context',
                      onTap: () {
                        context.go('/quran');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSystemMessage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 32.0),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceLightOf(context).withAlpha(128),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderOf(context), width: 0.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.info, size: 12, color: AppColors.textMutedOf(context)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'System instructions pre-loaded (${message.content.length} chars)',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context), fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPillAction({
    required BuildContext context,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderOf(context), width: 0.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.03),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: AppColors.textPrimaryOf(context),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showTokenDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.analytics_outlined, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Token Details'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Token count: ${message.tokenCount} tokens', style: AppTypography.bodyMedium),
            const SizedBox(height: 8),
            Text('Character count: ${message.content.length} characters', style: AppTypography.bodyMedium),
            const SizedBox(height: 12),
            Text(
              'This value represents the exact token weight calculated by the loaded model backend vocabulary FFI parser.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class CupertinoTypingIndicator extends StatefulWidget {
  const CupertinoTypingIndicator({super.key});

  @override
  State<CupertinoTypingIndicator> createState() => _CupertinoTypingIndicatorState();
}

class _CupertinoTypingIndicatorState extends State<CupertinoTypingIndicator> with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (index) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
      );
    });

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0.0, end: -6.0).animate(
        CurvedAnimation(
          parent: controller,
          curve: Curves.easeInOut,
        ),
      );
    }).toList();

    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 150), () {
        if (mounted) {
          _controllers[i].repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF262629),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          return AnimatedBuilder(
            animation: _animations[index],
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _animations[index].value),
                child: Container(
                  width: 7.5,
                  height: 7.5,
                  margin: const EdgeInsets.symmetric(horizontal: 2.5),
                  decoration: const BoxDecoration(
                    color: Color(0xFF8E8E93),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

class VoiceControlsWidget extends ConsumerStatefulWidget {
  final String messageId;
  final String content;
  final String voiceId;
  final String? characterId;

  const VoiceControlsWidget({
    super.key,
    required this.messageId,
    required this.content,
    required this.voiceId,
    this.characterId,
  });

  @override
  ConsumerState<VoiceControlsWidget> createState() => _VoiceControlsWidgetState();
}

class _VoiceControlsWidgetState extends ConsumerState<VoiceControlsWidget> {
  bool _isSynthesizing = false;

  void _handlePlay() async {
    setState(() => _isSynthesizing = true);
    
    try {
      if (mounted) {
        await ref.read(chatVoiceServiceProvider).playProgressive(
          text: widget.content,
          voiceId: widget.voiceId,
          characterId: widget.characterId,
        );
      }
    } on ModelNotDownloadedException catch (e) {
      if (mounted) {
        final models = await ref.read(voiceModelRepositoryProvider).getAllModels();
        final modelInfo = models.firstWhere((m) => m.modelId == e.modelId);
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (context) => VoiceModelDownloadSheet(
            modelInfo: modelInfo,
            onDownloadRequested: () {
              ref.read(voiceModelDownloadProvider.notifier).startDownload(modelInfo.modelId);
            },
            onCancelRequested: () {
              ref.read(voiceModelDownloadProvider.notifier).cancelDownload(modelInfo.modelId);
              Navigator.of(context).pop();
            },
          ),
        );
      }
    } catch (e) {
      if (mounted && e.toString() != 'Exception: Cancelled') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('TTS Failed: $e', style: const TextStyle(fontSize: 12))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSynthesizing = false);
      }
    }
  }

  void _handleStop() {
    ref.read(chatVoiceServiceProvider).cancelSynthesis();
    ref.read(audioPlaybackServiceProvider).stop();
    setState(() => _isSynthesizing = false);
  }

  @override
  Widget build(BuildContext context) {
    final audioPlayer = ref.watch(audioPlaybackServiceProvider);
    
    return StreamBuilder<PlayerState>(
      stream: audioPlayer.onPlayerStateChanged,
      builder: (context, snapshot) {
        final state = snapshot.data ?? PlayerState.stopped;
        final isPlaying = state == PlayerState.playing;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isSynthesizing)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              )
            else if (!isPlaying)
              GestureDetector(
                onTap: _handlePlay,
                child: const Icon(CupertinoIcons.play_circle, color: AppColors.primary, size: 16),
              )
            else
              GestureDetector(
                onTap: _handleStop,
                child: const Icon(CupertinoIcons.stop_circle, color: AppColors.error, size: 16),
              ),
            const SizedBox(width: 6),
          ],
        );
      },
    );
  }
}
