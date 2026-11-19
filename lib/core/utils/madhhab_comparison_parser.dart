import '../../features/chat/domain/entities/madhhab_comparison.dart';

enum ContentPartType {
  text,
  comparison,
}

class ContentPart {
  final ContentPartType type;
  final String? text;
  final MadhhabComparisonData? comparisonData;

  const ContentPart.text(this.text)
      : type = ContentPartType.text,
        comparisonData = null;

  const ContentPart.comparison(this.comparisonData)
      : type = ContentPartType.comparison,
        text = null;
}

class MadhhabComparisonParser {
  static final RegExp _headerRegex = RegExp(
    r'(?:^|\n)(?:#{1,4}\s*|\*{2})((?:Consensus|Comparison|Viewpoints|Views|Positions|Rulings|Opinions|Jurisprudence)(?:\s+(?:of|across|between))?(?:\s+the)?\s+(?:Four\s+Schools|Classical\s+Schools|Schools\s+of\s+Thought|Madhhabs|Schools)[^\n*]*)\*{0,2}\n?',
    caseSensitive: false,
  );

  static final RegExp _bulletRegex = RegExp(
    r'^[ \t]*[-*•\d\.]+[ \t]+\*{0,2}(Hanafi(?:\s+School)?|Shafi[’\x27]?i(?:\s+School)?|Maliki(?:\s+School)?|Hanbali(?:\s+School)?|Shafi[’\x27]?i\s*&\s*Maliki|Threshold\s+Distance|Distance\s+Benchmark)\*{0,2}[:\-–—][ \t]*(.+)$',
    caseSensitive: false,
  );

  static final RegExp _tableRowRegex = RegExp(
    r'^[ \t]*\|[ \t]*([^|]+?)[ \t]*\|[ \t]*([^|]+?)(?:[ \t]*\|[ \t]*([^|]*?))?[ \t]*\|[ \t]*$',
  );

  static final List<String> _classicalSchoolKeywords = [
    'hanafi',
    'shafi',
    'maliki',
    'hanbali',
  ];

  /// Splits message content into text and Madhhab comparison blocks.
  static List<ContentPart> split(String text) {
    if (text.trim().isEmpty) {
      return [ContentPart.text(text)];
    }

    final List<ContentPart> result = [];

    // 1. Try Header + Bullets/Table block
    final headerMatches = _headerRegex.allMatches(text);
    if (headerMatches.isNotEmpty) {
      int lastIndex = 0;
      for (final hMatch in headerMatches) {
        if (hMatch.start > lastIndex) {
          result.add(ContentPart.text(text.substring(lastIndex, hMatch.start)));
        }

        final rawTitle = hMatch.group(1)?.trim() ?? 'Consensus of the Four Schools';
        final cleanTitle = rawTitle.replaceAll(RegExp(r'^[#*\s]+|[#*\s]+$'), '');
        final remainingText = text.substring(hMatch.end);

        final parsedBlock = _extractBlockFollowingHeader(cleanTitle, remainingText);
        if (parsedBlock != null) {
          result.add(ContentPart.comparison(parsedBlock.data));
          lastIndex = hMatch.end + parsedBlock.consumedLength;
        } else {
          // If no opinions could be parsed under header, keep as text
          result.add(ContentPart.text(text.substring(hMatch.start, hMatch.end)));
          lastIndex = hMatch.end;
        }
      }

      if (lastIndex < text.length) {
        result.add(ContentPart.text(text.substring(lastIndex)));
      }
      return _cleanAndFilter(result);
    }

    // 2. Try standalone markdown table with Madhhab columns/rows
    final tableData = _extractMarkdownTable(text);
    if (tableData != null) {
      return tableData;
    }

    // 3. Try standalone bullets without header
    final bulletData = _extractStandaloneBullets(text);
    if (bulletData != null) {
      return bulletData;
    }

    return [ContentPart.text(text)];
  }

  static _ParsedBlock? _extractBlockFollowingHeader(String title, String textAfterHeader) {
    final lines = textAfterHeader.split('\n');
    final List<MadhhabSchoolOpinion> opinions = [];

    // First check if table follows header
    if (lines.isNotEmpty && lines[0].trim().startsWith('|')) {
      final tableResult = _parseTableLines(lines);
      if (tableResult != null && tableResult.opinions.length >= 2) {
        return _ParsedBlock(
          data: MadhhabComparisonData(
            title: title.isNotEmpty ? title : 'Consensus of the Four Schools',
            opinions: tableResult.opinions,
          ),
          consumedLength: tableResult.consumedLength,
        );
      }
    }

    int consumedLength = 0;
    bool foundAny = false;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        if (!foundAny) {
          consumedLength += line.length + 1;
          continue;
        } else {
          // Empty line after finding opinions - check if next line is also a bullet
          if (i + 1 < lines.length && _bulletRegex.hasMatch(lines[i + 1].trim())) {
            consumedLength += line.length + 1;
            continue;
          } else {
            break; // End of comparison block
          }
        }
      }

