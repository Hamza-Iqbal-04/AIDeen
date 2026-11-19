import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';

class AyahExegesisSheet extends ConsumerWidget {
  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String arabicText;
  final String translationText;
  final String? sababNuzul;
  final Map<String, String>? madhhabRulings;

  const AyahExegesisSheet({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.arabicText,
    required this.translationText,
    this.sababNuzul,
    this.madhhabRulings,
  });

  static void show(
    BuildContext context, {
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required String arabicText,
    required String translationText,
    String? sababNuzul,
    Map<String, String>? madhhabRulings,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AyahExegesisSheet(
        surahNumber: surahNumber,
        surahName: surahName,
        ayahNumber: ayahNumber,
        arabicText: arabicText,
        translationText: translationText,
        sababNuzul: sababNuzul,
        madhhabRulings: madhhabRulings,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final defaultSabab = sababNuzul ??
        'Revealed in Medinah concerning the practical rulings of worship, travel, and mutual obligations. Classical mufassirun note this verse establishes the divine principle of legal leniency (Takhfif) and protection for the believers.';

    final rulings = madhhabRulings ??
        {
          'Hanafi': 'Emphatic legal requirement (Wajib / \'Azimah) adhering strictly to textual dispensation.',
          'Shafi\'i & Maliki': 'Virtuous divine dispensation (Rukhsah); completing the standard prayer remains valid.',
          'Hanbali': 'Strongly recommended Sunnah; taking the concession is more beloved to Allah.',
        };

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(
          top: BorderSide(color: AppColors.borderOf(context), width: 0.5),
        ),
      ),
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 24),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Pull handle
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
            const SizedBox(height: 14),

            // Header Lockup
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          'AI',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Ask AIDeen — Verse Exegesis',
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(context),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(CupertinoIcons.xmark_circle_fill, size: 20, color: AppColors.textMutedOf(context)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Scrollable Content
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  // Scripture Snippet Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF141416) : const Color(0xFFF7F7F9),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Surah $surahName $surahNumber:$ayahNumber',
                              style: const TextStyle(
                                color: AppColors.emerald,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Tafsir Analysis',
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          arabicText,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 20,
                            fontFamily: 'Amiri',
                            height: 2.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '"$translationText"',
                          style: TextStyle(
                            color: AppColors.textSecondaryOf(context),
                            fontSize: 13.5,
                            fontStyle: FontStyle.italic,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Sabab an-Nuzul Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withOpacity(isDark ? 0.08 : 0.05),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.emerald.withOpacity(0.2), width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'OCCASION OF REVELATION (SABAB AN-NUZUL)',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          defaultSabab,
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Classical Jurisprudence Inset Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF141416) : const Color(0xFFF7F7F9),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CROSS-MADHHAB CLASSICAL RULINGS',
                          style: TextStyle(
                            color: AppColors.textMutedOf(context),
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final entry in rulings.entries) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3.5),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('• ', style: TextStyle(color: AppColors.emerald, fontWeight: FontWeight.bold, fontSize: 13)),
                                Text('${entry.key}: ', style: TextStyle(color: AppColors.textPrimaryOf(context), fontWeight: FontWeight.bold, fontSize: 13)),
                                Expanded(
                                  child: Text(
                                    entry.value,
                                    style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 12.5, height: 1.35),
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

            const SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? Colors.white : const Color(0xFF1C1C1E),
                      foregroundColor: isDark ? Colors.black : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    icon: const Icon(CupertinoIcons.chat_bubble_2_fill, size: 16),
                    label: const Text('Discuss in Assistant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    onPressed: () {
                      Navigator.pop(context);
                      // Navigate to chats
                      context.go('/chats');
                    },
                  ),
                ),
                const SizedBox(width: 10),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                    foregroundColor: AppColors.textPrimaryOf(context),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
