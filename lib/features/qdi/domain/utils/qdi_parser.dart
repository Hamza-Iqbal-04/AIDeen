enum IslamicSourceType {
  quran,
  hadith,
  unknown
}

class ParsedCitation {
  final IslamicSourceType type;
  final String? collection; // 'bukhari', 'muslim' for hadith
  final int? chapterOrSurah;
  final int? verseOrHadith;
  final String? rawText;

  ParsedCitation({
    required this.type,
    this.collection,
    this.chapterOrSurah,
    this.verseOrHadith,
    this.rawText,
  });

  @override
  String toString() {
    return 'ParsedCitation(type: $type, collection: $collection, chapterOrSurah: $chapterOrSurah, verseOrHadith: $verseOrHadith)';
  }
}

class QDIParser {
  /// Parses standard Islamic citations from raw text.
  /// Examples:
  /// - "Quran 2:255" -> type: quran, chapterOrSurah: 2, verseOrHadith: 255
  /// - "Sahih al-Bukhari 1" -> type: hadith, collection: bukhari, verseOrHadith: 1
  /// - "Muslim, Book 1, Hadith 2" -> type: hadith, collection: muslim, chapterOrSurah: 1, verseOrHadith: 2
  static ParsedCitation parseCitation(String text) {
    final lowerText = text.toLowerCase().trim();

    // 1. Check for Quran
    if (lowerText.contains('quran') || lowerText.contains('surah') || RegExp(r'\b\d{1,3}\s*:\s*\d{1,3}\b').hasMatch(lowerText)) {
      // Regex for "Quran 2:255", "quran_2_255", or "2:255"
      final colonMatch = RegExp(r'(\d{1,3})\s*[:_]\s*(\d{1,3})').firstMatch(lowerText);
      if (colonMatch != null) {
        return ParsedCitation(
          type: IslamicSourceType.quran,
          chapterOrSurah: int.tryParse(colonMatch.group(1)!),
          verseOrHadith: int.tryParse(colonMatch.group(2)!),
          rawText: text,
        );
      }
      
      return ParsedCitation(type: IslamicSourceType.quran, rawText: text);
    }

    // 2. Check for Hadith
    if (lowerText.contains('bukhari') || lowerText.contains('muslim') || lowerText.contains('nawawi') || lowerText.contains('hadith')) {
      String? collection;
      if (lowerText.contains('bukhari')) collection = 'bukhari';
      if (lowerText.contains('muslim')) collection = 'muslim';
      if (lowerText.contains('nawawi') || lowerText.contains('forty') || lowerText.contains('40')) collection = 'nawawi40';

      // Look for numbers
      final numbers = RegExp(r'\d+').allMatches(lowerText).map((m) => int.parse(m.group(0)!)).toList();

      if (numbers.length >= 2) {
        // e.g. Book 1, Hadith 2
        return ParsedCitation(
          type: IslamicSourceType.hadith,
          collection: collection,
          chapterOrSurah: numbers[0],
          verseOrHadith: numbers[1],
          rawText: text,
        );
      } else if (numbers.isNotEmpty) {
        // e.g. Bukhari 1
        return ParsedCitation(
          type: IslamicSourceType.hadith,
          collection: collection,
          verseOrHadith: numbers[0],
          rawText: text,
        );
      }

      return ParsedCitation(
        type: IslamicSourceType.hadith,
        collection: collection,
        rawText: text,
      );
    }

    return ParsedCitation(type: IslamicSourceType.unknown, rawText: text);
  }
}
