import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../qdi/data/datasources/canonical_quran_pack.dart';
import '../../../qdi/data/datasources/canonical_hadith_pack.dart';
import 'surah_reader_screen.dart';

enum ScriptureSegment { quran, hadith }

class ScriptureScreen extends StatefulWidget {
  const ScriptureScreen({super.key});

  @override
  State<ScriptureScreen> createState() => _ScriptureScreenState();
}

class _ScriptureScreenState extends State<ScriptureScreen> {
  ScriptureSegment _segment = ScriptureSegment.quran;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      body: SafeArea(
        bottom: false,
        child: ResponsiveContainer(
          maxWidth: 650,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Screen Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CANONICAL REPOSITORY',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Scripture',
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(context),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                        ),
                        child: const Icon(CupertinoIcons.search, size: 16, color: AppColors.emerald),
                      ),
                      onPressed: () => _showSemanticSearchDialog(context),
                    ),
                  ],
                ),
              ),

              // Segmented Control: [ The Noble Quran | Prophetic Hadith ]
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFE5E5EA),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildSegmentButton(
                          title: 'The Noble Quran',
                          isSelected: _segment == ScriptureSegment.quran,
                          onTap: () => setState(() => _segment = ScriptureSegment.quran),
                        ),
                      ),
                      Expanded(
                        child: _buildSegmentButton(
                          title: 'Prophetic Hadith',
                          isSelected: _segment == ScriptureSegment.hadith,
                          onTap: () => setState(() => _segment = ScriptureSegment.hadith),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Filter Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Icon(CupertinoIcons.search, size: 16, color: AppColors.textMutedOf(context)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 14),
                          decoration: InputDecoration(
                            hintText: _segment == ScriptureSegment.quran
                                ? 'Search 114 Surahs by name or number...'
                                : 'Search Hadith collections...',
                            hintStyle: TextStyle(color: AppColors.textMutedOf(context), fontSize: 13),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          child: Icon(CupertinoIcons.clear_circled_solid, size: 16, color: AppColors.textMutedOf(context)),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // Main List
              Expanded(
                child: _segment == ScriptureSegment.quran
                    ? _buildQuranSurahsList(context, isDark)
                    : _buildHadithCollectionsList(context, isDark),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF2C2C2E) : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected
                ? AppColors.textPrimaryOf(context)
                : AppColors.textMutedOf(context),
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildQuranSurahsList(BuildContext context, bool isDark) {
    final surahs = CanonicalQuranPack.surahs.where((s) {
      if (_searchQuery.isEmpty) return true;
      return s.id.toString() == _searchQuery ||
          s.nameEnglish.toLowerCase().contains(_searchQuery) ||
          s.nameTranslated.toLowerCase().contains(_searchQuery) ||
          s.nameArabic.contains(_searchQuery);
    }).toList();

    return ListView.builder(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 90, top: 4),
      itemCount: surahs.length + 1, // +1 for Natural language search prompt card
      itemBuilder: (context, idx) {
        if (idx == 0) {
          // AI Natural Language Prompt Pill
          return GestureDetector(
            onTap: () => _showSemanticSearchDialog(context),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.emerald.withOpacity(isDark ? 0.08 : 0.06),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.emerald.withOpacity(0.25), width: 0.8),
              ),
              child: Row(
                children: [
                  const Icon(CupertinoIcons.sparkles, color: AppColors.emerald, size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Ask AI: e.g. "verses about patience during grief"',
                      style: TextStyle(
                        color: AppColors.emerald,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(CupertinoIcons.chevron_right, color: AppColors.emerald, size: 14),
                ],
              ),
            ),
          );
        }

        final s = surahs[idx - 1];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderOf(context), width: 0.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SurahReaderScreen(surah: s)),
              );
            },
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${s.id}',
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            title: Text(
              s.nameEnglish,
              style: TextStyle(
                color: AppColors.textPrimaryOf(context),
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              '${s.nameTranslated} · ${s.versesCount} Verses · ${s.revelationPlace.toUpperCase()}',
              style: TextStyle(
                color: AppColors.textMutedOf(context),
                fontSize: 11.5,
              ),
            ),
            trailing: Text(
              s.nameArabic,
              style: TextStyle(
                color: AppColors.textPrimaryOf(context),
                fontSize: 18,
                fontFamily: 'Amiri',
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHadithCollectionsList(BuildContext context, bool isDark) {
    final collections = CanonicalHadithPack.collections;
    final coreHadiths = CanonicalHadithPack.coreHadiths;

    return ListView(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 90, top: 4),
      children: [
        // Collections Group
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderOf(context), width: 0.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.3 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (int i = 0; i < collections.length; i++) ...[
                if (i > 0) Divider(color: AppColors.borderOf(context), height: 1, thickness: 0.5),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  title: Row(
                    children: [
                      Text(
                        collections[i].nameEnglish,
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Canonical',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    '${collections[i].totalHadiths} Authentic Narrations · ${collections[i].nameArabic}',
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 12,
                    ),
                  ),
                  trailing: Icon(CupertinoIcons.chevron_right, size: 14, color: AppColors.textMutedOf(context)),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Core Narrations Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Text(
            'FOUNDATIONAL PROPHETIC TRADITIONS',
            style: TextStyle(
              color: AppColors.textMutedOf(context),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),

        for (final hadith in coreHadiths) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderOf(context), width: 0.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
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
                      style: const TextStyle(
                        color: AppColors.emerald,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        hadith.grade,
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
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
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 18,
                    fontFamily: 'Amiri',
                    height: 2.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hadith.textEnglish,
                  style: TextStyle(
                    color: AppColors.textSecondaryOf(context),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _showSemanticSearchDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(CupertinoIcons.sparkles, color: AppColors.emerald, size: 20),
            const SizedBox(width: 8),
            Text('Semantic Topic Finder', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 17)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Search the complete Quran and Hadith using conceptual natural language questions.',
              style: TextStyle(color: AppColors.textMutedOf(context), fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 14),
              decoration: InputDecoration(
                hintText: 'e.g. rulings on fasting during travel',
                hintStyle: TextStyle(color: AppColors.textMutedOf(context), fontSize: 13),
                filled: true,
                fillColor: AppColors.surfaceLightOf(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.borderOf(context), width: 0.5),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: AppColors.textMutedOf(context))),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.emerald,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              final query = controller.text.trim();
              Navigator.pop(ctx);
              if (query.isNotEmpty) {
                // Navigate to assistant
                context.go('/chats');
              }
            },
            child: const Text('Search in Assistant'),
          ),
        ],
      ),
    );
  }
}
