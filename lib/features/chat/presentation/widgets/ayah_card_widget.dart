import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class AyahCardWidget extends StatelessWidget {
  final String arabicText;
  final String? englishTranslation;
  final String? reference;

  const AyahCardWidget({
    super.key,
    required this.arabicText,
    this.englishTranslation,
    this.reference,
  });

  @override
  Widget build(BuildContext context) {
    final cleanArabic = arabicText
        .replaceAll('"', '')
        .replaceAll('«', '')
        .replaceAll('»', '')
        .trim();

    final displayTitle = reference?.trim().isNotEmpty == true
        ? reference!.trim()
        : 'Ayat al-Quran';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: const Color(0xFF141F18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF2E7D32).withAlpha(120),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1B2E22),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
              border: Border(
                bottom: BorderSide(
                  color: const Color(0xFF2E7D32).withAlpha(80),
                  width: 0.8,
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  CupertinoIcons.book_fill,
                  size: 14,
                  color: Color(0xFF81C784),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    displayTitle.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF81C784),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: cleanArabic));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Ayah copied to clipboard'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          CupertinoIcons.doc_on_clipboard,
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Copy',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Arabic Scripture Body
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SelectableText(
                '﴿ $cleanArabic ﴾',
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(
                  fontSize: 20,
                  height: 1.9,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFF9F9FB),
                ),
              ),
            ),
          ),

          // Optional Translation Section
          if (englishTranslation != null && englishTranslation!.trim().isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 0.8,
              color: AppColors.border.withAlpha(100),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: SelectableText(
                englishTranslation!.trim(),
                style: AppTypography.bodySmall.copyWith(
                  color: const Color(0xFFD1D1D6),
                  fontStyle: FontStyle.italic,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
