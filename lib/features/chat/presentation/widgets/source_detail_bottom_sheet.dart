import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF),
        borderRadius: const BorderRadius.only(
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
                margin: const EdgeInsets.only(top: 10, bottom: 10),
                width: 36,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFD1D1D6),
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA),
                        width: 0.5,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        isQuran
                            ? CupertinoIcons.book
                            : isHadith
                                ? CupertinoIcons.doc_text
                                : CupertinoIcons.bookmark,
                        color: isDark ? Colors.white : Colors.black,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cleanTitle,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (citation.subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            citation.subtitle!,
                            style: const TextStyle(
                              color: Color(0xFF8E8E93),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(CupertinoIcons.xmark_circle_fill, color: Color(0xFF8E8E93), size: 22),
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
                    color: citation.isVerified ? const Color(0xFF34C759) : const Color(0xFFFF9500),
                    icon: citation.isVerified ? CupertinoIcons.checkmark_seal_fill : CupertinoIcons.exclamationmark_triangle_fill,
                  ),
                  _buildBadge(
                    label: citation.sourceOrigin.toUpperCase(),
                    color: const Color(0xFF007AFF),
                    icon: citation.sourceOrigin == 'web' ? CupertinoIcons.globe : CupertinoIcons.device_phone_portrait,
                  ),
                  _buildBadge(
                    label: _formatBadgeLabel(citation.sourceId, citation.title),
                    color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7),
                    textColor: isDark ? Colors.white : Colors.black,
                    icon: CupertinoIcons.tag,
                  ),
                ],
              ),
            ),

            Divider(
              color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
              height: 20,
              thickness: 0.5,
            ),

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
                          color: const Color(0xFFFF9500).withAlpha(30),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFF9500).withAlpha(100), width: 0.5),
                        ),
                        child: Row(
                          children: [
                            const Icon(CupertinoIcons.exclamationmark_triangle, color: Color(0xFFFF9500), size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                citation.failureReason!,
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Arabic Text block (if present)
                    if (_arabicText.isNotEmpty) ...[
                      const Text(
                        'ARABIC SCRIPTURE',
                        style: TextStyle(
                          color: Color(0xFF8E8E93),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF000000) : const Color(0xFFF7F7F9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                            width: 0.5,
                          ),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: SelectableText(
                            _arabicText,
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
                      const SizedBox(height: 16),
                    ],

                    // English Translation / Source Content
                    if (_englishText.isNotEmpty) ...[
                      Text(
                        _arabicText.isNotEmpty ? 'ENGLISH TRANSLATION' : 'SOURCE EVIDENCE & CONTENT',
                        style: const TextStyle(
                          color: Color(0xFF8E8E93),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF7F7F9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA),
                            width: 0.5,
                          ),
                        ),
                        child: SelectableText(
                          _englishText,
                          style: TextStyle(
                            color: isDark ? const Color(0xFFD1D1D6) : const Color(0xFF3A3A3C),
                            fontSize: 14.5,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Evidence Explanation & Context
                    if (_explanationText.isNotEmpty) ...[
                      const Text(
                        'EVIDENCE CONTEXT & USAGE',
                        style: TextStyle(
                          color: Color(0xFF8E8E93),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF7F7F9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA),
                            width: 0.5,
                          ),
                        ),
                        child: SelectableText(
                          _explanationText,
                          style: TextStyle(
                            color: isDark ? const Color(0xFFD1D1D6) : const Color(0xFF3A3A3C),
                            fontSize: 14,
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
                          color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF7F7F9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA),
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          'Verified reference for ${citation.title} recorded in offline Islamic knowledge repository.',
                          style: TextStyle(
                            color: isDark ? const Color(0xFFD1D1D6) : const Color(0xFF3A3A3C),
                            fontSize: 14,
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
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7),
                      borderRadius: BorderRadius.circular(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.doc_on_clipboard, size: 15, color: isDark ? Colors.white : Colors.black),
                          const SizedBox(width: 6),
                          Text(
                            'Copy Citation',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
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
                    child: CupertinoButton(
                      color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      borderRadius: BorderRadius.circular(16),
                      child: Text(
                        'Done',
                        style: TextStyle(
                          color: isDark ? Colors.black : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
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
      final num = lowerId.replaceFirst('bukhari_', '');
      return 'Sahih al-Bukhari #$num';
    }
    if (lowerId.startsWith('muslim_')) {
      final num = lowerId.replaceFirst('muslim_', '');
      return 'Sahih Muslim #$num';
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
        color: color.withAlpha(45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(100), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
