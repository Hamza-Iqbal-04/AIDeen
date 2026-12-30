import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../qdi/data/datasources/canonical_quran_pack.dart';
import '../../domain/services/quran_text_service.dart';
import '../providers/scripture_providers.dart';
import '../widgets/ayah_exegesis_sheet.dart';

enum ScriptureDisplayMode { both, arabicOnly, englishOnly }

class SurahReaderScreen extends ConsumerStatefulWidget {
  final SurahSeedData surah;
  final int? initialAyahNumber;

  const SurahReaderScreen({
    super.key,
    required this.surah,
    this.initialAyahNumber,
  });

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  ScriptureDisplayMode _mode = ScriptureDisplayMode.both;
  List<QuranVerse>? _verses;
  bool _loading = true;
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _verseKeys = {};

  @override
  void initState() {
    super.initState();
    _loadVerses();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadVerses() async {
    final verses = await QuranTextService.getVersesForSurah(
      widget.surah.id,
      widget.surah.versesCount,
    );
    if (!mounted) return;

    setState(() {
      _verses = verses;
      _loading = false;
    });

    final startAyah = widget.initialAyahNumber ?? 1;
    await ref.read(lastReadPositionProvider.notifier).updatePosition(
          surahId: widget.surah.id,
          surahName: widget.surah.nameEnglish,
          ayahNumber: startAyah,
        );

    if (widget.initialAyahNumber != null && widget.initialAyahNumber! > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToAyah(widget.initialAyahNumber!));
    }
  }

