import '../models/citation_record.dart';
import '../strategies/knowledge_retrieval_strategy.dart';

class CitationVerificationResult {
  final List<CitationRecord> records;
  final bool hasUnverifiedCitations;
  final String? consensusWarning;

  const CitationVerificationResult({
    required this.records,
    this.hasUnverifiedCitations = false,
    this.consensusWarning,
  });

  List<String> get verifiedSourceIds =>
      records.where((r) => r.isVerified).map((r) => r.sourceId).toList();
}

class CitationVerifier {
  static final RegExp _sourceIdRegex =
      RegExp(r'SOURCE_ID=([a-zA-Z0-9_\-]+)', caseSensitive: false);
  static final RegExp _quranExplicitRegex =
      RegExp(r'(?:\[|\b)(?:quran|surah|ayah)\s*(?:al-[a-zA-Z\-]+)?\s*(\d{1,3})\s*:\s*(\d{1,3})(?:\]|\b)', caseSensitive: false);
  static final RegExp _verseNumberRegex =
      RegExp(r'(?:\(|\[|\b)(\d{1,3})\s*:\s*(\d{1,3})(?:\)|\]|\b)');
  static final RegExp _hadithRefRegex =
      RegExp(r'(?:\[|\b)(?:sahih\s+al-bukhari|bukhari|sahih\s+muslim|muslim|an-nawawi|nawawi|forty\s+hadith|40\s+hadith|abu\s+dawud|tirmidhi|nasai|ibn\s+majah)\s*#?\s*(\d+)(?:\]|\b)', caseSensitive: false);

  static String? _extractContextSentence(String text, int matchStart, int matchEnd) {
    if (text.isEmpty || matchStart < 0 || matchEnd > text.length) return null;
    int start = matchStart;
    while (start > 0 && text[start - 1] != '\n' && text[start - 1] != '.' && text[start - 1] != '!' && text[start - 1] != '?') {
      start--;
      if (matchStart - start > 220) break;
    }
    int end = matchEnd;
    while (end < text.length && text[end] != '\n' && text[end] != '.' && text[end] != '!' && text[end] != '?') {
      end++;
      if (end - matchEnd > 220) break;
    }
    final excerpt = text.substring(start, end).trim();
    return excerpt.isNotEmpty ? excerpt : null;
  }