      final match = _bulletRegex.firstMatch(trimmed);
      if (match != null) {
        foundAny = true;
        final rawSchool = match.group(1)!.trim();
        final rawContent = match.group(2)!.trim();
        final (ruling, verdict) = _extractRulingAndVerdict(rawContent);

        opinions.add(MadhhabSchoolOpinion(
          schoolName: _normalizeSchoolName(rawSchool),
          ruling: ruling,
          verdict: verdict,
        ));
        consumedLength += line.length + 1;
      } else {
        if (foundAny) {
          // Might be a multi-line ruling continuation
          if (!trimmed.startsWith('#') && !trimmed.startsWith('---')) {
            if (opinions.isNotEmpty) {
              final last = opinions.removeLast();
              final updatedRuling = '${last.ruling} $trimmed';
              opinions.add(MadhhabSchoolOpinion(
                schoolName: last.schoolName,
                ruling: updatedRuling,
                verdict: last.verdict,
              ));
              consumedLength += line.length + 1;
              continue;
            }
          }
          break;
        } else {
          break;
        }
      }
    }

    if (opinions.length >= 2) {
      return _ParsedBlock(
        data: MadhhabComparisonData(
          title: title.isNotEmpty ? title : 'Consensus of the Four Schools',
          opinions: opinions,
        ),
        consumedLength: consumedLength.clamp(0, textAfterHeader.length),
      );
    }

    return null;
  }

  static List<ContentPart>? _extractStandaloneBullets(String text) {
    final lines = text.split('\n');
    int startIdx = -1;
    int endIdx = -1;
    final List<MadhhabSchoolOpinion> opinions = [];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      final match = _bulletRegex.firstMatch(line);
      if (match != null) {
        if (startIdx == -1) startIdx = i;
        endIdx = i;
        final rawSchool = match.group(1)!.trim();
        final rawContent = match.group(2)!.trim();
        final (ruling, verdict) = _extractRulingAndVerdict(rawContent);

        opinions.add(MadhhabSchoolOpinion(
          schoolName: _normalizeSchoolName(rawSchool),
          ruling: ruling,
          verdict: verdict,
        ));
      } else if (startIdx != -1) {
        if (line.isEmpty && i + 1 < lines.length && _bulletRegex.hasMatch(lines[i + 1].trim())) {
          continue;
        }
        break;
      }
    }

    final classicalFound = opinions.where((o) =>
      _classicalSchoolKeywords.any((k) => o.schoolName.toLowerCase().contains(k))
    ).length;

    if (opinions.length >= 2 && classicalFound >= 2) {
      final List<ContentPart> parts = [];
      final prefix = lines.sublist(0, startIdx).join('\n');
      if (prefix.trim().isNotEmpty) {
        parts.add(ContentPart.text(prefix));
      }

      parts.add(ContentPart.comparison(MadhhabComparisonData(
        title: 'Consensus of the Four Schools',
        opinions: opinions,
      )));

      final suffix = lines.sublist(endIdx + 1).join('\n');
      if (suffix.trim().isNotEmpty) {
        parts.add(ContentPart.text(suffix));
      }
      return _cleanAndFilter(parts);
    }

    return null;
  }

  static List<ContentPart>? _extractMarkdownTable(String text) {
    final lines = text.split('\n');
    int startIdx = -1;
    int endIdx = -1;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.startsWith('|') && line.endsWith('|')) {
        if (startIdx == -1) startIdx = i;
        endIdx = i;
      } else if (startIdx != -1) {
        break;
      }
    }

    if (startIdx != -1 && (endIdx - startIdx) >= 2) {
      final tableLines = lines.sublist(startIdx, endIdx + 1);
      final tableResult = _parseTableLines(tableLines);
      if (tableResult != null && tableResult.opinions.length >= 2) {
        final List<ContentPart> parts = [];
        final prefix = lines.sublist(0, startIdx).join('\n');
        if (prefix.trim().isNotEmpty) {
          parts.add(ContentPart.text(prefix));
        }

        parts.add(ContentPart.comparison(MadhhabComparisonData(
          title: 'Consensus of the Four Schools',
          opinions: tableResult.opinions,
        )));

        final suffix = lines.sublist(endIdx + 1).join('\n');
        if (suffix.trim().isNotEmpty) {
          parts.add(ContentPart.text(suffix));
        }
        return _cleanAndFilter(parts);
      }
    }

    return null;
  }

  static _TableParseResult? _parseTableLines(List<String> lines) {
    final List<MadhhabSchoolOpinion> opinions = [];
    int consumedLength = 0;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmed = line.trim();
      if (!trimmed.startsWith('|')) break;

      consumedLength += line.length + 1;
      // Skip header and divider rows
      if (i == 0 || trimmed.contains('---') || trimmed.contains(':--')) continue;

      final match = _tableRowRegex.firstMatch(trimmed);
      if (match != null) {
        final col1 = match.group(1)?.trim() ?? '';
        final col2 = match.group(2)?.trim() ?? '';
        final col3 = match.group(3)?.trim();

        if (col1.isEmpty || col1.toLowerCase() == 'school' || col1.toLowerCase() == 'madhhab') {
          continue;
        }

        final (ruling, detectedVerdict) = _extractRulingAndVerdict(col2);
        final verdict = (col3 != null && col3.isNotEmpty) ? col3 : detectedVerdict;

        opinions.add(MadhhabSchoolOpinion(
          schoolName: _normalizeSchoolName(col1),
          ruling: ruling,
          verdict: verdict,
        ));
      }
    }

    final classicalFound = opinions.where((o) =>
      _classicalSchoolKeywords.any((k) => o.schoolName.toLowerCase().contains(k))
    ).length;

    if (opinions.length >= 2 && classicalFound >= 2) {
      return _TableParseResult(opinions: opinions, consumedLength: consumedLength);
    }
    return null;
  }

  static (String, String?) _extractRulingAndVerdict(String text) {
    // 1. Explicit (Verdict: X) or [Verdict: X]
    final verdictMatch = RegExp(
      r'[\(\[]\s*Verdict[:\s]+([^\]\)]+)[\)\]]',
      caseSensitive: false,
    ).firstMatch(text);
    if (verdictMatch != null) {
      final v = verdictMatch.group(1)!.trim();
      final cleanRuling = text.replaceRange(verdictMatch.start, verdictMatch.end, '').trim();
      return (cleanRuling, v);
    }

    // 2. Trailing tag like (Wajib), (Rukhsah), (~80 km)
    final trailingMatch = RegExp(r'[\(\[]\s*([^()\[\]\n]{2,30})\s*[\)\]]\s*$').firstMatch(text);
    if (trailingMatch != null) {
      final tag = trailingMatch.group(1)!.trim();
      final lower = tag.toLowerCase();
      const validTags = [
        'wajib', 'wājib', 'fard', 'farḍ', 'sunnah', 'rukhsah', 'rukhṣah',
        'mustahabb', 'makruh', 'makrūh', 'haram', 'ḥarām', 'emphatic',
        'dispensation', 'permissible', 'prohibited', 'valid', 'invalid',
        'recommended', 'disliked', 'obligatory',
      ];
      final isFiqhTerm = validTags.any((t) => lower == t || lower.startsWith('$t ') || lower.endsWith(' $t'));
      final isMeasurement = lower.contains('km') || lower.contains('mile') || lower.contains('burud');
      if (isFiqhTerm || isMeasurement) {
        final cleanRuling = text.substring(0, trailingMatch.start).trim();
        return (cleanRuling, tag);
      }
    }

    return (text, null);
  }

  static String _normalizeSchoolName(String raw) {
    var s = raw.replaceAll('*', '').trim();
    if (s.toLowerCase() == 'hanafi') return 'Hanafi School';
    if (s.toLowerCase() == 'maliki') return 'Maliki School';
    if (s.toLowerCase() == 'shafii' || s.toLowerCase() == "shafi'i" || s.toLowerCase() == "shafi’i") return "Shafi'i School";
    if (s.toLowerCase() == 'hanbali') return 'Hanbali School';
    return s;
  }

  static List<ContentPart> _cleanAndFilter(List<ContentPart> parts) {
    final List<ContentPart> cleaned = [];
    for (final part in parts) {
      if (part.type == ContentPartType.text) {
        if (part.text != null && part.text!.trim().isNotEmpty) {
          cleaned.add(part);
        }
      } else {
        cleaned.add(part);
      }
    }
    return cleaned;
  }
}

class _ParsedBlock {
  final MadhhabComparisonData data;
  final int consumedLength;

  _ParsedBlock({required this.data, required this.consumedLength});
}

class _TableParseResult {
  final List<MadhhabSchoolOpinion> opinions;
  final int consumedLength;

  _TableParseResult({required this.opinions, required this.consumedLength});
}