  Future<void> _scrollToAyah(int ayahNumber) async {
    final targetIndex = (_verses ?? const []).indexWhere((v) => v.ayahNumber == ayahNumber);
    if (targetIndex < 0) return;

    if (_scrollController.hasClients) {
      // Approximate jump so off-screen ListView items get built before ensureVisible.
      final estimatedOffset = (targetIndex * 185.0)
          .clamp(0.0, _scrollController.position.maxScrollExtent);
      _scrollController.jumpTo(estimatedOffset);
    }

    await Future<void>.delayed(const Duration(milliseconds: 50));
    final key = _verseKeys[ayahNumber];
    final targetContext = key?.currentContext;
    if (targetContext != null && targetContext.mounted) {
      await Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        alignment: 0.12,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;
    final bookmarks = ref.watch(scriptureBookmarksProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundOf(context),
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(
          bottom: BorderSide(color: AppColors.borderOf(context), width: 0.5),
        ),
        leading: IconButton(
          icon: Icon(
            isApple ? CupertinoIcons.chevron_back : Icons.arrow_back,
            color: AppColors.primary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              'Surah ${widget.surah.nameEnglish}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimaryOf(context),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${widget.surah.versesCount} Verses · ${widget.surah.revelationPlace.toUpperCase()}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textMutedOf(context),
                fontSize: 11,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PopupMenuButton<ScriptureDisplayMode>(
              icon: Icon(
                CupertinoIcons.textformat,
                color: AppColors.textPrimaryOf(context),
                size: 20,
              ),
              color: AppColors.surfaceOf(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              onSelected: (m) => setState(() => _mode = m),
              itemBuilder: (ctx) => [
                CheckedPopupMenuItem(
                  value: ScriptureDisplayMode.both,
                  checked: _mode == ScriptureDisplayMode.both,
                  child: Text(
                    'Arabic & English',
                    style: TextStyle(color: AppColors.textPrimaryOf(context)),
                  ),
                ),
                CheckedPopupMenuItem(
                  value: ScriptureDisplayMode.arabicOnly,
                  checked: _mode == ScriptureDisplayMode.arabicOnly,
                  child: Text(
                    'Arabic Only',
                    style: TextStyle(color: AppColors.textPrimaryOf(context)),
                  ),
                ),
                CheckedPopupMenuItem(
                  value: ScriptureDisplayMode.englishOnly,
                  checked: _mode == ScriptureDisplayMode.englishOnly,
                  child: Text(
                    'English Only',
                    style: TextStyle(color: AppColors.textPrimaryOf(context)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator.adaptive(),
            )
          : ResponsiveContainer(
              maxWidth: 700,
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 12,
                  bottom: 24 + MediaQuery.paddingOf(context).bottom,
                ),
                itemCount: (_verses?.length ?? 0) + 1,
                itemBuilder: (context, idx) {
                  if (idx == 0) {
                    if (widget.surah.id == 9) return const SizedBox.shrink();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 18, top: 4),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.borderOf(context),
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: Text(
                        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 26,
                        ),
                      ),
                    );
                  }

                  final verse = _verses![idx - 1];
                  final verseKey = _verseKeys.putIfAbsent(
                    verse.ayahNumber,
                    () => GlobalKey(),
                  );
                  final isBookmarked = bookmarks.any(
                    (b) =>
                        b.surahId == widget.surah.id &&
                        b.ayahNumber == verse.ayahNumber,
                  );
                  final isHighlighted =
                      widget.initialAyahNumber == verse.ayahNumber;

                  return _buildVerseCard(
                    context,
                    verse,
                    verseKey: verseKey,
                    isBookmarked: isBookmarked,
                    isHighlighted: isHighlighted,
                    isDark: isDark,
                  );
                },
              ),
            ),
    );
  }

  Widget _buildVerseCard(
    BuildContext context,
    QuranVerse verse, {
    required GlobalKey verseKey,
    required bool isBookmarked,
    required bool isHighlighted,
    required bool isDark,
  }) {
    return Container(
      key: verseKey,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isHighlighted
              ? AppColors.emerald.withValues(alpha: 0.6)
              : AppColors.borderOf(context),
          width: isHighlighted ? 1.2 : 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            ref.read(lastReadPositionProvider.notifier).updatePosition(
                  surahId: widget.surah.id,
                  surahName: widget.surah.nameEnglish,
                  ayahNumber: verse.ayahNumber,
                );
            AyahExegesisSheet.show(
              context,
              surahNumber: widget.surah.id,
              surahName: widget.surah.nameEnglish,
              ayahNumber: verse.ayahNumber,
              arabicText: verse.arabic,
              translationText: verse.english,
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceInsetOf(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.borderOf(context),
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        '${verse.surahNumber}:${verse.ayahNumber}',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        ref
                            .read(scriptureBookmarksProvider.notifier)
                            .toggleBookmark(
                              surahId: widget.surah.id,
                              surahName: widget.surah.nameEnglish,
                              ayahNumber: verse.ayahNumber,
                              arabicText: verse.arabic,
                              englishText: verse.english,
                            );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Icon(
                          isBookmarked
                              ? CupertinoIcons.bookmark_fill
                              : CupertinoIcons.bookmark,
                          size: 16,
                          color: isBookmarked
                              ? AppColors.emerald
                              : AppColors.textMutedOf(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isBookmarked) ...[
                          const Text(
                            'Bookmarked',
                            style: TextStyle(
                              color: AppColors.emerald,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        const Text(
                          'Study',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          CupertinoIcons.chevron_right,
                          size: 12,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_mode == ScriptureDisplayMode.both ||
                    _mode == ScriptureDisplayMode.arabicOnly)
                  Text(
                    verse.arabic,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.amiri(
                      color: AppColors.textPrimaryOf(context),
                      fontSize: 23,
                      height: 2.0,
                    ),
                  ),
                if (_mode == ScriptureDisplayMode.both ||
                    _mode == ScriptureDisplayMode.englishOnly) ...[
                  if (_mode == ScriptureDisplayMode.both) ...[
                    const SizedBox(height: 10),
                    Divider(
                      color: AppColors.borderOf(context),
                      height: 0.5,
                      thickness: 0.5,
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    verse.english,
                    style: TextStyle(
                      color: AppColors.textSecondaryOf(context),
                      fontSize: 14.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
