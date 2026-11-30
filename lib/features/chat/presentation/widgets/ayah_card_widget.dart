import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AyahCardWidget extends StatelessWidget {
  final String arabicText;
  final String? englishTranslation;
  final String? reference;
  final VoidCallback? onRecite;

  const AyahCardWidget({
    super.key,
    required this.arabicText,
    this.englishTranslation,
    this.reference,
    this.onRecite,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cleanArabic = arabicText
        .replaceAll('"', '')
        .replaceAll('«', '')
        .replaceAll('»', '')
        .replaceAll('﴿', '')
        .replaceAll('﴾', '')
        .trim();

    final displayTitle = reference?.trim().isNotEmpty == true
        ? reference!.trim()
        : 'Ayat al-Quran';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 89 : 10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Apple Header Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.book,
                        size: 14,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          displayTitle,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: onRecite ??
                      () {
                        Clipboard.setData(ClipboardData(text: cleanArabic));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Ayah copied to clipboard'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          onRecite != null
                              ? CupertinoIcons.play_fill
                              : CupertinoIcons.doc_on_clipboard,
                          size: 11,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          onRecite != null ? 'Recite' : 'Copy',
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Hairline separator
          Divider(
            height: 0.5,
            thickness: 0.5,
            color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
          ),

          // Arabic Scripture Body (High Contrast in both Dark and Light Mode)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SelectableText(
                cleanArabic,
                textAlign: TextAlign.right,
                style: GoogleFonts.amiri(
                  fontSize: 23,
                  height: 2.1,
                  fontWeight: FontWeight.normal,
                  color: isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
                ),
              ),
            ),
          ),

          // Translation Section (if present)
          if (englishTranslation != null && englishTranslation!.trim().isNotEmpty) ...[
            Divider(
              height: 0.5,
              thickness: 0.5,
              color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    '“${englishTranslation!.trim()}”',
                    style: TextStyle(
                      color: isDark ? const Color(0xFFD1D1D6) : const Color(0xFF3A3A3C),
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Translation: Sahih International',
                    style: TextStyle(
                      color: isDark ? const Color(0xFF8E8E93) : const Color(0xFF8E8E93),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
