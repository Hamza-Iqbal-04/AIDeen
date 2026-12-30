import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../chat/presentation/widgets/message_bubble.dart';
import '../../../model_backend/domain/repositories/model_repository.dart';
import '../../../model_backend/presentation/providers/model_providers.dart';
import '../../../settings/presentation/providers/chat_defaults_provider.dart';
import '../providers/scripture_providers.dart';

class AyahExegesisSheet extends ConsumerStatefulWidget {
  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String arabicText;
  final String translationText;

  const AyahExegesisSheet({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.arabicText,
    required this.translationText,
  });

  static void show(
    BuildContext context, {
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required String arabicText,
    required String translationText,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AyahExegesisSheet(
        surahNumber: surahNumber,
        surahName: surahName,
        ayahNumber: ayahNumber,
        arabicText: arabicText,
        translationText: translationText,
      ),
    );
  }

  @override
  ConsumerState<AyahExegesisSheet> createState() => _AyahExegesisSheetState();
}

class _AyahExegesisSheetState extends ConsumerState<AyahExegesisSheet> {
  StreamSubscription<String>? _sub;
  String _localNote = '';
  bool _isGeneratingNote = false;
  bool _isLaunchingChat = false;
  String? _noteError;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _generateLocalStudyNote() async {
    final loaded = ref.read(loadedModelProvider);
    if (!loaded.isLoaded || _isGeneratingNote) return;

    await _sub?.cancel();
    setState(() {
      _localNote = '';
      _noteError = null;
      _isGeneratingNote = true;
    });

    try {
      final repo = ref.read(modelRepositoryProvider);
      final sampling = ref.read(samplingParamsProvider);
      final prompt =
          'Provide a concise, respectful Islamic study note on Quran ${widget.surahNumber}:${widget.ayahNumber} '
          '(Surah ${widget.surahName}). Focus only on what is clearly in the verse text below, avoid fabricating narrations, '
          'and mention scholarly verification where relevant.\n\n'
          'Arabic: ${widget.arabicText}\n'
          'Translation: "${widget.translationText}"\n\n'
          'Study Note:';

      _sub = repo
          .generate(
            prompt,
            sampling,
            owner: GenerationOwner.assistant,
          )
          .listen(
            (chunk) {
              if (!mounted) return;
              setState(() => _localNote += chunk);
            },
            onError: (Object err) {
              if (!mounted) return;
              setState(() {
                _noteError = err.toString();
                _isGeneratingNote = false;
              });
            },
            onDone: () {
              if (!mounted) return;
              setState(() => _isGeneratingNote = false);
            },
          );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _noteError = e.toString();
        _isGeneratingNote = false;
      });
    }
  }

  Future<void> _askAideenInConsultation() async {
    if (_isLaunchingChat) return;
    setState(() => _isLaunchingChat = true);

    final prompt =
        'Please explain Quran ${widget.surahNumber}:${widget.ayahNumber} (Surah ${widget.surahName}), '
        'its context, and scholarly tafsir/fiqh perspectives:\n\n'
        '${widget.arabicText}\n'
        '"${widget.translationText}"';

    try {
      await _sub?.cancel();
      if (!mounted) return;
      Navigator.pop(context);
      await launchScriptureConsultation(
        context,
        ref,
        title: 'Quran ${widget.surahNumber}:${widget.ayahNumber} · ${widget.surahName}',
        initialPrompt: prompt,
      );
    } catch (_) {
      if (mounted) {
        setState(() => _isLaunchingChat = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final bookmarks = ref.watch(scriptureBookmarksProvider);
    final isBookmarked = bookmarks.any(
      (b) => b.surahId == widget.surahNumber && b.ayahNumber == widget.ayahNumber,
    );
    final loadedModel = ref.watch(loadedModelProvider);
    final selectedVoiceId = ref.watch(chatDefaultsProvider).selectedVoiceId;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: AppColors.borderOf(context), width: 0.5),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderOf(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Header Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Surah ${widget.surahName}',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Quran ${widget.surahNumber}:${widget.ayahNumber}',
                        style: TextStyle(
                          color: AppColors.textMutedOf(context),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: isBookmarked ? 'Remove Bookmark' : 'Bookmark Verse',
                  icon: Icon(
                    isBookmarked
                        ? CupertinoIcons.bookmark_fill
                        : CupertinoIcons.bookmark,
                    color: isBookmarked
                        ? AppColors.emerald
                        : AppColors.textMutedOf(context),
                    size: 20,
                  ),
                  onPressed: () {
                    ref.read(scriptureBookmarksProvider.notifier).toggleBookmark(
                          surahId: widget.surahNumber,
                          surahName: widget.surahName,
                          ayahNumber: widget.ayahNumber,
                          arabicText: widget.arabicText,
                          englishText: widget.translationText,
                        );
                  },
                ),
                IconButton(
                  icon: Icon(
                    CupertinoIcons.xmark_circle_fill,
                    size: 22,
                    color: AppColors.textMutedOf(context),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  // Verified Scripture Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceInsetOf(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.borderOf(context),
                        width: 0.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.arabicText,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.amiri(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 22,
                            height: 2.0,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Divider(
                          height: 0.5,
                          thickness: 0.5,
                          color: AppColors.borderOf(context),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.translationText,
                          style: TextStyle(
                            color: AppColors.textSecondaryOf(context),
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Quick Verse Tools Row (Recite via PocketTTS + Copy + Bookmark)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      VoiceControlsWidget(
                        messageId:
                            'scripture_${widget.surahNumber}_${widget.ayahNumber}',
                        content: widget.translationText,
                        voiceId: selectedVoiceId,
                      ),
                      _buildActionPill(
                        context: context,
                        icon: CupertinoIcons.doc_on_doc,
                        label: 'Copy Verse',
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(
                              text:
                                  'Quran ${widget.surahNumber}:${widget.ayahNumber} (${widget.surahName})\n'
                                  '${widget.arabicText}\n'
                                  '"${widget.translationText}"',
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Verse copied to clipboard'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                      _buildActionPill(
                        context: context,
                        icon: isBookmarked
                            ? CupertinoIcons.bookmark_fill
                            : CupertinoIcons.bookmark,
                        label: isBookmarked ? 'Bookmarked' : 'Bookmark',
                        accent: isBookmarked,
                        onTap: () {
                          ref
                              .read(scriptureBookmarksProvider.notifier)
                              .toggleBookmark(
                                surahId: widget.surahNumber,
                                surahName: widget.surahName,
                                ayahNumber: widget.ayahNumber,
                                arabicText: widget.arabicText,
                                englishText: widget.translationText,
                              );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // On-demand Local Model Study Note (honest status when unloaded)
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceInsetOf(context),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.borderOf(context),
                        width: 0.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'ON-DEVICE STUDY NOTE',
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                            if (_localNote.isNotEmpty)
                              Text(
                                'Model-Generated · Verify Sources',
                                style: TextStyle(
                                  color: AppColors.emerald,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (!loadedModel.isLoaded)
                          Text(
                            'No local GGUF model is loaded right now. Load a model in Settings for quick inline notes, or open a full grounded Consultation below.',
                            style: TextStyle(
                              color: AppColors.textMutedOf(context),
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          )
                        else ...[
                          if (_localNote.isNotEmpty)
                            Text(
                              _localNote,
                              style: TextStyle(
                                color: AppColors.textPrimaryOf(context),
                                fontSize: 13.5,
                                height: 1.5,
                              ),
                            ),
                          if (_noteError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                _noteError!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          if (_localNote.isEmpty && !_isGeneratingNote)
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.emerald,
                                side: BorderSide(
                                  color: AppColors.emerald.withValues(alpha: 0.4),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: _generateLocalStudyNote,
                              icon: const Icon(CupertinoIcons.text_quote, size: 15),
                              label: Text(
                                'Generate Brief Note (${loadedModel.activeModel?.name ?? 'Local Model'})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          if (_isGeneratingNote)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator.adaptive(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Generating inline note...',
                                    style: TextStyle(
                                      color: AppColors.textMutedOf(context),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isDark ? Colors.white : const Color(0xFF1C1C1E),
                      foregroundColor: isDark ? Colors.black : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(CupertinoIcons.chat_bubble_2_fill, size: 16),
                    label: Text(
                      _isLaunchingChat
                          ? 'Opening...'
                          : 'Ask AIDeen about ${widget.surahNumber}:${widget.ayahNumber}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    onPressed: _isLaunchingChat ? null : _askAideenInConsultation,
                  ),
                ),
                const SizedBox(width: 10),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.surfaceInsetOf(context),
                    foregroundColor: AppColors.textPrimaryOf(context),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionPill({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool accent = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: accent
              ? AppColors.emerald.withValues(alpha: 0.14)
              : AppColors.surfaceInsetOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accent
                ? AppColors.emerald.withValues(alpha: 0.4)
                : AppColors.borderOf(context),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: accent
                  ? AppColors.emerald
                  : AppColors.textPrimaryOf(context),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: accent
                    ? AppColors.emerald
                    : AppColors.textPrimaryOf(context),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
