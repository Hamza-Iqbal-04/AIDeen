import '../../../prompt_engine/domain/strategies/knowledge_retrieval_strategy.dart';
import '../../../qdi/data/repositories/islamic_knowledge_repository.dart';
import '../../data/services/tavily_islamic_search_service.dart';

class VerifiedWebEntry {
  final RetrievedEntry entry;
  final bool hasVerifiedCanonicalAnchor;
  final String? matchedCanonicalText;

  const VerifiedWebEntry({
    required this.entry,
    required this.hasVerifiedCanonicalAnchor,
    this.matchedCanonicalText,
  });
}

class WebEvidenceVerifier {
  final IslamicKnowledgeRepository? _knowledgeRepo;

  WebEvidenceVerifier({IslamicKnowledgeRepository? knowledgeRepo})
      : _knowledgeRepo = knowledgeRepo;

  /// Validates Tavily web search results, extracts citations, and converts them to RetrievedEntry objects
  Future<List<VerifiedWebEntry>> verifyAndConvert(
    List<TavilySearchResult> webResults, {
    int maxTokensPerEntry = 300,
  }) async {
    final List<VerifiedWebEntry> verifiedEntries = [];

    for (final result in webResults) {
      final domain = result.domain ?? 'trusted-islamic-source';
      final institutionName = _formatInstitutionName(domain);
      final rawTitle = result.title.replaceAll(RegExp(r'\s+'), ' ').trim();
      final cleanTitle = rawTitle.toLowerCase().contains(institutionName.toLowerCase())
          ? rawTitle
          : '$institutionName — $rawTitle';

      // Clean and truncate snippet
      var snippet = result.content.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (snippet.length > 800) {
        snippet = '${snippet.substring(0, 800)}...';
      }

      // Check if snippet references canonical Quran or Hadith
      bool isCanonicalVerified = false;
      String? canonicalAnchor;

      if (_knowledgeRepo != null) {
        // Check for Quran pattern e.g. "Quran 2:255" or "(2:255)"
        final quranMatch = RegExp(r'(?:Quran|Surah)?\s*(\d+)\s*:\s*(\d+)', caseSensitive: false).firstMatch(snippet);
        if (quranMatch != null) {
          final surah = int.tryParse(quranMatch.group(1)!);
          final ayah = int.tryParse(quranMatch.group(2)!);
          if (surah != null && ayah != null && surah >= 1 && surah <= 114) {
            final authenticText = await _knowledgeRepo.getAyahText(surah, ayah);
            if (authenticText != null) {
              isCanonicalVerified = true;
              canonicalAnchor = authenticText;
            }
          }
        }

        // Check for Bukhari pattern e.g. "Bukhari 1"
        if (!isCanonicalVerified) {
          final bukhariMatch = RegExp(r'(?:Bukhari|Sahih al-Bukhari)\s*(?:#|Hadith)?\s*(\d+)', caseSensitive: false).firstMatch(snippet);
          if (bukhariMatch != null) {
            final num = int.tryParse(bukhariMatch.group(1)!);
            if (num != null) {
              final authenticText = await _knowledgeRepo.resolveCitation('Bukhari $num');
              if (authenticText != null) {
                isCanonicalVerified = true;
                canonicalAnchor = authenticText;
              }
            }
          }
        }
      }

      // Build structured content
      final contentBuffer = StringBuffer();
      contentBuffer.writeln('Source: ${result.url}');
      if (isCanonicalVerified && canonicalAnchor != null) {
        contentBuffer.writeln('[VERIFIED CANONICAL CITATION FOUND: $canonicalAnchor]');
      }
      contentBuffer.writeln('Extracted Scholarly Context: $snippet');

      final finalContent = contentBuffer.toString();
      final tokenCount = (finalContent.length / 3.8).ceil();

      final baseScore = (result.score * 80).clamp(50.0, 95.0).round();
      final scoreWithVerification = isCanonicalVerified ? (baseScore + 15).clamp(60, 100) : baseScore;

      final entry = RetrievedEntry(
        title: cleanTitle,
        content: finalContent,
        category: isCanonicalVerified ? 'Verified Online Scholarly Source' : 'Contemporary / Web Resource',
        source: 'web',
        score: scoreWithVerification,
        tokenCount: tokenCount,
        matchedKeyword: domain,
        matchReason: isCanonicalVerified
            ? 'Verified Web Resource with Canonical QDI Match'
            : 'Tavily Trusted Islamic Web Search ($domain)',
        baseScore: baseScore,
        specificityMultiplier: 1.0,
        passedThreshold: true,
        retrievalOrigin: 'tavily_web_search',
      );

      verifiedEntries.add(VerifiedWebEntry(
        entry: entry,
        hasVerifiedCanonicalAnchor: isCanonicalVerified,
        matchedCanonicalText: canonicalAnchor,
      ));
    }

    return verifiedEntries;
  }

  static String _formatInstitutionName(String domain) {
    final lower = domain.toLowerCase();
    if (lower.contains('seekersguidance')) return 'SeekersGuidance';
    if (lower.contains('islamqa.info') || lower.contains('islamqa')) return 'IslamQA';
    if (lower.contains('islamweb')) return 'IslamWeb';
    if (lower.contains('dar-alifta') || lower.contains('alifta')) return 'Dar al-Ifta';
    if (lower.contains('dorar')) return 'Dorar.net';
    if (lower.contains('binbaz')) return 'Imam Ibn Baz Portal';
    if (lower.contains('quran.com')) return 'Quran.com';
    if (lower.contains('sunnah.com')) return 'Sunnah.com';
    return domain.split('.').first;
  }
}
