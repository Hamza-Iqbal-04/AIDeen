import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:developer' as developer;

class TavilySearchResult {
  final String title;
  final String url;
  final String content;
  final double score;
  final String? domain;

  const TavilySearchResult({
    required this.title,
    required this.url,
    required this.content,
    required this.score,
    this.domain,
  });

  factory TavilySearchResult.fromJson(Map<String, dynamic> json) {
    final urlStr = json['url'] as String? ?? '';
    String? domain;
    try {
      if (urlStr.isNotEmpty) {
        domain = Uri.parse(urlStr).host.replaceFirst(RegExp(r'^www\.'), '');
      }
    } catch (_) {}

    return TavilySearchResult(
      title: json['title'] as String? ?? 'Islamic Web Resource',
      url: urlStr,
      content: json['content'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      domain: domain,
    );
  }
}

class TavilyIslamicSearchService {
  final http.Client _client;
  static const String _tavilyEndpoint = 'https://api.tavily.com/search';

  static const List<String> defaultTrustedDomains = [
    'quran.com',
    'sunnah.com',
    'seekersguidance.org',
    'islamqa.info',
    'islamweb.net',
    'dar-alifta.org',
    'dorar.net',
    'shamela.ws',
    'binbaz.org.sa',
  ];

  TavilyIslamicSearchService({http.Client? client}) : _client = client ?? http.Client();

  /// Formulate an optimized Islamic query with canonical contextual signals
  static String formulateIslamicQuery(String userQuery, {String? targetMadhhab}) {
    final clean = userQuery.trim();
    if (targetMadhhab != null && targetMadhhab != 'general') {
      return '$clean Islamic ruling $targetMadhhab fiqh';
    }
    return '$clean Islamic ruling Quran Sunnah';
  }

  /// Perform domain-restricted, verified Islamic web search via Tavily API
  Future<List<TavilySearchResult>> search({
    required String apiKey,
    required String query,
    List<String>? includeDomains,
    String searchDepth = 'advanced',
    int maxResults = 5,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    if (apiKey.trim().isEmpty) {
      developer.log('Tavily search skipped: Empty API key', name: 'TavilySearch');
      return [];
    }

    final domains = (includeDomains != null && includeDomains.isNotEmpty)
        ? includeDomains
        : defaultTrustedDomains;

    final requestBody = {
      'api_key': apiKey.trim(),
      'query': query,
      'search_depth': searchDepth,
      'include_domains': domains,
      'max_results': maxResults,
      'include_answer': false,
    };

    try {
      final response = await _client
          .post(
            Uri.parse(_tavilyEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(requestBody),
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final resultsList = data['results'] as List<dynamic>? ?? [];

        return resultsList
            .map((item) => TavilySearchResult.fromJson(item as Map<String, dynamic>))
            .where((res) => res.content.trim().isNotEmpty)
            .toList();
      } else {
        developer.log('Tavily API responded with status ${response.statusCode}: ${response.body}', name: 'TavilySearch');
        return [];
      }
    } catch (e, st) {
      developer.log('Tavily search failed or timed out: $e', error: e, stackTrace: st, name: 'TavilySearch');
      return [];
    }
  }
}
