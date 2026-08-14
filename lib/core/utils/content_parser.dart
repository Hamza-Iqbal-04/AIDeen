import '../models/content_segment.dart';

class ContentParser {
  // Simple cache to prevent re-parsing during widget rebuilds
  static final Map<String, List<ContentSegment>> _cache = {};
  
  // Combined RegExp for Markdown links/images and HTML images
  // Group 1: '!' (if markdown image) or empty (if markdown link)
  // Group 2: Markdown alt/link text
  // Group 3: Markdown URL
  // Group 4: HTML img src URL
  // Group 5: HTML img alt text (optional)
  static final RegExp _mediaRegex = RegExp(
    r'(!?)\[([^\]]*)\]\(([^)]+)\)|<img\s+[^>]*src=["\u0027]([^"\u0027]+)["\u0027](?:\s+[^>]*alt=["\u0027]([^"\u0027]*)["\u0027])?[^>]*>',
    caseSensitive: false,
  );

  static List<ContentSegment> parse(String text) {
    if (text.isEmpty) return [];
    if (_cache.containsKey(text)) return _cache[text]!;

    final List<ContentSegment> segments = [];
    int currentIndex = 0;

    for (final match in _mediaRegex.allMatches(text)) {
      // Add text segment before the match
      if (match.start > currentIndex) {
        segments.add(ContentSegment.text(text: text.substring(currentIndex, match.start)));
      }

      final isHtmlImg = match.group(4) != null;
      
      if (isHtmlImg) {
        final url = match.group(4)!;
        final altText = match.group(5) ?? '';
        segments.add(ContentSegment.image(url: url, altText: altText));
      } else {
        final isMdImg = match.group(1) == '!';
        final linkText = match.group(2) ?? '';
        final url = match.group(3) ?? '';

        if (isMdImg || _isImageUrl(url)) {
          segments.add(ContentSegment.image(url: url, altText: linkText));
        } else {
          segments.add(ContentSegment.link(url: url, text: linkText));
        }
      }

      currentIndex = match.end;
    }

    // Add remaining text after the last match
    if (currentIndex < text.length) {
      segments.add(ContentSegment.text(text: text.substring(currentIndex)));
    }

    // Merge consecutive text segments if any (cleanup)
    final List<ContentSegment> mergedSegments = [];
    for (final segment in segments) {
      if (mergedSegments.isNotEmpty && mergedSegments.last is TextSegment && segment is TextSegment) {
        final lastText = (mergedSegments.last as TextSegment).text;
        mergedSegments[mergedSegments.length - 1] = ContentSegment.text(text: lastText + segment.text);
      } else {
        mergedSegments.add(segment);
      }
    }

    _cache[text] = mergedSegments;
    
    // Simple cache management to prevent unbound memory growth
    if (_cache.length > 500) {
      final keysToRemove = _cache.keys.take(50).toList();
      for (final key in keysToRemove) {
        _cache.remove(key);
      }
    }

    return mergedSegments;
  }

  static bool _isImageUrl(String url) {
    final lowerUrl = url.toLowerCase();
    
    // Check common image extensions
    if (lowerUrl.endsWith('.png') ||
        lowerUrl.endsWith('.jpg') ||
        lowerUrl.endsWith('.jpeg') ||
        lowerUrl.endsWith('.gif') ||
        lowerUrl.endsWith('.webp')) {
      return true;
    }
    
    // Check common avatar/image hosting domains or paths
    if (lowerUrl.contains('characterhub.org') || 
        lowerUrl.contains('chub.ai')) {
      // If it looks like an avatar or image link on these sites
      if (lowerUrl.contains('/avatars/') || lowerUrl.contains('/images/') || lowerUrl.contains('user-content')) {
        return true;
      }
    }
    
    return false;
  }
}
