import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../prompt_engine/domain/models/citation_record.dart';
import '../../../qdi/presentation/providers/qdi_providers.dart';

class SourceDetailBottomSheet extends ConsumerStatefulWidget {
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
  ConsumerState<SourceDetailBottomSheet> createState() => _SourceDetailBottomSheetState();
}

class _SourceDetailBottomSheetState extends ConsumerState<SourceDetailBottomSheet> {
  String _arabicText = '';
  String _englishText = '';
  String _explanationText = '';

  @override
  void initState() {
    super.initState();
    _parseInitialText();
    _resolveAuthenticTextIfNeeded();
  }

  void _parseInitialText() {
    final actual = widget.citation.actualText;
    final claimed = widget.citation.claimedText;

    if (actual != null && actual.trim().isNotEmpty) {
      _extractArabicAndEnglish(actual);
      if (claimed != null && claimed.trim().isNotEmpty) {
        final cleanClaimed = claimed.trim();
        if (cleanClaimed != _englishText && cleanClaimed != _arabicText) {
          _explanationText = cleanClaimed;
        }
      }
    } else if (claimed != null && claimed.trim().isNotEmpty) {
      _extractArabicAndEnglish(claimed);
    }
  }

  void _extractArabicAndEnglish(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final arabicRegex = RegExp(r'[\u0600-\u06FF]');

    if (trimmed.contains('Translation:')) {
      final parts = trimmed.split('Translation:');
      final potentialArabic = parts[0]
          .replaceAll(RegExp(r'\[Quran[^\]]+\]|\[Hadith[^\]]+\]'), '')
          .trim();
      if (arabicRegex.hasMatch(potentialArabic)) {
        _arabicText = potentialArabic;
      } else if (potentialArabic.isNotEmpty) {
        _explanationText = potentialArabic;
      }
      _englishText = parts[1].trim();
    } else if (trimmed.contains('\n\n')) {
      final parts = trimmed.split('\n\n');
      final firstPart = parts[0]
          .replaceAll(RegExp(r'\[Quran[^\]]+\]|\[Hadith[^\]]+\]'), '')
          .trim();
      if (arabicRegex.hasMatch(firstPart)) {
        _arabicText = firstPart;
        _englishText = parts.sublist(1).join('\n\n').trim();
      } else {
        _englishText = trimmed;
      }
    } else {
      if (arabicRegex.hasMatch(trimmed)) {
        _arabicText = trimmed;
      } else {
        _englishText = trimmed;
      }
    }
  }

