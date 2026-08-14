import 'dart:convert';
import 'package:http/http.dart' as http;
import '../character_image_provider.dart';
import '../candidate_image.dart';
import 'wikipedia_image_provider.dart';

class FandomWikiImageProvider implements CharacterImageProvider {
  final WikipediaImageProvider _fallbackProvider = WikipediaImageProvider();

  String _generateSlug(String text) {
    return text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  @override
  Future<ImageSearchResult> fetchImage({
    required String characterName,
    required String universe,
    String? mediaType,
    String? fandomWiki,
  }) async {
    final explicitWiki = fandomWiki != null && fandomWiki.trim().isNotEmpty;
    final slug = explicitWiki ? fandomWiki.trim() : _generateSlug(universe);

    if (slug.isEmpty) {
      // Cannot search Fandom without a slug, fallback immediately
      return _fallbackProvider.fetchImage(
        characterName: characterName,
        universe: universe,
        mediaType: mediaType,
      );
    }

    try {
      // Step 1: Search wiki for character page
      final searchUrl = Uri.parse(
          'https://$slug.fandom.com/api.php?action=query&list=search&srsearch=${Uri.encodeComponent(characterName)}&utf8=&format=json&srlimit=1');

      final searchResponse = await http.get(searchUrl);
      if (searchResponse.statusCode != 200) {
        throw Exception('Fandom HTTP ${searchResponse.statusCode}');
      }

      final searchData = jsonDecode(searchResponse.body);
      final searchResults = searchData['query']?['search'] as List?;

      if (searchResults == null || searchResults.isEmpty) {
        throw Exception('No Fandom search results found');
      }

      final pageTitle = searchResults.first['title'] as String;

      // Step 2: Fetch page image
      final imageUrlParams = Uri.parse(
          'https://$slug.fandom.com/api.php?action=query&titles=${Uri.encodeComponent(pageTitle)}&prop=pageimages&format=json&pithumbsize=500');

      final imageResponse = await http.get(imageUrlParams);
      if (imageResponse.statusCode != 200) {
        throw Exception('Fandom Image fetch failed (HTTP ${imageResponse.statusCode})');
      }

      final imageData = jsonDecode(imageResponse.body);
      final pages = imageData['query']?['pages'] as Map<String, dynamic>?;

      if (pages == null || pages.isEmpty) {
        throw Exception('No pages returned from Fandom');
      }

      final pageInfo = pages.values.first;
      final thumbnail = pageInfo['thumbnail']?['source'] as String?;

      if (thumbnail == null) {
        throw Exception('No thumbnail found on Fandom page');
      }

      return ImageSearchResult(
        imageProvider: 'Fandom',
        resolvedPageTitle: pageTitle,
        imageUrl: thumbnail,
        fandomWiki: slug,
      );
    } catch (e) {
      // Fandom failed. Fallback to Wikipedia.
      // We pass back the failure reason inside the Wikipedia result if we wanted,
      // but the Wikipedia result will have its own status. 
      // If Wikipedia succeeds, it doesn't matter why Fandom failed.
      // If Wikipedia fails, we can just return Wikipedia's failure.
      // However, if we want to cache the Fandom auto-slug failure, 
      // the caller needs to know it failed. 
      // Actually, if we return Wikipedia's result, the provider will be 'Wikipedia', 
      // so the caller knows Fandom failed!
      
      final fallbackResult = await _fallbackProvider.fetchImage(
        characterName: characterName,
        universe: universe,
        mediaType: mediaType,
      );

      // If we used an auto-slug and it failed, we can append a note to the failure reason
      // so the caller knows the auto-slug didn't work.
      if (!explicitWiki && fallbackResult.imageUrl == null) {
        return ImageSearchResult(
          imageProvider: 'Wikipedia',
          failureReason: 'Fandom ($slug) failed: $e. Wikipedia failed: ${fallbackResult.failureReason}',
        );
      }
      
      return fallbackResult;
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
    // Basic implementation for manual gallery
    return _fallbackProvider.searchCandidateImages(
      characterName: characterName, 
      universe: universe,
      mediaType: mediaType,
      fandomWiki: fandomWiki,
      limit: limit,
    );
  }
}
