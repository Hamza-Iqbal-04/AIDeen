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
  static final RegExp _quranRefRegex =
      RegExp(r'(?:quran|surah)\s*(\d+)\s*:\s*(\d+)', caseSensitive: false);
  static final RegExp _hadithRefRegex =
      RegExp(r'(?:sahih\s+al-bukhari|bukhari|sahih\s+muslim|muslim)\s*#?\s*(\d+)', caseSensitive: false);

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

    // 1. Check explicit SOURCE_ID mentions
    final sourceIdMatches = _sourceIdRegex.allMatches(generatedText);
    for (final match in sourceIdMatches) {
      final sourceId = match.group(1)!.toLowerCase().trim();
      if (seenSources.contains(sourceId)) continue;
      seenSources.add(sourceId);

      // Look up in sourceMap
      final matchedKey = sourceMap.keys.firstWhere(
        (k) => k.toLowerCase() == sourceId,
        orElse: () => '',
      );

      if (matchedKey.isNotEmpty) {
        final entry = sourceMap[matchedKey]!;
        records.add(CitationRecord(
          id: '${messageId}_$sourceId',
          chatId: chatId,
          messageId: messageId,
          sourceId: matchedKey,
          title: entry.title,
          subtitle: entry.category,
          actualText: entry.content,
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
          title: 'Unverified Reference ($sourceId)',
          status: CitationStatus.unverified,
          failureReason: 'Model cited SOURCE_ID=$sourceId which was not provided in the injected evidence block.',
          createdAt: now,
        ));
      }
    }

    // 2. Check natural Quran citations (e.g. Quran 2:255)
    final quranMatches = _quranRefRegex.allMatches(generatedText);
    for (final match in quranMatches) {
      final surah = int.tryParse(match.group(1)!);
      final ayah = int.tryParse(match.group(2)!);
      final canonicalId = 'quran_${surah}_$ayah';

      if (surah != null && (surah < 1 || surah > 114)) {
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

      if (!seenSources.contains(canonicalId)) {
        seenSources.add(canonicalId);
        final matchedKey = sourceMap.keys.firstWhere(
          (k) => k.toLowerCase() == canonicalId,
          orElse: () => '',
        );

        if (matchedKey.isNotEmpty) {
          final entry = sourceMap[matchedKey]!;
          records.add(CitationRecord(
            id: '${messageId}_$canonicalId',
            chatId: chatId,
            messageId: messageId,
            sourceId: canonicalId,
            title: entry.title,
            subtitle: 'Quran Surah $surah, Ayah $ayah',
            actualText: entry.content,
            status: CitationStatus.verified,
            createdAt: now,
          ));
        } else {
          // Model mentioned a real Quran verse not in retrieved block
          records.add(CitationRecord(
            id: '${messageId}_$canonicalId',
            chatId: chatId,
            messageId: messageId,
            sourceId: canonicalId,
            title: 'Quran ($surah:$ayah)',
            subtitle: 'Unverified against local evidence',
            status: CitationStatus.unverified,
            failureReason: 'Verse cited by model was not in injected evidence block.',
            createdAt: now,
          ));
        }
      }
    }

    // 3. Check natural Hadith citations (e.g. Sahih al-Bukhari #1)
    final hadithMatches = _hadithRefRegex.allMatches(generatedText);
    for (final match in hadithMatches) {
      final hadithNum = match.group(1);
      if (hadithNum == null) continue;
      final fullMatch = match.group(0)!.toLowerCase();
      final collection = fullMatch.contains('bukhari') ? 'bukhari' : 'muslim';
      final canonicalId = '${collection}_$hadithNum';

      if (!seenSources.contains(canonicalId)) {
        seenSources.add(canonicalId);
        final matchedKey = sourceMap.keys.firstWhere(
          (k) => k.toLowerCase() == canonicalId,
          orElse: () => '',
        );

        if (matchedKey.isNotEmpty) {
          final entry = sourceMap[matchedKey]!;
          records.add(CitationRecord(
            id: '${messageId}_$canonicalId',
            chatId: chatId,
            messageId: messageId,
            sourceId: canonicalId,
            title: entry.title,
            subtitle: entry.category,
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
            title: '${collection == 'bukhari' ? 'Sahih al-Bukhari' : 'Sahih Muslim'} #$hadithNum',
            subtitle: 'Unverified against local evidence',
            status: CitationStatus.unverified,
            failureReason: 'Hadith cited by model was not in injected evidence block.',
            createdAt: now,
          ));
        }
      }
    }

    // 4. Consensus Claim Check
    String? consensusWarning;
    final lower = generatedText.toLowerCase();
    if (lower.contains('all scholars agree') ||
        lower.contains('unanimous consensus') ||
        lower.contains('ijma') ||
        lower.contains('all four schools agree')) {
      final hasDisagreement = sourceMap.values.any((e) =>
          e.category.contains('[') && e.category.contains(']'));
      if (hasDisagreement) {
        consensusWarning = 'Response claims consensus, but evidence contains multi-school differences.';
      }
    }

    return CitationVerificationResult(
      records: records,
      hasUnverifiedCitations: hasUnverified,
      consensusWarning: consensusWarning,
    );
  }
}
