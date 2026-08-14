import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/content_segment.dart';
import '../utils/content_parser.dart';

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
          text: (textStr) => _buildText(textStr),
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

  Widget _buildText(String textStr) {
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