  Future<void> _resolveAuthenticTextIfNeeded() async {
    // If we already have authentic Arabic text and English translation, no extra fetch needed
    if (_arabicText.isNotEmpty && _englishText.isNotEmpty && !_englishText.startsWith('Retrieved')) {
      return;
    }

    final repo = ref.read(islamicKnowledgeRepositoryProvider);
    final citation = widget.citation;

    try {
      // 1. Try resolving by Quran chapter:verse (handles 2:255, quran_2_255, Quran 2:255)
      final quranMatch = RegExp(r'(?:quran[_\s:]*)?(\d+)\s*[:_]\s*(\d+)', caseSensitive: false)
          .firstMatch('${citation.sourceId} ${citation.title}');
      if (quranMatch != null) {
        final surah = int.tryParse(quranMatch.group(1)!);
        final ayah = int.tryParse(quranMatch.group(2)!);
        if (surah != null && ayah != null && surah >= 1 && surah <= 114) {
          final res = await repo.getAyahText(surah, ayah);
          if (res != null && res.isNotEmpty && mounted) {
            setState(() {
              _extractArabicAndEnglish(res);
              if (citation.claimedText != null && citation.claimedText!.trim().isNotEmpty) {
                final claimed = citation.claimedText!.trim();
                if (claimed != _englishText && claimed != _arabicText) {
                  _explanationText = claimed;
                }
              }
            });
            return;
          }
        }
      }

      // 2. Try resolving by Hadith collection + number
      final hadithMatch = RegExp(r'(bukhari|muslim|nawawi)\w*\s*#?[:_]?\s*(\d+)', caseSensitive: false)
          .firstMatch('${citation.sourceId} ${citation.title}');
      if (hadithMatch != null) {
        final coll = hadithMatch.group(1)!;
        final num = hadithMatch.group(2)!;
        final res = await repo.resolveCitation('$coll $num');
        if (res != null && res.isNotEmpty && mounted) {
          setState(() {
            _extractArabicAndEnglish(res);
            if (citation.claimedText != null && citation.claimedText!.trim().isNotEmpty) {
              final claimed = citation.claimedText!.trim();
              if (claimed != _englishText && claimed != _arabicText) {
                _explanationText = claimed;
              }
            }
          });
          return;
        }
      }

      // 3. Fallback resolve by citation title or ID
      final res = await repo.resolveCitation(citation.sourceId) ?? await repo.resolveCitation(citation.title);
      if (res != null && res.isNotEmpty && mounted) {
        setState(() {
          _extractArabicAndEnglish(res);
          if (citation.claimedText != null && citation.claimedText!.trim().isNotEmpty) {
            final claimed = citation.claimedText!.trim();
            if (claimed != _englishText && claimed != _arabicText) {
              _explanationText = claimed;
            }
          }
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final citation = widget.citation;
    final bool isQuran = citation.sourceId.toLowerCase().contains('quran') ||
        citation.title.toLowerCase().contains('quran');
    final bool isHadith = citation.sourceId.toLowerCase().contains('bukhari') ||
        citation.sourceId.toLowerCase().contains('muslim') ||
        citation.title.toLowerCase().contains('hadith');

    final cleanTitle = citation.title.replaceAll(RegExp(r'\[Web:\s*[^\]]+\]'), '').trim();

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
                          cleanTitle,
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
                  _buildBadge(
                    label: _formatBadgeLabel(citation.sourceId, citation.title),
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
                    if (_arabicText.isNotEmpty) ...[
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
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.secondary.withAlpha(80)),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: SelectableText(
                            _arabicText,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.amiri(
                              fontSize: 20,
                              height: 1.9,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // English Translation / Source Content
                    if (_englishText.isNotEmpty) ...[
                      Text(
                        _arabicText.isNotEmpty ? 'ENGLISH TRANSLATION' : 'SOURCE EVIDENCE & CONTENT',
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
                          _englishText,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Evidence Explanation & Context
                    if (_explanationText.isNotEmpty) ...[
                      Text(
                        'EVIDENCE CONTEXT & USAGE',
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
                          _explanationText,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (_arabicText.isEmpty && _englishText.isEmpty && _explanationText.isEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          'Verified reference for $cleanTitle recorded in offline Islamic knowledge repository.',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    const SizedBox(height: 8),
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
                        final buffer = StringBuffer(citation.title);
                        if (_arabicText.isNotEmpty) {
                          buffer.write('\n\n$_arabicText');
                        }
                        if (_englishText.isNotEmpty) {
                          buffer.write('\n\nTranslation: $_englishText');
                        }
                        if (_explanationText.isNotEmpty) {
                          buffer.write('\n\nContext: $_explanationText');
                        }
                        Clipboard.setData(ClipboardData(text: buffer.toString()));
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

  String _formatBadgeLabel(String sourceId, String title) {
    final lowerId = sourceId.toLowerCase();
    if (lowerId.startsWith('quran_')) {
      final parts = lowerId.split('_');
      if (parts.length >= 3) return 'Quran ${parts[1]}:${parts[2]}';
    }
    if (lowerId.startsWith('bukhari_')) {
      return 'Sahih al-Bukhari #${lowerId.substring(8)}';
    }
    if (lowerId.startsWith('muslim_')) {
      return 'Sahih Muslim #${lowerId.substring(7)}';
    }
    if (lowerId.contains('seekers')) return 'SeekersGuidance';
    if (lowerId.contains('islamqa')) return 'IslamQA';
    if (lowerId.contains('islamweb')) return 'IslamWeb';
    if (lowerId.contains('alifta')) return 'Dar al-Ifta';
    if (lowerId.contains('dorar')) return 'Dorar.net';
    if (lowerId.contains('binbaz')) return 'Imam Ibn Baz';
    final clean = title.replaceAll(RegExp(r'\[Web:\s*[^\]]+\]'), '').trim();
    return clean.length > 25 ? clean.substring(0, 25) : clean;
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
