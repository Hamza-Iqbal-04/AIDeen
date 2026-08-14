import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'candidate_image.dart';
import 'providers/fandom_image_provider.dart';

class ImageSearchResult {
  final String? imageUrl;
  final String? resolvedPageTitle;
  final String imageProvider;
  final String? failureReason;
  final String? fandomWiki; // The actual slug used

  ImageSearchResult({
    this.imageUrl,
    this.resolvedPageTitle,
    required this.imageProvider,
    this.failureReason,
    this.fandomWiki,
  });
}

abstract class CharacterImageProvider {
  /// Fetches an image for the given character.
  Future<ImageSearchResult> fetchImage({
    required String characterName,
    required String universe,
    String? mediaType,
    String? fandomWiki,
  });

  /// Searches for up to [limit] candidate images.
  Future<List<CandidateImage>> searchCandidateImages({
    required String characterName,
    required String universe,
    String? mediaType,
    String? fandomWiki,
    int limit = 10,
  });
}

// Global router for image search
final characterImageProviderService = Provider<CharacterImageProvider>((ref) {
  return FandomWikiImageProvider();
});
