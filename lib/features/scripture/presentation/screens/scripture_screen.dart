import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../qdi/data/datasources/canonical_hadith_pack.dart';
import '../../../qdi/data/datasources/canonical_quran_pack.dart';
import '../../domain/services/quran_text_service.dart';
import '../providers/scripture_providers.dart';
import 'surah_reader_screen.dart';

enum ScriptureSegment { quran, hadith }

class ScriptureScreen extends ConsumerStatefulWidget {
  const ScriptureScreen({super.key});

  @override
  ConsumerState<ScriptureScreen> createState() => _ScriptureScreenState();
}

class _ScriptureScreenState extends ConsumerState<ScriptureScreen> {
  ScriptureSegment _segment = ScriptureSegment.quran;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedHadithCollectionId;
  List<QuranSearchMatch> _verseMatches = const [];
  bool _isSearchingVerses = false;
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String raw) {
    final trimmed = raw.trim().toLowerCase();
    setState(() {
      _searchQuery = trimmed;
      if (trimmed.isEmpty) {
        _verseMatches = const [];
        _isSearchingVerses = false;
      }
    });

    _searchDebounce?.cancel();
    if (trimmed.length >= 2 && _segment == ScriptureSegment.quran) {
      setState(() => _isSearchingVerses = true);
      _searchDebounce = Timer(const Duration(milliseconds: 180), () async {
        final matches = await QuranTextService.searchVerses(trimmed, limit: 30);
        if (!mounted) return;
        if (_searchQuery == trimmed) {
          setState(() {
            _verseMatches = matches;
            _isSearchingVerses = false;
          });
        }
      });
    }
  }

  void _openSurah(SurahSeedData surah, {int? ayahNumber}) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(
          surah: surah,
          initialAyahNumber: ayahNumber,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final lastRead = ref.watch(lastReadPositionProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      body: SafeArea(
        bottom: false,
        child: ResponsiveContainer(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Action Bar (matches Consultations & Settings)
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (lastRead != null)
                      GestureDetector(
                        onTap: () {
                          final surah = CanonicalQuranPack.surahs.firstWhere(
                            (s) => s.id == lastRead.surahId,
                            orElse: () => CanonicalQuranPack.surahs.first,
                          );
                          _openSurah(surah, ayahNumber: lastRead.ayahNumber);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            'Resume ${lastRead.surahId}:${lastRead.ayahNumber}',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    GestureDetector(
                      onTap: () => _showTopicSearchDialog(context),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          'Ask AIDeen',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Apple Large Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Scripture',
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.7,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Apple Segmented Control
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFE5E5EA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.borderOf(context),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildSegmentButton(
                          title: 'The Noble Quran',
                          isSelected: _segment == ScriptureSegment.quran,
                          onTap: () {
                            setState(() => _segment = ScriptureSegment.quran);
                            _onSearchChanged(_searchController.text);
                          },
                        ),
                      ),
                      Expanded(
                        child: _buildSegmentButton(
                          title: 'Prophetic Hadith',
                          isSelected: _segment == ScriptureSegment.hadith,
                          onTap: () => setState(
                            () => _segment = ScriptureSegment.hadith,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Fluid Search Capsule (matches Consultations)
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
                        CupertinoIcons.search,
                        size: 16,
                        color: AppColors.textMutedOf(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 15,
                          ),
                          decoration: InputDecoration(
                            hintText: _segment == ScriptureSegment.quran
                                ? 'Search Surahs, 2:255, or verse text...'
                                : 'Search Hadith collections or text...',
                            hintStyle: TextStyle(
                              color: AppColors.textMutedOf(context),
                              fontSize: 14,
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
                      if (_searchQuery.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                          child: Icon(
                            CupertinoIcons.clear_circled_solid,
                            size: 16,
                            color: AppColors.textMutedOf(context),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: _segment == ScriptureSegment.quran
                    ? _buildQuranView(context, isDark)
                    : _buildHadithView(context, isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = AppColors.isDark(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF2C2C2E) : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected
                ? AppColors.textPrimaryOf(context)
                : AppColors.textMutedOf(context),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildQuranView(BuildContext context, bool isDark) {
    final bookmarks = ref.watch(scriptureBookmarksProvider);
    final bottomPad = 92 + MediaQuery.paddingOf(context).bottom;

    final filteredSurahs = CanonicalQuranPack.surahs.where((s) {
      if (_searchQuery.isEmpty) return true;
      return s.id.toString() == _searchQuery ||
          s.nameEnglish.toLowerCase().contains(_searchQuery) ||
          s.nameTranslated.toLowerCase().contains(_searchQuery) ||
          s.nameArabic.contains(_searchQuery);
    }).toList();

    return ListView(
      padding: EdgeInsets.only(left: 16, right: 16, top: 2, bottom: bottomPad),
      children: [
        if (_searchQuery.isEmpty && bookmarks.isNotEmpty) ...[
          _buildBookmarksStrip(bookmarks),
          const SizedBox(height: 16),
        ],

        // Full-text offline verse matches in unified 22px grouped card
        if (_searchQuery.length >= 2) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Row(
              children: [
                Text(
                  'MATCHING VERSES (${_verseMatches.length}${_verseMatches.length >= 30 ? '+' : ''})',
                  style: TextStyle(
                    color: AppColors.textMutedOf(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                  ),
                ),
                if (_isSearchingVerses) ...[
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator.adaptive(strokeWidth: 1.8),
                  ),
                ],
              ],
            ),
          ),
          if (_verseMatches.isNotEmpty) ...[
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
              child: Column(
                children: [
                  for (int i = 0; i < _verseMatches.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 0.5,
                        thickness: 0.5,
                        color: AppColors.borderOf(context),
                      ),
                    _buildVerseMatchRow(context, _verseMatches[i]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
          ] else if (!_isSearchingVerses)
            Padding(
              padding: const EdgeInsets.only(bottom: 16, left: 4),
              child: Text(
                'No matching verse text found for "$_searchQuery".',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 13,
                ),
              ),
            ),
        ],

        if (filteredSurahs.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              _searchQuery.isEmpty
                  ? 'ALL 114 SURAHS'
                  : 'SURAHS (${filteredSurahs.length})',
              style: TextStyle(
                color: AppColors.textMutedOf(context),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ),
          // ONE unified 22px squircle grouped table matching Consultations & Settings
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderOf(context), width: 0.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (int i = 0; i < filteredSurahs.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 0.5,
                      thickness: 0.5,
                      color: AppColors.borderOf(context),
                    ),
                  _buildSurahRow(context, filteredSurahs[i]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBookmarksStrip(List<dynamic> bookmarks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'BOOKMARKS',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                '${bookmarks.length} Saved',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: bookmarks.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final b = bookmarks[idx];
              final surah = CanonicalQuranPack.surahs.firstWhere(
                (s) => s.id == b.surahId,
                orElse: () => CanonicalQuranPack.surahs.first,
              );
              return GestureDetector(
                onTap: () => _openSurah(surah, ayahNumber: b.ayahNumber as int),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.borderOf(context),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.emerald,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        '${b.surahName} ${b.surahId}:${b.ayahNumber}',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVerseMatchRow(BuildContext context, QuranSearchMatch match) {
    return InkWell(
      onTap: () => _openSurah(match.surah, ayahNumber: match.ayahNumber),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${match.surah.nameEnglish} ${match.surah.id}:${match.ayahNumber}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 13,
                  color: AppColors.textMutedOf(context),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              match.arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.amiri(
                color: AppColors.textPrimaryOf(context),
                fontSize: 18,
                height: 1.8,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              match.english,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textSecondaryOf(context),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahRow(BuildContext context, SurahSeedData s) {
    return InkWell(
      onTap: () => _openSurah(s),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.surfaceInsetOf(context),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${s.id}',
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.nameEnglish,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(context),
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${s.nameTranslated} · ${s.versesCount} Verses',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              s.nameArabic,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.amiri(
                color: AppColors.textPrimaryOf(context),
                fontSize: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHadithView(BuildContext context, bool isDark) {
    final collections = CanonicalHadithPack.collections;
    final filteredHadiths = CanonicalHadithPack.coreHadiths.where((h) {
      if (_selectedHadithCollectionId != null &&
          h.collectionId != _selectedHadithCollectionId) {
        return false;
      }
      if (_searchQuery.isEmpty) return true;
      return h.collectionId.toLowerCase().contains(_searchQuery) ||
          h.hadithNumber.toLowerCase().contains(_searchQuery) ||
          h.textEnglish.toLowerCase().contains(_searchQuery) ||
          h.textArabic.contains(_searchQuery) ||
          (h.narrator?.toLowerCase().contains(_searchQuery) ?? false);
    }).toList();

    return ListView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 2,
        bottom: 92 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'CANONICAL COLLECTIONS',
            style: TextStyle(
              color: AppColors.textMutedOf(context),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderOf(context), width: 0.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (int i = 0; i < collections.length; i++) ...[
                if (i > 0)
                  Divider(
                    color: AppColors.borderOf(context),
                    height: 0.5,
                    thickness: 0.5,
                  ),
                Builder(
                  builder: (_) {
                    final col = collections[i];
                    final isSelected = _selectedHadithCollectionId == col.id;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedHadithCollectionId =
                              isSelected ? null : col.id;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    col.nameEnglish,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.emerald
                                          : AppColors.textPrimaryOf(context),
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    '${col.totalHadiths} Narrations · ${col.nameArabic}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppColors.textMutedOf(context),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isSelected
                                  ? CupertinoIcons.checkmark_alt
                                  : CupertinoIcons.chevron_right,
                              size: 15,
                              color: isSelected
                                  ? AppColors.emerald
                                  : AppColors.textMutedOf(context),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 18),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedHadithCollectionId == null
                    ? 'FOUNDATIONAL NARRATIONS (${filteredHadiths.length})'
                    : '${_selectedHadithCollectionId!.toUpperCase()} (${filteredHadiths.length})',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              if (_selectedHadithCollectionId != null)
                GestureDetector(
                  onTap: () =>
                      setState(() => _selectedHadithCollectionId = null),
                  child: const Text(
                    'Show All',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ),

        if (filteredHadiths.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 4),
            child: Text(
              'No seeded narrations matched that filter. Tap Ask AIDeen above for broader guidance.',
              style: TextStyle(
                color: AppColors.textMutedOf(context),
                fontSize: 13,
              ),
            ),
          ),

        for (final hadith in filteredHadiths)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderOf(context), width: 0.5),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${hadith.collectionId.toUpperCase()} #${hadith.hadithNumber}',
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        hadith.grade,
                        style: const TextStyle(
                          color: AppColors.emerald,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  hadith.textArabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.amiri(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 19,
                    height: 1.95,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hadith.textEnglish,
                  style: TextStyle(
                    color: AppColors.textSecondaryOf(context),
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => launchScriptureConsultation(
                      context,
                      ref,
                      title:
                          '${hadith.collectionId.toUpperCase()} #${hadith.hadithNumber}',
                      initialPrompt:
                          'Please explain the context, grading, and fiqh lessons of ${hadith.collectionId.toUpperCase()} #${hadith.hadithNumber}:\n\n'
                          '"${hadith.textEnglish}"',
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceInsetOf(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Ask AIDeen',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _showTopicSearchDialog(BuildContext context) {
    final controller = TextEditingController();
    final isDark = AppColors.isDark(context);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceOf(ctx),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Scripture Topic Finder',
          style: TextStyle(
            color: AppColors.textPrimaryOf(ctx),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Search all 6,236 ayahs offline or open a grounded consultation with AIDeen.',
              style: TextStyle(
                color: AppColors.textMutedOf(ctx),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              style: TextStyle(
                color: AppColors.textPrimaryOf(ctx),
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'e.g. patience, mercy, fasting on travel',
                hintStyle: TextStyle(
                  color: AppColors.textMutedOf(ctx),
                  fontSize: 13,
                ),
                filled: true,
                fillColor: AppColors.surfaceInsetOf(ctx),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.borderOf(ctx),
                    width: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              final q = controller.text.trim();
              Navigator.pop(ctx);
              if (q.isNotEmpty) {
                _searchController.text = q;
                setState(() => _segment = ScriptureSegment.quran);
                _onSearchChanged(q);
              }
            },
            child: const Text(
              'Search Offline',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor:
                  isDark ? Colors.white : const Color(0xFF1C1C1E),
              foregroundColor: isDark ? Colors.black : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final query = controller.text.trim();
              Navigator.pop(ctx);
              if (query.isNotEmpty && mounted) {
                await launchScriptureConsultation(
                  this.context,
                  ref,
                  title: query.length > 36 ? '${query.substring(0, 36)}...' : query,
                  initialPrompt: query,
                );
              }
            },
            child: const Text('Ask AIDeen'),
          ),
        ],
      ),
    );
  }
}
