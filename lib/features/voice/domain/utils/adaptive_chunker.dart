import 'dart:math';

class AdaptiveChunker {
  final int minCharacters;
  final int maxCharacters;

  const AdaptiveChunker({
    this.minCharacters = 100,
    this.maxCharacters = 220,
  });

  List<String> chunkText(String text) {
    if (text.isEmpty) return [];

    // 1. Initial split by sentence boundaries.
    // Use negative lookbehinds for honorifics, abbreviations, decimals, URLs.
    // Regex logic:
    // Split on [.!?] followed by whitespace, but NOT if preceded by Mr, Mrs, Dr, etc.
    final sentenceRegex = RegExp(
      r'(?<=[.!?])\s+(?=[A-Z"”])'
      r'(?<!\b(?:Mr|Mrs|Ms|Dr|Prof|Rev|Hon|St|Sr|Jr|vs|etc|ie|eg|al)\.\s*)'
      r'(?<!\b[A-Z]\.\s*)',
    );

    List<String> sentences = _splitPreservingQuotes(text, sentenceRegex);
    
    // 2. Further split oversized sentences at natural pauses.
    List<String> boundedSentences = [];
    for (String sentence in sentences) {
      if (sentence.length <= maxCharacters) {
        boundedSentences.add(sentence);
      } else {
        boundedSentences.addAll(_splitOversized(sentence));
      }
    }

    // 3. Merge tiny chunks until minCharacters is reached.
    List<String> mergedChunks = [];
    String currentChunk = '';

    for (int i = 0; i < boundedSentences.length; i++) {
      String sentence = boundedSentences[i].trim();
      if (sentence.isEmpty) continue;

      if (currentChunk.isEmpty) {
        currentChunk = sentence;
      } else {
        // Only merge if adding it keeps us under maxCharacters or if we haven't reached minCharacters
        if (currentChunk.length < minCharacters || (currentChunk.length + 1 + sentence.length <= maxCharacters)) {
          currentChunk += ' ' + sentence;
        } else {
          mergedChunks.add(currentChunk.trim());
          currentChunk = sentence;
        }
      }
    }
    
    if (currentChunk.isNotEmpty) {
      mergedChunks.add(currentChunk.trim());
    }

    return mergedChunks;
  }

  /// Splits text using a regex, but avoids splitting inside quoted dialogue unless necessary.
  List<String> _splitPreservingQuotes(String text, RegExp splitPattern) {
    final List<String> results = [];
    bool inQuote = false;
    int lastCut = 0;

    for (int i = 0; i < text.length; i++) {
      if (text[i] == '"' || text[i] == '”' || text[i] == '“') {
        inQuote = !inQuote;
      }

      // Check if we match a split point here
      if (!inQuote) {
        final match = splitPattern.matchAsPrefix(text, i);
        if (match != null) {
          results.add(text.substring(lastCut, match.start).trim());
          lastCut = match.end;
          i = match.end - 1; // Advance
        }
      }
    }
    
    if (lastCut < text.length) {
      results.add(text.substring(lastCut).trim());
    }
    
    // Fallback: If a single quote was never closed and it resulted in 0 splits, just do normal split.
    if (results.isEmpty || (results.length == 1 && results[0] == text.trim())) {
      return text.split(splitPattern).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    
    return results.where((e) => e.isNotEmpty).toList();
  }

  List<String> _splitOversized(String sentence) {
    // Attempt to split at Semicolons, Colons, Em dashes, then Commas.
    final delimiters = [
      RegExp(r'(?<=[;:—])\s+'), // Semicolons, colons, em dashes followed by space
      RegExp(r'(?<=,)\s+'),      // Commas followed by space
    ];

    List<String> chunks = [sentence];
    
    for (final delimiter in delimiters) {
      List<String> newChunks = [];
      for (final chunk in chunks) {
        if (chunk.length <= maxCharacters) {
          newChunks.add(chunk);
        } else {
          final pieces = _splitPreservingQuotes(chunk, delimiter);
          newChunks.addAll(pieces);
        }
      }
      chunks = newChunks;
      
      // If all chunks are now within maxCharacters, we can stop splitting.
      if (chunks.every((c) => c.length <= maxCharacters)) {
        break;
      }
    }
    
    // If still oversized, we just have to hard-split (fallback), though ideally we don't.
    // For now, return what we have to prevent infinite loops and preserve words.
    List<String> finalChunks = [];
    for (final chunk in chunks) {
      if (chunk.length <= maxCharacters) {
        finalChunks.add(chunk);
      } else {
        finalChunks.addAll(_hardSplit(chunk));
      }
    }

    return finalChunks;
  }

  List<String> _hardSplit(String text) {
    // Split by spaces as a last resort, accumulating up to maxCharacters.
    final words = text.split(RegExp(r'\s+'));
    final List<String> results = [];
    String currentChunk = '';

    for (final word in words) {
      if (currentChunk.isEmpty) {
        currentChunk = word;
      } else if (currentChunk.length + 1 + word.length <= maxCharacters) {
        currentChunk += ' ' + word;
      } else {
        results.add(currentChunk.trim());
        currentChunk = word;
      }
    }
    if (currentChunk.isNotEmpty) {
      results.add(currentChunk.trim());
    }

    return results;
  }
}
