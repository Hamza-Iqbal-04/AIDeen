import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../prompt_engine/domain/models/citation_record.dart';

class SourceDetailBottomSheet extends StatelessWidget {
  final CitationRecord citation;

  const SourceDetailBottomSheet({
    super.key,
    required this.citation,
  });

  static void show(BuildContext context, CitationRecord citation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SourceDetailBottomSheet(citation: citation),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isQuran = citation.sourceId.toLowerCase().contains('quran') ||
        citation.title.toLowerCase().contains('quran');
    final bool isHadith = citation.sourceId.toLowerCase().contains('bukhari') ||
        citation.sourceId.toLowerCase().contains('muslim') ||
        citation.title.toLowerCase().contains('hadith');

    // Split Arabic and translation if present in actualText
    String arabicText = '';
    String englishText = citation.actualText ?? citation.claimedText ?? '';

    if (englishText.contains('Translation:')) {
      final parts = englishText.split('Translation:');
      arabicText = parts[0].replaceAll(RegExp(r'\[Quran[^\]]+\]|\[Hadith[^\]]+\]'), '').trim();
      englishText = parts[1].trim();
    } else if (englishText.contains('\n\n')) {
      final parts = englishText.split('\n\n');
      if (parts.length >= 2) {
        arabicText = parts[0].trim();
        englishText = parts.sublist(1).join('\n\n').trim();
      }
    }

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(40),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isQuran
                          ? CupertinoIcons.book
                          : isHadith
                              ? CupertinoIcons.doc_text
                              : CupertinoIcons.sparkles,
                      color: AppColors.secondary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          citation.title,
                          style: AppTypography.titleLarge.copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (citation.subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            citation.subtitle!,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(CupertinoIcons.xmark_circle_fill, color: AppColors.textMuted),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Badges row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _buildBadge(
                    label: citation.isVerified ? 'VERIFIED EVIDENCE' : 'UNVERIFIED',
                    color: citation.isVerified ? const Color(0xFF2E7D32) : AppColors.warning,
                    icon: citation.isVerified ? CupertinoIcons.checkmark_seal_fill : CupertinoIcons.exclamationmark_triangle_fill,
                  ),
                  _buildBadge(
                    label: citation.sourceOrigin.toUpperCase(),
                    color: citation.sourceOrigin == 'web' ? const Color(0xFF0288D1) : const Color(0xFF455A64),
                    icon: citation.sourceOrigin == 'web' ? CupertinoIcons.globe : CupertinoIcons.device_phone_portrait,
                  ),
                  if (citation.sourceId.isNotEmpty)
                    _buildBadge(
                      label: citation.sourceId,
                      color: AppColors.surfaceLight,
                      textColor: AppColors.textSecondary,
                      icon: CupertinoIcons.tag,
                    ),
                ],
              ),
            ),

            const Divider(color: AppColors.border, height: 24),

            // Content Scrollable
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Failure Reason if unverified
                    if (citation.failureReason != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.warning.withAlpha(100)),
                        ),
                        child: Row(
                          children: [
                            const Icon(CupertinoIcons.exclamationmark_triangle, color: AppColors.warning, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                citation.failureReason!,
                                style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Arabic Text block (if present)
                    if (arabicText.isNotEmpty) ...[
                      Text(
                        'ARABIC TEXT',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            arabicText,
                            style: const TextStyle(
                              fontSize: 19,
                              height: 1.7,
                              color: AppColors.textPrimary,
                              fontFamily: 'Amiri',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // English Translation / Content
                    Text(
                      'TRANSLATION & EXPLANATION',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: SelectableText(
                        englishText.isNotEmpty ? englishText : 'No additional text recorded.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Footer action buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(CupertinoIcons.doc_on_clipboard, size: 16, color: AppColors.primary),
                      label: const Text('Copy Citation', style: TextStyle(color: AppColors.primary)),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(
                          text: '${citation.title}\n\n$arabicText\n\n$englishText',
                        ));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Citation copied to clipboard'), duration: Duration(seconds: 2)),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Done', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge({
    required String label,
    required Color color,
    required IconData icon,
    Color textColor = Colors.white,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
