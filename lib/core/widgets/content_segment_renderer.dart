import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/content_parser.dart';
import '../../features/chat/presentation/widgets/ayah_card_widget.dart';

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
                  color: Colors.lightBlueAccent,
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

    // Check if the text contains a quoted Arabic block
    final arabicQuoteRegex = RegExp(
      r'["“«﴿]([\u0600-\u06FF\s\d،؛؟.\-–—:]{15,})["”»﴾]',
      unicode: true,
    );

    final List<Widget> widgets = [];
    int lastEnd = 0;

    for (final match in arabicQuoteRegex.allMatches(cleanText)) {
      if (match.start > lastEnd) {
        final preceding = cleanText.substring(lastEnd, match.start).trim();
        if (preceding.isNotEmpty) {
          widgets.add(_buildPlainText(preceding));
        }
      }

      final arabicContent = match.group(1)!.trim();
      // Detect Quran or Hadith reference in preceding context
      String? ref;
      final precedingSnippet = cleanText.substring(
        (match.start - 100).clamp(0, match.start),
        match.start,
      );
      final refMatch = RegExp(
        r'(?:\[|\b)(?:Quran|Surah|Ayah|Ayat)\s*([a-zA-Z\s\-]+)?\s*(\d{1,3}\s*:\s*\d{1,3})(?:\]|\b)',
        caseSensitive: false,
      ).firstMatch(precedingSnippet);
      if (refMatch != null) {
        ref = 'Quran ${refMatch.group(2)!.trim()}';
      }

      // Check if immediately followed by an English translation quote or statement
      String? englishTrans;
      final followingSnippet = cleanText.substring(
        match.end,
        (match.end + 400).clamp(match.end, cleanText.length),
      );
      final transMatch = RegExp(
        r'^\s*(?:Translation:\s*|Meaning:\s*)?["“]([^"”]{10,350})["”]',
        caseSensitive: false,
      ).firstMatch(followingSnippet);

      int consumedEnd = match.end;
      if (transMatch != null && !RegExp(r'[\u0600-\u06FF]').hasMatch(transMatch.group(1)!)) {
        englishTrans = transMatch.group(1)!.trim();
        consumedEnd = match.end + transMatch.end;
      }

      widgets.add(AyahCardWidget(
        arabicText: arabicContent,
        reference: ref,
        englishTranslation: englishTrans,
      ));

      lastEnd = consumedEnd;
    }

    if (lastEnd < cleanText.length) {
      final remaining = cleanText.substring(lastEnd).trim();
      if (remaining.isNotEmpty) {
        // Also check if remaining is purely a standalone Arabic paragraph
        final arabicCharCount = RegExp(r'[\u0600-\u06FF]').allMatches(remaining).length;
        final nonWhitespaceLen = remaining.replaceAll(RegExp(r'\s+'), '').length;
        if (arabicCharCount > 20 && nonWhitespaceLen > 0 && (arabicCharCount / nonWhitespaceLen) > 0.5) {
          widgets.add(AyahCardWidget(arabicText: remaining));
        } else {
          widgets.add(_buildPlainText(remaining));
        }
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
