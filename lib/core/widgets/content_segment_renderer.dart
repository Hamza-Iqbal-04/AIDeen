import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/content_parser.dart';
import '../utils/madhhab_comparison_parser.dart';
import '../../features/chat/presentation/widgets/ayah_card_widget.dart';
import '../../features/chat/presentation/widgets/madhhab_comparison_card_widget.dart';
import '../theme/app_colors.dart';

class ContentSegmentRenderer extends StatelessWidget {
  final String text;
  final TextStyle baseStyle;
  
  const ContentSegmentRenderer({
    super.key,
    required this.text,
    required this.baseStyle,
  });

  @override
  Widget build(BuildContext context) {
    final segments = ContentParser.parse(text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: segments.map((segment) {
        return segment.when(
          text: (textStr) => _buildText(context, textStr),
          image: (url, altText) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: _buildImage(context, url, altText),
          ),
          link: (url, linkText) => Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: GestureDetector(
              onTap: () => _launchUrl(url),
              child: Text(
                linkText,
                style: baseStyle.copyWith(
                  color: AppColors.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildText(BuildContext context, String textStr) {
    var cleanText = textStr
        .replaceAllMapped(RegExp(r'(\[[^\]]+\])\s*\(\s*\)'), (m) => m.group(1)!)
        .replaceAll(RegExp(r'\s*\(\s*\)'), '')
        .replaceAll(RegExp(r'\s*\[\s*\]'), '');

    if (cleanText.trim().isEmpty) return const SizedBox.shrink();

    final parts = MadhhabComparisonParser.split(cleanText);
    final List<Widget> widgets = [];

    for (final part in parts) {
      if (part.type == ContentPartType.comparison && part.comparisonData != null) {
        widgets.add(MadhhabComparisonCardWidget(data: part.comparisonData!));
      } else if (part.text != null && part.text!.trim().isNotEmpty) {
        widgets.addAll(_buildScriptureAndPlainText(context, part.text!));
      }
    }

    if (widgets.isEmpty) {
      return _buildPlainText(textStr);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }

  List<Widget> _buildScriptureAndPlainText(BuildContext context, String rawText) {
    final cleanText = rawText.trim();
    if (cleanText.isEmpty) return [];

    // Match quoted Arabic scripture blocks: "...", “...”, «...», ﴿...﴾
    // Must have >= 15 Arabic characters and >= 75% Arabic ratio
    final quotedArabicRegex = RegExp(
      r'["“«﴿]([\u0600-\u06FF\s\d،؛؟.\-–—:]{15,})["”»﴾]',
      unicode: true,
    );

    final List<_ParsedSegment> segments = [];
    int lastEnd = 0;

    for (final match in quotedArabicRegex.allMatches(cleanText)) {
      final candidate = match.group(1)!.trim();
      final arabicChars = RegExp(r'[\u0600-\u06FF]').allMatches(candidate).length;
      final nonWs = candidate.replaceAll(RegExp(r'\s+'), '').length;

      // Verify that this is truly predominantly an Arabic scripture quote
      if (arabicChars >= 15 && nonWs > 0 && (arabicChars / nonWs) >= 0.75) {
        if (match.start > lastEnd) {
          final preceding = cleanText.substring(lastEnd, match.start).trim();
          if (preceding.isNotEmpty) {
            segments.addAll(_splitParagraphsForScripture(preceding));
          }
        }

        // Detect reference in preceding snippet
        final precedingSnippet = cleanText.substring(
          (match.start - 120).clamp(0, match.start),
          match.start,
        );
        final ref = _findScriptureRef(precedingSnippet);

        segments.add(_ParsedSegment(
          text: candidate,
          isScripture: true,
          reference: ref,
        ));

        lastEnd = match.end;
      }
    }

    if (lastEnd < cleanText.length) {
      final remaining = cleanText.substring(lastEnd).trim();
      if (remaining.isNotEmpty) {
        segments.addAll(_splitParagraphsForScripture(remaining));
      }
    }

    if (segments.isEmpty) {
      segments.addAll(_splitParagraphsForScripture(cleanText));
    }

    if (segments.isEmpty) {
      return [_buildPlainText(cleanText)];
    }

    final List<Widget> widgets = [];
    for (final seg in segments) {
      if (seg.isScripture) {
        widgets.add(AyahCardWidget(
          arabicText: seg.text,
          reference: seg.reference,
        ));
      } else {
        widgets.add(_buildPlainText(seg.text));
      }
    }

    return widgets;
  }

  List<_ParsedSegment> _splitParagraphsForScripture(String text) {
    final List<_ParsedSegment> list = [];
    final paragraphs = text.split(RegExp(r'\n\s*\n'));

    for (int i = 0; i < paragraphs.length; i++) {
      final p = paragraphs[i];
      final trimmed = p.trim();
      if (trimmed.isEmpty) continue;

      final arabicChars = RegExp(r'[\u0600-\u06FF]').allMatches(trimmed).length;
      final nonWs = trimmed.replaceAll(RegExp(r'\s+'), '').length;

      // Standalone unquoted scripture block must be >= 20 Arabic chars and >= 80% Arabic
      if (arabicChars >= 20 && nonWs > 0 && (arabicChars / nonWs) >= 0.80) {
        String? ref;
        if (i > 0) {
          ref = _findScriptureRef(paragraphs[i - 1]);
        }
        list.add(_ParsedSegment(
          text: trimmed
              .replaceAll('"', '')
              .replaceAll('«', '')
              .replaceAll('»', '')
              .trim(),
          isScripture: true,
          reference: ref,
        ));
      } else {
        list.add(_ParsedSegment(
          text: trimmed,
          isScripture: false,
        ));
      }
    }

    return list;
  }

  String? _findScriptureRef(String snippet) {
    final quranMatch = RegExp(
      r'(?:\[|\b)(?:Quran|Surah|Ayah|Ayat)\s*([a-zA-Z\s\-]+)?\s*(\d{1,3}\s*[:_]\s*\d{1,3})(?:\]|\b)',
      caseSensitive: false,
    ).firstMatch(snippet);
    if (quranMatch != null) {
      return 'Quran ${quranMatch.group(2)!.replaceAll('_', ':').trim()}';
    }
    final hadithMatch = RegExp(
      r'(?:\[|\b)(Sahih\s*(?:al-)?Bukhari|Sahih\s*Muslim|Sunan\s*[a-zA-Z]+|Hadith)\s*#?[:_]?\s*(\d+)(?:\]|\b)',
      caseSensitive: false,
    ).firstMatch(snippet);
    if (hadithMatch != null) {
      return '${hadithMatch.group(1)} #${hadithMatch.group(2)}';
    }
    return null;
  }

  Widget _buildPlainText(String textStr) {
    if (textStr.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: RichText(
        text: TextSpan(
          children: _parseRoleplayText(textStr, baseStyle),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context, String url, String altText) {
    return GestureDetector(
      onTap: () => _showFullScreenImage(context, url),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.photo, color: Colors.white54, size: 32),
                    SizedBox(height: 8),
                    Text('Failed to load image', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: const Center(child: CupertinoActivityIndicator()),
            );
          },
        ),
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              panEnabled: true,
              boundaryMargin: const EdgeInsets.all(20),
              minScale: 0.5,
              maxScale: 4,
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(CupertinoIcons.photo, color: Colors.white, size: 64),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(CupertinoIcons.clear_circled_solid, color: Colors.white, size: 32),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.tryParse(urlString);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  List<TextSpan> _parseRoleplayText(String text, TextStyle style) {
    final List<TextSpan> spans = [];
    final RegExp regExp = RegExp(r'\*([^*]+)\*');
    
    int start = 0;
    for (final match in regExp.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(
          text: text.substring(start, match.start),
          style: style,
        ));
      }
      spans.add(TextSpan(
        text: '*${match.group(1)}*',
        style: style.copyWith(
          fontStyle: FontStyle.italic,
          color: style.color?.withAlpha(160),
        ),
      ));
      start = match.end;
    }
    
    if (start < text.length) {
      spans.add(TextSpan(
        text: text.substring(start),
        style: style,
      ));
    }
    
    return spans;
  }
}

class _ParsedSegment {
  final String text;
  final bool isScripture;
  final String? reference;

  _ParsedSegment({
    required this.text,
    required this.isScripture,
    this.reference,
  });
}
