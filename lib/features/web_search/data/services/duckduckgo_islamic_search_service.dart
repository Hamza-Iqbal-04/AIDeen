import 'package:http/http.dart' as http;
import 'dart:developer' as developer;
import 'tavily_islamic_search_service.dart';

class DuckDuckGoIslamicSearchService {
  final http.Client _client;
  static const String _duckDuckGoHtmlEndpoint = 'https://html.duckduckgo.com/html/';

  static const List<String> defaultTrustedDomains = [
    'quran.com',
    'sunnah.com',
    'seekersguidance.org',
    'islamqa.info',
    'islamweb.net',
    'dar-alifta.org',
    'dorar.net',
    'binbaz.org.sa',
  ];

  DuckDuckGoIslamicSearchService({http.Client? client}) : _client = client ?? http.Client();

  /// Formulate domain-scoped Islamic search query for DuckDuckGo
  static String formulateDuckDuckGoQuery(String userQuery, {List<String>? includeDomains, String? targetMadhhab}) {
    final domains = (includeDomains != null && includeDomains.isNotEmpty)
        ? includeDomains
        : defaultTrustedDomains;

    final siteFilter = domains.map((d) => 'site:$d').join(' OR ');
    final cleanQuery = userQuery.trim();

    if (targetMadhhab != null && targetMadhhab != 'general') {
      return '($siteFilter) $cleanQuery $targetMadhhab fiqh ruling';
    }
    return '($siteFilter) $cleanQuery Islamic evidence';
  }

  /// Execute 100% free DuckDuckGo search without API keys
  Future<List<TavilySearchResult>> search({
    required String query,
    List<String>? includeDomains,
    String? targetMadhhab,
    int maxResults = 5,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    final fullQuery = formulateDuckDuckGoQuery(
      cleanQuery,
      includeDomains: includeDomains,
      targetMadhhab: targetMadhhab,
    );

    try {
      final response = await _client.post(
        Uri.parse(_duckDuckGoHtmlEndpoint),
        headers: {
          'User-Agent':
              'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {'q': fullQuery},
      ).timeout(timeout);

      if (response.statusCode != 200) {
        developer.log('DuckDuckGo search returned ${response.statusCode}', name: 'DuckDuckGoSearch');
        return [];
      }

      return _parseHtmlResults(response.body, maxResults);
    } catch (e) {
      developer.log('DuckDuckGo search error: $e', name: 'DuckDuckGoSearch');
      return [];
    }
  }

  /// Parses DuckDuckGo HTML results into structured Web search results
  List<TavilySearchResult> _parseHtmlResults(String html, int maxResults) {
    final List<TavilySearchResult> results = [];

    // Extract all snippets
    final snippetMatches = RegExp(
      r'<a[^>]*class="[^"]*result__snippet[^"]*"[^>]*>(.*?)<\/a>',
      dotAll: true,
      caseSensitive: false,
    ).allMatches(html).toList();

    // Extract all URLs
    final urlMatches = RegExp(
      r'<a[^>]*class="[^"]*result__url[^"]*"[^>]*href="([^"]+)"',
      caseSensitive: false,
    ).allMatches(html).toList();

    // Fallback URLs
    final fallbackUrlMatches = RegExp(
      r'href="([^"]*(?:uddg=|http)[^"]*)"',
      caseSensitive: false,
    ).allMatches(html).toList();

    for (int i = 0; i < snippetMatches.length && results.length < maxResults; i++) {
      final snippetRaw = snippetMatches[i].group(1) ?? '';
      final snippet = _stripHtmlTags(snippetRaw);
      if (snippet.isEmpty) continue;

      String url = '';
      if (i < urlMatches.length) {
        url = _cleanUrl(urlMatches[i].group(1) ?? '');
      } else if (i < fallbackUrlMatches.length) {
        url = _cleanUrl(fallbackUrlMatches[i].group(1) ?? '');
      }

      String? domain;
      try {
        if (url.isNotEmpty) {
          domain = Uri.parse(url).host.replaceFirst(RegExp(r'^www\.'), '');
        }
      } catch (_) {}

      results.add(TavilySearchResult(
        title: 'Islamic Evidence (${domain ?? 'Web'})',
        url: url.isNotEmpty ? url : 'https://duckduckgo.com',
        content: snippet,
        score: 0.85,
        domain: domain,
      ));
    }

    return results;
  }

  static String _cleanUrl(String rawUrl) {
    if (rawUrl.contains('uddg=')) {
      try {
        final uri = Uri.parse(rawUrl.startsWith('http') ? rawUrl : 'https:$rawUrl');
        final decoded = uri.queryParameters['uddg'];
        if (decoded != null) return decoded;
      } catch (_) {}
    }
    return rawUrl.startsWith('//') ? 'https:$rawUrl' : rawUrl;
  }

  static String _stripHtmlTags(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
