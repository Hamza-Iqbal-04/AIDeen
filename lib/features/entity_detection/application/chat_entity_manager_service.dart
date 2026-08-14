import 'dart:io';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../../core/entity_detection/entity.dart';
import '../../../../core/image_search/candidate_image.dart';
import '../../../../core/image_search/character_image_provider.dart';
import '../domain/entities/chat_detected_entity.dart';
import '../domain/repositories/chat_detected_entities_repository.dart';
import '../data/repositories/chat_detected_entities_repository_impl.dart';
import 'pipeline_diagnostics_logger.dart';

class ChatEntityManagerService {
  final ChatDetectedEntitiesRepository _repository;
  final CharacterImageProvider _imageProvider;
  final PipelineDiagnosticsLogger _logger;

  final Set<String> _processedMessages = {};

  ChatEntityManagerService(this._repository, this._imageProvider, this._logger);

  /// Processes entities detected in a message, syncing them with the chat-scoped database
  /// and initiating online image search if needed.
  Future<void> processDetectedEntitiesForMessage({
    required String chatId,
    required String messageId,
    required List<DetectedEntity> entities,
    required String universe,
    required bool enableOnlineImages,
    String? mediaType,
    String? fandomWiki,
    String? playerName,
  }) async {
    final nonPlayer = entities.where((e) => e.role != EntityRole.player);
    final now = DateTime.now().millisecondsSinceEpoch;
    final normalizedPlayerName = playerName?.trim().toLowerCase();

    final isNewMessageProcess = !_processedMessages.contains(messageId);
    if (isNewMessageProcess) {
      _processedMessages.add(messageId);
      if (_processedMessages.length > 1000) {
        _processedMessages.clear();
      }
    }

    for (final entity in nonPlayer) {
      final name = entity.name.trim();
      if (name.isEmpty) continue;
      
      // Phase 4: Double explicit guard against player name slipping through
      if (normalizedPlayerName != null && name.toLowerCase() == normalizedPlayerName) {
        continue;
      }

      final existing = await _repository.getEntityByNameOrAlias(chatId, name);
      if (existing != null) {
        var updated = existing;
        if (isNewMessageProcess) {
          updated = existing.copyWith(
            lastSeen: max(existing.lastSeen, now),
          );
          await _repository.saveOrUpdateEntity(updated);
        }

        // Check if we need to retry fetching image
        if (!existing.isLocked &&
            enableOnlineImages &&
          (existing.localImagePath == null || existing.localImagePath!.isEmpty)) {
          
          if (isNewMessageProcess && existing.searchStatus != 'loading') {
            final retrying = updated.copyWith(searchStatus: 'loading', lastSearchTime: now);
            await _repository.saveOrUpdateEntity(retrying);
            _fetchAndSaveImage(retrying, universe, mediaType, fandomWiki, entity.detectionSource);
          } else {
            _logger.addLog(PipelineLogEntry(
              timestamp: DateTime.now(),
              characterName: existing.characterName,
              detectionSource: entity.detectionSource,
              universe: universe,
              dbSearchStatus: updated.searchStatus,
              dbLocalImagePath: updated.localImagePath,
              fileExists: updated.localImageFile != null,
              uiState: updated.localImageFile != null ? 'Portrait' : 'Placeholder',
            ));
          }
        } else {
          _logger.addLog(PipelineLogEntry(
            timestamp: DateTime.now(),
            characterName: existing.characterName,
            detectionSource: entity.detectionSource,
            universe: universe,
            dbSearchStatus: updated.searchStatus,
            dbLocalImagePath: updated.localImagePath,
            fileExists: updated.localImageFile != null,
            uiState: updated.localImageFile != null ? 'Portrait' : 'Placeholder',
          ));
        }
      } else {
        final normalized = name.toLowerCase();
        final newEntity = ChatDetectedEntity(
          id: '$chatId|_|$normalized',
          chatId: chatId,
          characterName: name,
          normalizedName: normalized,
          universe: universe,
          firstSeen: now,
          lastSeen: now,
          searchStatus: enableOnlineImages ? 'loading' : 'none',
        );
        await _repository.saveOrUpdateEntity(newEntity);

        if (enableOnlineImages) {
          _fetchAndSaveImage(newEntity, universe, mediaType, fandomWiki, entity.detectionSource);
        } else {
          _logger.addLog(PipelineLogEntry(
            timestamp: DateTime.now(),
            characterName: newEntity.characterName,
            detectionSource: entity.detectionSource,
            universe: universe,
            dbSearchStatus: newEntity.searchStatus,
            uiState: 'Placeholder',
          ));
        }
      }
    }
  }

