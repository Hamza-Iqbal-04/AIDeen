import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../character_image_provider.dart';
import '../candidate_image.dart';

class WikipediaImageProvider implements CharacterImageProvider {
  @override
  Future<ImageSearchResult> fetchImage({
    required String characterName,
    required String universe,
    String? mediaType,
    String? fandomWiki,
  }) async {
    try {
      final searchQuery = universe.isNotEmpty ? '$characterName ($universe)' : characterName;
      
      // Step 1: Search Wikipedia for the page title
      final searchUrl = Uri.parse(
          'https://en.wikipedia.org/w/api.php?action=query&list=search&srsearch=${Uri.encodeComponent(searchQuery)}&utf8=&format=json&srlimit=1');
      
      final searchResponse = await http.get(searchUrl);
      if (searchResponse.statusCode != 200) {
        return ImageSearchResult(imageProvider: 'Wikipedia', failureReason: 'HTTP ${searchResponse.statusCode}');
      }
      
      final searchData = jsonDecode(searchResponse.body);
      final searchResults = searchData['query']?['search'] as List?;
      
      if (searchResults == null || searchResults.isEmpty) {
        return ImageSearchResult(imageProvider: 'Wikipedia', failureReason: 'No search results found');
      }
      
      final pageTitle = searchResults.first['title'] as String;

      // Validate Wikipedia results
      final charNameLower = characterName.toLowerCase();
      final pageTitleLower = pageTitle.toLowerCase();
      
      final parts = charNameLower.split(RegExp(r'\s+'));
      bool isValid = false;
      for (final part in parts) {
        if (pageTitleLower.contains(part)) {
          isValid = true;
          break;
        }
      }
      
      if (!isValid) {
        return ImageSearchResult(imageProvider: 'Wikipedia', failureReason: 'No portrait found. Unrelated page: $pageTitle');
      }

      // Step 2: Fetch the page image (pithumbsize determines the max width of the returned thumbnail)
      final imageUrlParams = Uri.parse(
          'https://en.wikipedia.org/w/api.php?action=query&titles=${Uri.encodeComponent(pageTitle)}&prop=pageimages&format=json&pithumbsize=500');
          
      final imageResponse = await http.get(imageUrlParams);
      if (imageResponse.statusCode != 200) {
        return ImageSearchResult(imageProvider: 'Wikipedia', resolvedPageTitle: pageTitle, failureReason: 'Image fetch failed');
      }
      
      final imageData = jsonDecode(imageResponse.body);
      final pages = imageData['query']?['pages'] as Map<String, dynamic>?;
      
      if (pages == null || pages.isEmpty) {
        return ImageSearchResult(imageProvider: 'Wikipedia', resolvedPageTitle: pageTitle, failureReason: 'No pages returned');
      }
      
      final pageInfo = pages.values.first;
      final thumbnail = pageInfo['thumbnail']?['source'] as String?;
      
      if (thumbnail == null) {
        return ImageSearchResult(imageProvider: 'Wikipedia', resolvedPageTitle: pageTitle, failureReason: 'No thumbnail found');
      }
      
      return ImageSearchResult(
        imageProvider: 'Wikipedia',
        resolvedPageTitle: pageTitle,
        imageUrl: thumbnail,
      );
    } catch (e) {
      return ImageSearchResult(imageProvider: 'Wikipedia', failureReason: 'Exception: $e');
    }
  }

  @override
  Future<List<CandidateImage>> searchCandidateImages({
    required String characterName,
    required String universe,
    String? mediaType,
    String? fandomWiki,
    int limit = 10,
  }) async {
    try {
      final searchQuery = universe.isNotEmpty ? '$characterName ($universe)' : characterName;
      
      final url = Uri.parse(
          'https://en.wikipedia.org/w/api.php?action=query&generator=search&gsrsearch=${Uri.encodeComponent(searchQuery)}&gsrlimit=$limit&prop=pageimages&piprop=original|thumbnail&pithumbsize=500&format=json');

      final response = await http.get(url);
      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final pages = data['query']?['pages'] as Map<String, dynamic>?;
      if (pages == null || pages.isEmpty) return [];

      final List<CandidateImage> results = [];
      for (final page in pages.values) {
        if (page is! Map) continue;
        final title = page['title'] as String? ?? characterName;
        final thumbnail = page['thumbnail'] as Map?;
        final original = page['original'] as Map?;

        final thumbUrl = thumbnail?['source'] as String? ?? original?['source'] as String?;
        final origUrl = original?['source'] as String? ?? thumbUrl;

        if (thumbUrl != null && origUrl != null) {
          results.add(CandidateImage(
            title: title,
            thumbnailUrl: thumbUrl,
            originalUrl: origUrl,
            source: 'Wikipedia',
          ));
        }
      }

      return results;
    } catch (e) {
      return [];
    }
  }
}
