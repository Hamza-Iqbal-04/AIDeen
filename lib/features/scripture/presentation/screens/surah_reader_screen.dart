import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../qdi/data/datasources/canonical_quran_pack.dart';
import '../../domain/services/quran_text_service.dart';
import '../widgets/ayah_exegesis_sheet.dart';

enum ScriptureDisplayMode { both, arabicOnly, englishOnly }

class SurahReaderScreen extends StatefulWidget {
  final SurahSeedData surah;

  const SurahReaderScreen({super.key, required this.surah});

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  ScriptureDisplayMode _mode = ScriptureDisplayMode.both;
  List<QuranVerse>? _verses;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadVerses();
  }

  Future<void> _loadVerses() async {
    final v = await QuranTextService.getVersesForSurah(
      widget.surah.id,
      widget.surah.versesCount,
    );
    if (mounted) {
      setState(() {
        _verses = v;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundOf(context),
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: BorderSide(color: AppColors.borderOf(context), width: 0.5)),
        leading: IconButton(
          icon: Icon(
            isApple ? CupertinoIcons.chevron_back : Icons.arrow_back,
            color: AppColors.emerald,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              'Surah ${widget.surah.nameEnglish}',
              style: TextStyle(
                color: AppColors.textPrimaryOf(context),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${widget.surah.versesCount} Verses · ${widget.surah.revelationPlace.toUpperCase()}',
              style: TextStyle(
                color: AppColors.textMutedOf(context),
                fontSize: 11,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          // Display Mode Toggle
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: PopupMenuButton<ScriptureDisplayMode>(
              icon: Icon(CupertinoIcons.textformat, color: AppColors.textPrimaryOf(context), size: 20),
              color: AppColors.surfaceOf(context),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              onSelected: (m) => setState(() => _mode = m),
              itemBuilder: (ctx) => [
                CheckedPopupMenuItem(
                  value: ScriptureDisplayMode.both,
                  checked: _mode == ScriptureDisplayMode.both,
                  child: Text('Arabic & English', style: TextStyle(color: AppColors.textPrimaryOf(context))),
                ),
                CheckedPopupMenuItem(
                  value: ScriptureDisplayMode.arabicOnly,
                  checked: _mode == ScriptureDisplayMode.arabicOnly,
                  child: Text('Arabic Only', style: TextStyle(color: AppColors.textPrimaryOf(context))),
                ),
                CheckedPopupMenuItem(
                  value: ScriptureDisplayMode.englishOnly,
                  checked: _mode == ScriptureDisplayMode.englishOnly,
                  child: Text('English Only', style: TextStyle(color: AppColors.textPrimaryOf(context))),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.emerald))
          : ResponsiveContainer(
              maxWidth: 700,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: (_verses?.length ?? 0) + 1, // +1 for Bismillah header
                itemBuilder: (context, idx) {
                  if (idx == 0) {
                    // Bismillah Header (omitted for Surah 9 At-Tawbah)
                    if (widget.surah.id == 9) return const SizedBox.shrink();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 20, top: 4),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: AppColors.borderOf(context), width: 0.5)),
                      ),
                      child: Text(
                        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 26,
                          fontFamily: 'Amiri',
                        ),
                      ),
                    );
                  }

                  final verse = _verses![idx - 1];
                  return _buildVerseCard(context, verse, isDark);
                },
              ),
            ),
    );
  }

  Widget _buildVerseCard(BuildContext context, QuranVerse verse, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.02),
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
                // Top Reference Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${verse.surahNumber}:${verse.ayahNumber}',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          'Analyze with AIDeen',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(CupertinoIcons.sparkles, size: 13, color: AppColors.emerald),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Arabic Text
                if (_mode == ScriptureDisplayMode.both || _mode == ScriptureDisplayMode.arabicOnly)
                  Text(
                    verse.arabic,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(context),
                      fontSize: 22,
                      fontFamily: 'Amiri',
                      height: 2.1,
                    ),
                  ),

                // English Text
                if (_mode == ScriptureDisplayMode.both || _mode == ScriptureDisplayMode.englishOnly) ...[
                  if (_mode == ScriptureDisplayMode.both) ...[
                    const SizedBox(height: 10),
                    Divider(color: AppColors.borderOf(context), height: 1, thickness: 0.5),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    verse.english,
                    style: TextStyle(
                      color: AppColors.textSecondaryOf(context),
                      fontSize: 14,
                      height: 1.45,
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