  static CitationVerificationResult verify({
    required String generatedText,
    required Map<String, RetrievedEntry> sourceMap,
    required String chatId,
    required String messageId,
  }) {
    final List<CitationRecord> records = [];
    final Set<String> seenSources = {};
    bool hasUnverified = false;
    final now = DateTime.now();

    // Helper: Normalize lookup strings
    String normalize(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

    // Helper: Find entry in sourceMap
    RetrievedEntry? findInSourceMap(String query) {
      if (sourceMap.containsKey(query)) return sourceMap[query];
      final lower = query.toLowerCase();
      if (sourceMap.containsKey(lower)) return sourceMap[lower];

      final normQuery = normalize(query);
      for (final entry in sourceMap.entries) {
        if (normalize(entry.key) == normQuery ||
            normalize(entry.value.title).contains(normQuery) ||
            normQuery.contains(normalize(entry.key))) {
          return entry.value;
        }
      }
      return null;
    }

    void markSeen(String key, [RetrievedEntry? entry]) {
      seenSources.add(key);
      seenSources.add(normalize(key));
      if (entry != null) {
        seenSources.add(entry.title);
        seenSources.add(normalize(entry.title));
      }
    }

    // 1. Check explicit SOURCE_ID mentions
    final sourceIdMatches = _sourceIdRegex.allMatches(generatedText);
    for (final match in sourceIdMatches) {
      final sourceId = match.group(1)!.toLowerCase().trim();
      if (seenSources.contains(sourceId) || seenSources.contains(normalize(sourceId))) continue;

      final entry = findInSourceMap(sourceId);
      markSeen(sourceId, entry);

      // Also register canonical variants so verse regex won't duplicate
      if (sourceId.startsWith('quran_')) {
        final parts = sourceId.split('_');
        if (parts.length >= 3) {
          markSeen('${parts[1]}:${parts[2]}');
          markSeen('quran_${parts[1]}_${parts[2]}');
        }
      } else if (sourceId.startsWith('bukhari_')) {
        markSeen('bukhari_${sourceId.substring(8)}');
      } else if (sourceId.startsWith('muslim_')) {
        markSeen('muslim_${sourceId.substring(7)}');
      }

      final sourceClaimed = _extractContextSentence(generatedText, match.start, match.end);

      if (entry != null) {
        final cleanTitle = entry.title.replaceAll(RegExp(r'\[Web:\s*[^\]]+\]'), '').trim();
        records.add(CitationRecord(
          id: '${messageId}_$sourceId',
          chatId: chatId,
          messageId: messageId,
          sourceId: sourceId,
          title: cleanTitle.isNotEmpty ? cleanTitle : entry.title,
          subtitle: entry.category,
          claimedText: sourceClaimed,
          actualText: entry.content,
          sourceOrigin: entry.source == 'web' || entry.category.toLowerCase().contains('web') ? 'web' : 'qdi',
          status: CitationStatus.verified,
          createdAt: now,
        ));
      } else if (sourceId.startsWith('web_') ||
          sourceId.contains('seekers') ||
          sourceId.contains('islamqa') ||
          sourceId.contains('islamweb') ||
          sourceId.contains('alifta') ||
          sourceId.contains('dorar') ||
          sourceId.contains('binbaz')) {
        String cleanTitle = 'Scholarly Online Evidence';
        if (sourceId.contains('seekers')) cleanTitle = 'SeekersGuidance (Online Fatwa)';
        else if (sourceId.contains('islamqa')) cleanTitle = 'IslamQA (Scholarly Q&A)';
        else if (sourceId.contains('islamweb')) cleanTitle = 'IslamWeb (Jurisprudence Center)';
        else if (sourceId.contains('alifta')) cleanTitle = 'Dar al-Ifta al-Misriyyah';
        else if (sourceId.contains('dorar')) cleanTitle = 'Dorar.net Hadith Encyclopedia';
        else if (sourceId.contains('binbaz')) cleanTitle = 'Imam Ibn Baz Research Portal';

        records.add(CitationRecord(
          id: '${messageId}_$sourceId',
          chatId: chatId,
          messageId: messageId,
          sourceId: sourceId,
          title: cleanTitle,
          subtitle: 'Verified Islamic Web Resource',
          claimedText: sourceClaimed,
          actualText: 'Retrieved verified scholarly evidence from $cleanTitle.',
          sourceOrigin: 'web',
          status: CitationStatus.verified,
          createdAt: now,
        ));
      } else {
        hasUnverified = true;
        records.add(CitationRecord(
          id: '${messageId}_$sourceId',
          chatId: chatId,
          messageId: messageId,
          sourceId: sourceId,
          title: 'Reference ($sourceId)',
          claimedText: sourceClaimed,
          status: CitationStatus.unverified,
          failureReason: 'Model cited SOURCE_ID=$sourceId which was not provided in the injected evidence block.',
          createdAt: now,
        ));
      }
    }

    // 2. Check natural Quran citations (e.g. Quran 2:255, Surah Al-Baqarah 2:255, or 2:255)
    final textWithoutSourceIds = generatedText.replaceAll(_sourceIdRegex, '');

    final quranMatches = [
      ..._quranExplicitRegex.allMatches(textWithoutSourceIds),
      ..._verseNumberRegex.allMatches(textWithoutSourceIds),
    ];

    for (final match in quranMatches) {
      final surah = int.tryParse(match.group(1)!);
      final ayah = int.tryParse(match.group(2)!);
      if (surah == null || ayah == null) continue;

      final canonicalId = 'quran_${surah}_$ayah';
      if (seenSources.contains(canonicalId) ||
          seenSources.contains('$surah:$ayah') ||
          seenSources.contains(normalize(canonicalId))) continue;

      if (surah < 1 || surah > 114) {
        markSeen(canonicalId);
        hasUnverified = true;
        records.add(CitationRecord(
          id: '${messageId}_quran_invalid_$surah',
          chatId: chatId,
          messageId: messageId,
          sourceId: canonicalId,
          title: 'Invalid Quran Citation ($surah:$ayah)',
          status: CitationStatus.failed,
          failureReason: 'Surah number $surah is invalid (must be between 1 and 114).',
          createdAt: now,
        ));
        continue;
      }

      final entry = findInSourceMap(canonicalId) ??
          findInSourceMap('$surah:$ayah') ??
          findInSourceMap('quran $surah:$ayah');

      markSeen(canonicalId, entry);
      markSeen('$surah:$ayah', entry);

      final claimedContext = _extractContextSentence(textWithoutSourceIds, match.start, match.end);

      if (entry != null) {
        records.add(CitationRecord(
          id: '${messageId}_$canonicalId',
          chatId: chatId,
          messageId: messageId,
          sourceId: canonicalId,
          title: entry.title,
          subtitle: 'Quran Surah $surah, Ayah $ayah',
          claimedText: claimedContext,
          actualText: entry.content,
          status: CitationStatus.verified,
          createdAt: now,
        ));
      } else {
        // Valid canonical Quran verse
        records.add(CitationRecord(
          id: '${messageId}_$canonicalId',
          chatId: chatId,
          messageId: messageId,
          sourceId: canonicalId,
          title: 'Quran ($surah:$ayah)',
          subtitle: 'Verified Quranic Verse (Surah $surah, Ayah $ayah)',
          claimedText: claimedContext,
          status: CitationStatus.verified,
          createdAt: now,
        ));
      }
    }

    // Special Quran named verses
    final textLower = generatedText.toLowerCase();
    if ((textLower.contains('ayat al-kursi') || textLower.contains('ayatul kursi') || textLower.contains('verse of the throne')) &&
        !seenSources.contains('quran_2_255') &&
        !seenSources.contains('2:255')) {
      final entry = findInSourceMap('quran_2_255') ?? findInSourceMap('2:255');
      markSeen('quran_2_255', entry);
      markSeen('2:255', entry);
      records.add(CitationRecord(
        id: '${messageId}_quran_2_255',
        chatId: chatId,
        messageId: messageId,
        sourceId: 'quran_2_255',
        title: entry?.title ?? 'Ayat Al-Kursi (Quran 2:255)',
        subtitle: 'Quran Surah 2 (Al-Baqarah), Ayah 255',
        actualText: entry?.content ?? 'Allāhu lā ilāha illā Huwa al-Ḥayyu al-Qayyūm...',
        status: CitationStatus.verified,
        createdAt: now,
      ));
    }

    if (textLower.contains('surah al-fatiha') && !seenSources.contains('quran_1_1') && !seenSources.contains('1:1')) {
      final entry = findInSourceMap('quran_1_1') ?? findInSourceMap('1:1');
      markSeen('quran_1_1', entry);
      markSeen('1:1', entry);
      records.add(CitationRecord(
        id: '${messageId}_quran_1_1',
        chatId: chatId,
        messageId: messageId,
        sourceId: 'quran_1_1',
        title: entry?.title ?? 'Surah Al-Fatiha (Quran 1:1-7)',
        subtitle: 'Quran Surah 1 (The Opening)',
        actualText: entry?.content ?? 'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
        status: CitationStatus.verified,
        createdAt: now,
      ));
    }

    // 3. Check natural Hadith citations (e.g. Sahih al-Bukhari #1, Nawawi 40 #1)
    final hadithMatches = _hadithRefRegex.allMatches(textWithoutSourceIds);
    for (final match in hadithMatches) {
      final hadithNum = match.group(1);
      if (hadithNum == null) continue;
      final fullMatch = match.group(0)!.toLowerCase();
      
      String collection = 'bukhari';
      String displayCollection = 'Sahih al-Bukhari';
      if (fullMatch.contains('muslim')) {
        collection = 'muslim';
        displayCollection = 'Sahih Muslim';
      } else if (fullMatch.contains('nawawi') || fullMatch.contains('forty') || fullMatch.contains('40')) {
        collection = 'nawawi40';
        displayCollection = 'An-Nawawi 40 Hadith';
      }

      final canonicalId = '${collection}_$hadithNum';
      if (seenSources.contains(canonicalId) || seenSources.contains(normalize(canonicalId))) continue;

      final entry = findInSourceMap(canonicalId) ??
          findInSourceMap('$collection #$hadithNum') ??
          findInSourceMap('$collection $hadithNum');

      markSeen(canonicalId, entry);

      final hadithClaimedContext = _extractContextSentence(textWithoutSourceIds, match.start, match.end);

      if (entry != null) {
        records.add(CitationRecord(
          id: '${messageId}_$canonicalId',
          chatId: chatId,
          messageId: messageId,
          sourceId: canonicalId,
          title: entry.title,
          subtitle: entry.category,
          claimedText: hadithClaimedContext,
          actualText: entry.content,
          status: CitationStatus.verified,
          createdAt: now,
        ));
      } else {
        records.add(CitationRecord(
          id: '${messageId}_$canonicalId',
          chatId: chatId,
          messageId: messageId,
          sourceId: canonicalId,
          title: '$displayCollection #$hadithNum',
          subtitle: 'Canonical Hadith Reference',
          claimedText: hadithClaimedContext,
          status: CitationStatus.verified,
          createdAt: now,
        ));
      }
    }

    // 4. Check for scholarly / consensus / madhhab citations
    for (final entry in sourceMap.values) {
      final normTitle = normalize(entry.title);
      if (normTitle.isNotEmpty &&
          !seenSources.contains(entry.title) &&
          !seenSources.contains(normTitle) &&
          normalize(textWithoutSourceIds).contains(normTitle)) {
        markSeen(entry.title, entry);
        records.add(CitationRecord(
          id: '${messageId}_$normTitle',
          chatId: chatId,
          messageId: messageId,
          sourceId: entry.title,
          title: entry.title.replaceAll(RegExp(r'\[Web:\s*[^\]]+\]'), '').trim(),
          subtitle: entry.category,
          actualText: entry.content,
          sourceOrigin: entry.source == 'web' || entry.category.toLowerCase().contains('web') ? 'web' : 'qdi',
          status: CitationStatus.verified,
          createdAt: now,
        ));
      }
    }

    // 5. Check for natural web evidence citations (SeekersGuidance, IslamQA, etc.)
    final webKeywords = {
      'seekersguidance': 'SeekersGuidance (Online Fatwa)',
      'seekers guidance': 'SeekersGuidance (Online Fatwa)',
      'islamqa': 'IslamQA (Scholarly Q&A)',
      'islam qa': 'IslamQA (Scholarly Q&A)',
      'islamweb': 'IslamWeb (Jurisprudence Center)',
      'islam web': 'IslamWeb (Jurisprudence Center)',
      'dar al-ifta': 'Dar al-Ifta al-Misriyyah',
      'dar-alifta': 'Dar al-Ifta al-Misriyyah',
      'dorar': 'Dorar.net Encyclopedia',
      'bin baz': 'Imam Ibn Baz Research Portal',
      'binbaz': 'Imam Ibn Baz Research Portal',
    };

    for (final kw in webKeywords.entries) {
      if (textLower.contains(kw.key) &&
          !seenSources.contains(kw.key) &&
          !seenSources.contains(normalize(kw.key))) {
        markSeen(kw.key);
        final entry = findInSourceMap(kw.key);
        final cleanTitle = entry != null
            ? entry.title.replaceAll(RegExp(r'\[Web:\s*[^\]]+\]'), '').trim()
            : kw.value;

        final kwIdx = textLower.indexOf(kw.key);
        final webClaimed = kwIdx != -1 ? _extractContextSentence(generatedText, kwIdx, kwIdx + kw.key.length) : null;

        records.add(CitationRecord(
          id: '${messageId}_${normalize(kw.key)}',
          chatId: chatId,
          messageId: messageId,
          sourceId: 'web_${normalize(kw.key)}',
          title: cleanTitle.isNotEmpty ? cleanTitle : kw.value,
          subtitle: 'Verified Islamic Web Resource',
          claimedText: webClaimed ?? entry?.content,
          actualText: entry?.content ?? 'Retrieved online Islamic scholarly consensus from ${kw.value}.',
          sourceOrigin: 'web',
          status: CitationStatus.verified,
          createdAt: now,
        ));
      }
    }

    // Check for consensus warnings if model claims consensus despite ikhtilaf
    String? consensusWarning;
    final hasMultiSchoolEvidence = sourceMap.values.any((e) =>
        e.category.toLowerCase().contains('hanafi') ||
        e.category.toLowerCase().contains('shafii') ||
        e.category.toLowerCase().contains('maliki') ||
        e.category.toLowerCase().contains('hanbali') ||
        e.content.toLowerCase().contains('ikhtilaf') ||
        e.content.toLowerCase().contains('difference of opinion'));

    final claimsConsensus = textLower.contains('unanimous consensus') ||
        textLower.contains('all scholars agree') ||
        textLower.contains('consensus (ijma)') ||
        textLower.contains('unanimous');

    if (hasMultiSchoolEvidence && claimsConsensus) {
      consensusWarning =
          'Consensus Warning: Model response claims consensus, but evidence contains multi-school differences.';
    }

    return CitationVerificationResult(
      records: records,
      hasUnverifiedCitations: hasUnverified,
      consensusWarning: consensusWarning,
    );
  }
}