  Future<void> _fetchAndSaveImage(ChatDetectedEntity entity, String universe, String? mediaType, String? fandomWiki, String detectionSource) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    try {
      final result = await _imageProvider.fetchImage(
        characterName: entity.characterName,
        universe: universe,
        mediaType: mediaType,
        fandomWiki: fandomWiki,
      );
      
      final url = result.imageUrl;

      if (url != null && url.isNotEmpty) {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          final dir = await getApplicationDocumentsDirectory();
          final cacheDir = Directory(p.join(dir.path, 'character_images'));
          if (!await cacheDir.exists()) {
            await cacheDir.create(recursive: true);
          }

          final safeName = '${entity.id}_$now'.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
          String ext = '.jpg';
          if (url.toLowerCase().endsWith('.png')) {
            ext = '.png';
          } else if (url.toLowerCase().endsWith('.webp')) {
            ext = '.webp';
          }

          final filePath = p.join(cacheDir.path, '$safeName$ext');
          final file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);

          final updated = entity.copyWith(
            localImagePath: filePath,
            currentImageUrl: url,
            imageSource: result.imageProvider,
            searchStatus: 'ready',
            lastSearchTime: now,
            mediaType: mediaType,
            fandomWiki: result.fandomWiki ?? fandomWiki,
            resolvedPageTitle: result.resolvedPageTitle,
            imageProvider: result.imageProvider,
            imageUrl: url,
            failureReason: result.failureReason, // Could be partial failure info
          );
          await _repository.saveOrUpdateEntity(updated);
          
          _logger.addLog(PipelineLogEntry(
            timestamp: DateTime.now(),
            characterName: updated.characterName,
            detectionSource: detectionSource,
            universe: universe,
            fandomRequestUrl: result.resolvedPageTitle ?? 'resolved from search',
            httpStatus: 200,
            imageUrlReturned: url,
            filePathWritten: filePath,
            fileExists: File(filePath).existsSync(),
            dbLocalImagePath: updated.localImagePath,
            dbSearchStatus: updated.searchStatus,
            uiState: File(filePath).existsSync() ? 'Portrait' : 'Placeholder',
          ));
          return;
        } else {
          // HTTP failed for image download
          final updated = entity.copyWith(
            searchStatus: 'unavailable',
            lastSearchTime: now,
            mediaType: mediaType,
            fandomWiki: result.fandomWiki ?? fandomWiki,
            imageProvider: result.imageProvider,
            failureReason: 'HTTP ${response.statusCode} downloading image',
          );
          await _repository.saveOrUpdateEntity(updated);

          _logger.addLog(PipelineLogEntry(
            timestamp: DateTime.now(),
            characterName: updated.characterName,
            detectionSource: detectionSource,
            universe: universe,
            fandomRequestUrl: result.resolvedPageTitle ?? 'resolved from search',
            httpStatus: response.statusCode,
            imageUrlReturned: url,
            dbLocalImagePath: updated.localImagePath,
            dbSearchStatus: updated.searchStatus,
            uiState: 'Placeholder',
          ));
          return;
        }
      }

      // No URL returned (Provider failed)
      final updated = entity.copyWith(
        searchStatus: 'unavailable',
        lastSearchTime: now,
        mediaType: mediaType,
        fandomWiki: result.fandomWiki ?? fandomWiki,
        imageProvider: result.imageProvider,
        failureReason: result.failureReason ?? 'No image URL returned',
      );
      await _repository.saveOrUpdateEntity(updated);

      _logger.addLog(PipelineLogEntry(
        timestamp: DateTime.now(),
        characterName: updated.characterName,
        detectionSource: detectionSource,
        universe: universe,
        fandomRequestUrl: result.resolvedPageTitle ?? 'resolved from search',
        imageUrlReturned: 'none',
        dbLocalImagePath: updated.localImagePath,
        dbSearchStatus: updated.searchStatus,
        uiState: 'Placeholder',
      ));

    } catch (e) {
      final updated = entity.copyWith(
        searchStatus: 'unavailable',
        lastSearchTime: now,
        mediaType: mediaType,
        fandomWiki: fandomWiki,
        failureReason: 'Exception: $e',
      );
      await _repository.saveOrUpdateEntity(updated);

      _logger.addLog(PipelineLogEntry(
        timestamp: DateTime.now(),
        characterName: updated.characterName,
        detectionSource: detectionSource,
        universe: universe,
        dbSearchStatus: updated.searchStatus,
        uiState: 'Placeholder',
      ));
    }
  }

  /// Searches online for candidate alternative portraits.
  Future<List<CandidateImage>> searchAlternativeImages(ChatDetectedEntity entity) {
    return _imageProvider.searchCandidateImages(
      characterName: entity.characterName,
      universe: entity.universe ?? '',
      mediaType: entity.mediaType,
      fandomWiki: entity.fandomWiki,
      limit: 15,
    );
  }

  /// Applies a selected online candidate image to the character and locks it.
  Future<void> applyManualImage(ChatDetectedEntity entity, CandidateImage candidate) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    try {
      final response = await http.get(Uri.parse(candidate.originalUrl));
      if (response.statusCode == 200) {
        final dir = await getApplicationDocumentsDirectory();
        final cacheDir = Directory(p.join(dir.path, 'character_images'));
        if (!await cacheDir.exists()) {
          await cacheDir.create(recursive: true);
        }

        final safeName = '${entity.id}_manual_$now'.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
        String ext = '.jpg';
        if (candidate.originalUrl.toLowerCase().endsWith('.png')) {
          ext = '.png';
        } else if (candidate.originalUrl.toLowerCase().endsWith('.webp')) {
          ext = '.webp';
        }

        final filePath = p.join(cacheDir.path, '$safeName$ext');
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        // Clean up old local file if different
        if (entity.localImagePath != null && entity.localImagePath != filePath) {
          final oldFile = File(entity.localImagePath!);
          if (oldFile.existsSync()) {
            try { oldFile.deleteSync(); } catch (_) {}
          }
        }

        final updated = entity.copyWith(
          localImagePath: filePath,
          currentImageUrl: candidate.originalUrl,
          imageSource: candidate.source,
          isLocked: true,
          searchStatus: 'success',
          lastSearchTime: now,
        );
        await _repository.saveOrUpdateEntity(updated);
      }
    } catch (e) {
      // Ignore
    }
  }

  /// Applies a selected gallery image file from local device to the character and locks it.
  Future<void> applyGalleryImage(ChatDetectedEntity entity, File galleryFile) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    try {
      if (!galleryFile.existsSync()) return;
      final dir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory(p.join(dir.path, 'character_images'));
      if (!await cacheDir.exists()) {
        await cacheDir.create(recursive: true);
      }

      final safeName = '${entity.id}_gallery_$now'.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
      final ext = p.extension(galleryFile.path).isNotEmpty ? p.extension(galleryFile.path) : '.jpg';
      final filePath = p.join(cacheDir.path, '$safeName$ext');
      final newFile = await galleryFile.copy(filePath);

      // Clean up old local file if different
      if (entity.localImagePath != null && entity.localImagePath != filePath) {
        final oldFile = File(entity.localImagePath!);
        if (oldFile.existsSync()) {
          try { oldFile.deleteSync(); } catch (_) {}
        }
      }

      final updated = entity.copyWith(
        localImagePath: newFile.path,
        currentImageUrl: null,
        imageSource: 'Gallery',
        isLocked: true,
          searchStatus: 'ready',
        lastSearchTime: now,
      );
      await _repository.saveOrUpdateEntity(updated);
    } catch (e) {
      // Ignore
    }
  }

  /// Removes current cached image and resets image fields.
  Future<void> removeImage(ChatDetectedEntity entity) async {
    if (entity.localImagePath != null) {
      final oldFile = File(entity.localImagePath!);
      if (oldFile.existsSync()) {
        try { oldFile.deleteSync(); } catch (_) {}
      }
    }

    final updated = entity.copyWith(
      localImagePath: null,
      currentImageUrl: null,
      imageSource: null,
      searchStatus: 'none',
    );
    await _repository.saveOrUpdateEntity(updated);
  }

  /// Toggles portrait lock state.
  Future<void> toggleLock(ChatDetectedEntity entity) async {
    final updated = entity.copyWith(isLocked: !entity.isLocked);
    await _repository.saveOrUpdateEntity(updated);
  }

  /// Adds a manual alias to the character.
  Future<void> addAlias(ChatDetectedEntity entity, String alias) async {
    final clean = alias.trim();
    if (clean.isEmpty) return;
    if (clean.toLowerCase() == entity.normalizedName) return;
    if (entity.aliases.any((a) => a.toLowerCase() == clean.toLowerCase())) return;

    final newAliases = [...entity.aliases, clean];
    final updated = entity.copyWith(aliases: newAliases);
    await _repository.saveOrUpdateEntity(updated);
  }

  /// Removes an alias from the character.
  Future<void> removeAlias(ChatDetectedEntity entity, String alias) async {
    final clean = alias.trim().toLowerCase();
    final newAliases = entity.aliases.where((a) => a.toLowerCase() != clean).toList();
    final updated = entity.copyWith(aliases: newAliases);
    await _repository.saveOrUpdateEntity(updated);
  }

  /// Merges [source] character into [target] character.
  Future<void> mergeCharacters(ChatDetectedEntity target, ChatDetectedEntity source) async {
    if (target.id == source.id) return;

    // Collect all aliases from source (including its characterName)
    final candidateAliases = [source.characterName, ...source.aliases];
    final mergedAliases = [...target.aliases];

    for (final ca in candidateAliases) {
      if (ca.trim().toLowerCase() != target.normalizedName &&
          !mergedAliases.any((a) => a.trim().toLowerCase() == ca.trim().toLowerCase())) {
        mergedAliases.add(ca.trim());
      }
    }

    String? bestPath = target.localImagePath;
    String? bestUrl = target.currentImageUrl;
    String? bestSource = target.imageSource;
    bool bestLocked = target.isLocked;
    bool adoptedSourceImage = false;

    if ((bestPath == null || bestPath.isEmpty) && source.localImagePath != null && source.localImagePath!.isNotEmpty) {
      bestPath = source.localImagePath;
      bestUrl = source.currentImageUrl;
      bestSource = source.imageSource;
      bestLocked = source.isLocked;
      adoptedSourceImage = true;
    }

    final merged = target.copyWith(
      aliases: mergedAliases,
      localImagePath: bestPath,
      currentImageUrl: bestUrl,
      imageSource: bestSource,
      isLocked: bestLocked,
      firstSeen: min(target.firstSeen, source.firstSeen),
      lastSeen: max(target.lastSeen, source.lastSeen),
    );

    await _repository.saveOrUpdateEntity(merged);

    // If we didn't adopt source's image file, delete it from disk
    if (!adoptedSourceImage && source.localImagePath != null) {
      final oldFile = File(source.localImagePath!);
      if (oldFile.existsSync()) {
        try { oldFile.deleteSync(); } catch (_) {}
      }
    }

    await _repository.deleteEntity(source.id);
  }

  /// Deletes a detected character completely from the session.
  Future<void> deleteCharacter(ChatDetectedEntity entity) async {
    if (entity.localImagePath != null) {
      final oldFile = File(entity.localImagePath!);
      if (oldFile.existsSync()) {
        try { oldFile.deleteSync(); } catch (_) {}
      }
    }
    await _repository.deleteEntity(entity.id);
  }

  Future<void> retryImageSearch(ChatDetectedEntity entity) async {
    if (entity.searchStatus == 'loading') return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final updated = entity.copyWith(
      searchStatus: 'loading',
      lastSearchTime: now,
    );
    await _repository.saveOrUpdateEntity(updated);
    _fetchAndSaveImage(updated, entity.universe ?? '', entity.mediaType, entity.fandomWiki, 'Manual Retry');
  }

  Future<void> removeDetectedEntity(String entityId) async {
    await _repository.deleteEntity(entityId);
  }
}

final chatEntityManagerServiceProvider = Provider<ChatEntityManagerService>((ref) {
  final repo = ref.watch(chatDetectedEntitiesRepositoryProvider);
  final provider = ref.watch(characterImageProviderService);
  final logger = ref.watch(pipelineDiagnosticsLoggerProvider);
  return ChatEntityManagerService(repo, provider, logger);
});
