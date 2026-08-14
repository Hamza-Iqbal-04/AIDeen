import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/chat_message.dart';
import '../../../../core/entity_detection/entity.dart';
import '../../../../core/entity_detection/entity_detection_cache.dart';
import '../../../entity_detection/domain/entities/chat_detected_entity.dart';
import '../../../entity_detection/application/chat_entity_manager_service.dart';
import '../../../entity_detection/data/repositories/chat_detected_entities_repository_impl.dart';
import '../../../model_backend/presentation/providers/model_providers.dart';
import '../../../lorebook/presentation/providers/lorebook_providers.dart';
import '../../../story_knowledge/presentation/providers/story_knowledge_providers.dart';
import '../../../../features/entity_detection/application/pipeline_diagnostics_logger.dart';
import 'chat_providers.dart';

// Module-level cache for whole-word RegExp objects.
// Compiled once per unique query string for the lifetime of the app.
final Map<String, RegExp> _wholeWordRegexCache = {};

RegExp _cachedWholeWordRegex(String query) {
  return _wholeWordRegexCache.putIfAbsent(
    query,
    () => RegExp('\\b${RegExp.escape(query)}\\b', caseSensitive: true),
  );
}

// Stop words that disqualify the first word of a multi-word name from being used
// as a first-word fallback trigger (e.g. "The Blackfish" → "The" is rejected).
const Set<String> _titleFirstWordStopWords = {
  'the', 'a', 'an', 'king', 'queen', 'prince', 'princess',
  'lord', 'lady', 'sir', 'ser', 'mr', 'mrs', 'ms', 'dr',
  'doctor', 'master', 'miss', 'commander', 'captain',
  'emperor', 'empress', 'duke', 'duchess', 'baron',
  'baroness', 'count', 'countess', 'earl'
};

/// Parameters for fetching entity images
class MessageEntityImagesParams {
  final ChatMessage message;
  final String defaultCharacterName;
  final String universe;
  final bool enableOnlineImages;
  final String? mediaType;
  final String? fandomWiki;
  final String? chatTitle;
  final String? characterId;

  MessageEntityImagesParams({
    required this.message,
    required this.defaultCharacterName,
    required this.universe,
    required this.enableOnlineImages,
    this.mediaType,
    this.fandomWiki,
    this.chatTitle,
    this.characterId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageEntityImagesParams &&
          runtimeType == other.runtimeType &&
          message.id == other.message.id &&
          message.content == other.message.content &&
          defaultCharacterName == other.defaultCharacterName &&
          universe == other.universe &&
          enableOnlineImages == other.enableOnlineImages &&
          mediaType == other.mediaType &&
          fandomWiki == other.fandomWiki &&
          chatTitle == other.chatTitle &&
          characterId == other.characterId;

  @override
  int get hashCode =>
      message.id.hashCode ^
      message.content.hashCode ^
      defaultCharacterName.hashCode ^
      universe.hashCode ^
      enableOnlineImages.hashCode ^
      mediaType.hashCode ^
      fandomWiki.hashCode ^
      chatTitle.hashCode ^
      characterId.hashCode;
}

final messageEntityImagesProvider = StreamProvider.family<List<ChatDetectedEntity>, MessageEntityImagesParams>(
  (ref, params) async* {
    final providerHash = identityHashCode(ref).toString();
    final logger = ref.read(pipelineDiagnosticsLoggerProvider);
    final isGenerating = ref.watch(isGeneratingProvider);

    logger.addLifecycleLog(ProviderLifecycleLogEntry(
      timestamp: DateTime.now(),
      providerHash: providerHash,
      messageId: params.message.id,
      event: 'Created',
    ));

    ref.onDispose(() {
      logger.addLifecycleLog(ProviderLifecycleLogEntry(
        timestamp: DateTime.now(),
        providerHash: providerHash,
        messageId: params.message.id,
        event: 'Disposed',
      ));
    });

    if (!params.enableOnlineImages || params.message.role == 'user' || params.message.role == 'system') {
      logger.addProviderLog(ProviderInvocationLogEntry(
        timestamp: DateTime.now(),
        messageId: params.message.id,
        isNewMessage: false,
        usedCacheFastPath: false,
        detectedEntities: [],
        processCalled: false,
        yieldedToUi: true,
        emptyYieldReason: 'Disabled online images or user/system message',
      ));
      yield [];
      return;
    }

    final playerName = ref.read(userNameProvider);
    final msgContent = params.message.content;

    // Fast-path: Check memory cache to bypass slow matching
    final detectionCache = ref.read(entityDetectionCacheProvider);
    final cached = detectionCache.getEntitiesForMessage(
      params.message.id,
      msgContent,
      params.defaultCharacterName,
      playerName: playerName,
      chatTitle: params.chatTitle,
      universe: params.universe,
      isStreaming: isGenerating,
    );
    
    // If the cache returned an actual cached result (not re-running fallback), we can yield it
    final isNewMessage = !detectionCache.hasCachedEntities(params.message.id, playerName);

    if (!isNewMessage) {
      final cachedResult = detectionCache.getCachedResult(params.message.id, playerName);
      final nonPlayerCached = cached.where((e) => e.role != EntityRole.player).toList();
      if (nonPlayerCached.isEmpty) {
        logger.addProviderLog(ProviderInvocationLogEntry(
          timestamp: DateTime.now(),
          messageId: params.message.id,
          isNewMessage: isNewMessage,
          usedCacheFastPath: true,
          detectionPhase: 'Cache',
          detectedEntities: [],
          processCalled: false,
          yieldedToUi: true,
          emptyYieldReason: 'Cache contained no non-player entities',
          isCacheHit: true,
          cachedWhileStreaming: cachedResult?.cachedWhileStreaming,
          messageLengthWhenCached: cachedResult?.messageLengthWhenCached,
          generationComplete: cachedResult?.generationComplete,
        ));
        yield [];
        return;
      }
      final repository = ref.watch(chatDetectedEntitiesRepositoryProvider);
      await for (final chatEntities in repository.watchEntitiesForChat(params.message.chatId)) {
        final List<ChatDetectedEntity> matching = [];
        for (final detected in nonPlayerCached) {
          for (final chatEntity in chatEntities) {
            if (chatEntity.matchesName(detected.name)) {
              if (!matching.any((m) => m.id == chatEntity.id)) {
                matching.add(chatEntity);
              }
              break;
            }
          }
        }
        logger.addProviderLog(ProviderInvocationLogEntry(
          timestamp: DateTime.now(),
          messageId: params.message.id,
          isNewMessage: isNewMessage,
          usedCacheFastPath: true,
          detectionPhase: 'Cache',
          detectedEntities: matching.map((e) => e.characterName).toList(),
          processCalled: false,
          yieldedToUi: true,
          emptyYieldReason: matching.isEmpty ? 'No DB rows matched the cached entities' : null,
          isCacheHit: true,
          cachedWhileStreaming: cachedResult?.cachedWhileStreaming,
          messageLengthWhenCached: cachedResult?.messageLengthWhenCached,
          generationComplete: cachedResult?.generationComplete,
        ));
        yield matching;
      }
      return;
    }

    // Orchestrate 4-Phase Knowledge-First Detection
    final List<DetectedEntity> finalDetectedEntities = [];
    final Set<String> matchedCanonicalNames = {};

    void addEntity(String canonicalName, EntityRole role, double confidence, EntityType type, {String source = 'Unknown'}) {
      if (!matchedCanonicalNames.contains(canonicalName)) {
        matchedCanonicalNames.add(canonicalName);
        finalDetectedEntities.add(DetectedEntity(name: canonicalName, role: role, type: type, confidence: confidence, detectionSource: source));
      }
    }

    bool isWholeWordMatch(String source, String query) {
      if (query.isEmpty) return false;
      final matches = _cachedWholeWordRegex(query).allMatches(source);
      if (matches.isEmpty) return false;
      if (!isGenerating) return true;
      for (final m in matches) {
        if (m.end < source.length) return true;
      }
      return false;
    }

    bool isGenuineCharacterName(String title) {
      if (title.isEmpty) return false;
      final lower = title.toLowerCase();
      if (lower.startsWith('exported') || 
          lower.startsWith('entry') || 
          lower.startsWith('character') || 
          lower.startsWith('lore') || 
          lower.startsWith('card')) {
        return false;
      }
      if (title.contains('_')) return false;
      if (title[0].toUpperCase() != title[0]) return false;
      return true;
    }

    bool shouldAllowFirstWordFallback(String name) {
      if (isGenerating) return false;
      final parts = name.trim().split(' ');
      if (parts.length < 2) return false;
      final first = parts.first.toLowerCase();
      if (_titleFirstWordStopWords.contains(first)) return false;
      if (first.length < 2) return false;
      return true;
    }

    final Set<String> allKnownCanonicalNames = {};

    if (playerName != null && playerName.trim().isNotEmpty) {
      allKnownCanonicalNames.add(playerName.trim());
    }

    // Source 1: Primary Character Card Identity
    if (params.defaultCharacterName.trim().isNotEmpty) {
      final cName = params.defaultCharacterName.trim();
      allKnownCanonicalNames.add(cName);
      final firstWord = cName.split(' ').first;
      if (isWholeWordMatch(msgContent, cName) || 
          (shouldAllowFirstWordFallback(cName) && isWholeWordMatch(msgContent, firstWord))) {
        addEntity(cName, EntityRole.npc, 1.0, EntityType.character, source: 'Primary Card');
      }
    }

    // Source 2: Lorebook Resolution
    // Uses Riverpod-cached FutureProviders — no SQLite query per execution.
    bool hasActiveLorebook = false;
    if (params.characterId != null) {
      final allBooks = await ref.watch(lorebooksListProvider(params.characterId).future);
      final activeBooks = allBooks.where((b) => b.enabled).toList();
      if (activeBooks.isNotEmpty) hasActiveLorebook = true;
      for (final book in activeBooks) {
        final entries = await ref.watch(loreEntriesListProvider(book.id).future);
        for (final entry in entries.where((e) => e.enabled)) {
          final canonicalName = (entry.keywords.isNotEmpty && !isGenuineCharacterName(entry.title)) 
              ? entry.keywords.first 
              : entry.title;
          allKnownCanonicalNames.add(canonicalName);
          for (final kw in entry.keywords) {
            if (kw.trim().isNotEmpty) allKnownCanonicalNames.add(kw.trim());
          }
          final firstWord = canonicalName.split(' ').first;
          
          bool matched = false;
          for (final kw in entry.keywords) {
            if (isWholeWordMatch(msgContent, kw)) {
              matched = true;
              break;
            }
          }
          if (!matched && isWholeWordMatch(msgContent, entry.title)) matched = true;
          if (!matched && shouldAllowFirstWordFallback(canonicalName) && isWholeWordMatch(msgContent, firstWord)) matched = true;
          
          if (matched) {
            addEntity(canonicalName, EntityRole.npc, 0.95, EntityType.character, source: 'Lorebook');
          }
        }
      }
    }

    // Source 3: Story Knowledge Resolution
    // Uses Riverpod-cached StreamProvider — awaits first emission to ensure knowledge is loaded.
    final skEntries = await ref.watch(storyKnowledgeEntriesProvider(params.message.chatId).future);
    for (final entry in skEntries.where((e) => e.category.toLowerCase() == 'character')) {
      final canonicalName = (entry.keywords.isNotEmpty && !isGenuineCharacterName(entry.title)) 
          ? entry.keywords.first 
          : entry.title;
      allKnownCanonicalNames.add(canonicalName);
      for (final kw in entry.keywords) {
        if (kw.trim().isNotEmpty) allKnownCanonicalNames.add(kw.trim());
      }
      final firstWord = canonicalName.split(' ').first;
      
      bool matched = false;
      for (final kw in entry.keywords) {
        if (isWholeWordMatch(msgContent, kw)) {
          matched = true;
          break;
        }
      }
      if (!matched && isWholeWordMatch(msgContent, entry.title)) matched = true;
      if (!matched && shouldAllowFirstWordFallback(canonicalName) && isWholeWordMatch(msgContent, firstWord)) matched = true;
      
      if (matched) {
        addEntity(canonicalName, EntityRole.npc, 0.90, EntityType.character, source: 'Story Knowledge');
      }
    }

    // Save final combined results to memory Cache only if generation has finished
    if (!isGenerating) {
      detectionCache.setCachedEntities(
        params.message.id, 
        playerName, 
        finalDetectedEntities,
        isGenerating: isGenerating,
        messageLength: msgContent.length,
      );
    }

    // Legacy Cleanup Strategy:
    // Any entity persisted in SQLite for this chat that does not match our deterministic sources of truth
    // is an historical false positive from legacy regex heuristics. Clean it up.
    final existingDbEntities = await ref.read(chatDetectedEntitiesRepositoryProvider).getEntitiesForChat(params.message.chatId);
    for (final dbEntity in existingDbEntities) {
      bool isKnownCanonical = false;
      for (final knownName in allKnownCanonicalNames) {
        if (dbEntity.matchesName(knownName)) {
          isKnownCanonical = true;
          break;
        }
      }
      if (!isKnownCanonical) {
        await ref.read(chatDetectedEntitiesRepositoryProvider).deleteEntity(dbEntity.id);
      }
    }

    final nonPlayerEntities = finalDetectedEntities.where((e) => e.role != EntityRole.player).toList();
    if (nonPlayerEntities.isEmpty) {
      logger.addProviderLog(ProviderInvocationLogEntry(
        timestamp: DateTime.now(),
        messageId: params.message.id,
        isNewMessage: isNewMessage,
        usedCacheFastPath: false,
        detectionPhase: 'Full Pipeline',
        detectedEntities: [],
        processCalled: false,
        yieldedToUi: true,
        emptyYieldReason: 'No non-player entities detected by full pipeline',
      ));
      yield [];
      return;
    }

    // Phase 5: Fandom Search & Async DB Sync
    final manager = ref.read(chatEntityManagerServiceProvider);
    manager.processDetectedEntitiesForMessage(
      chatId: params.message.chatId,
      messageId: params.message.id,
      entities: finalDetectedEntities, // Important: Process all to trigger Fandom download for unknown canonicals
      universe: params.universe,
      enableOnlineImages: params.enableOnlineImages,
      mediaType: params.mediaType,
      fandomWiki: params.fandomWiki,
      playerName: playerName,
    );

    // Yield DB matches to UI
    final repoWatch = ref.watch(chatDetectedEntitiesRepositoryProvider);
    
    logger.addLifecycleLog(ProviderLifecycleLogEntry(
      timestamp: DateTime.now(),
      providerHash: providerHash,
      messageId: params.message.id,
      event: 'Subscribed to DB stream',
    ));

    List<String> lastYieldedIds = [];

    try {
      await for (final chatEntities in repoWatch.watchEntitiesForChat(params.message.chatId)) {
        final List<ChatDetectedEntity> matching = [];
        for (final detected in nonPlayerEntities) {
          for (final chatEntity in chatEntities) {
            if (chatEntity.matchesName(detected.name)) {
              if (!matching.any((m) => m.id == chatEntity.id)) {
                matching.add(chatEntity);
              }
              break;
            }
          }
        }

        final currentYieldState = matching.map((e) => '${e.id}|${e.searchStatus}|${e.localImagePath}').toList();
        currentYieldState.sort();
        
        bool isDuplicate = true;
        if (lastYieldedIds.length != currentYieldState.length) {
          isDuplicate = false;
        } else {
          for (int i = 0; i < currentYieldState.length; i++) {
            if (lastYieldedIds[i] != currentYieldState[i]) {
              isDuplicate = false;
              break;
            }
          }
        }

        if (!isDuplicate) {
          lastYieldedIds = currentYieldState;
          logger.addProviderLog(ProviderInvocationLogEntry(
            timestamp: DateTime.now(),
            messageId: params.message.id,
            isNewMessage: isNewMessage,
            usedCacheFastPath: false,
            detectionPhase: 'Full Pipeline',
            detectedEntities: matching.map((e) => e.characterName).toList(),
            processCalled: true,
            yieldedToUi: true,
            emptyYieldReason: matching.isEmpty ? 'Process called, but DB stream returned no matching rows yet' : null,
          ));
          yield matching;
        } else {
          logger.addProviderLog(ProviderInvocationLogEntry(
            timestamp: DateTime.now(),
            messageId: params.message.id,
            isNewMessage: isNewMessage,
            usedCacheFastPath: false,
            detectionPhase: 'Full Pipeline (Duplicate Yield Suppressed)',
            detectedEntities: matching.map((e) => e.characterName).toList(),
            processCalled: true,
            yieldedToUi: false,
            emptyYieldReason: 'Suppressed duplicate UI yield',
          ));
        }
      }
    } finally {
      logger.addLifecycleLog(ProviderLifecycleLogEntry(
        timestamp: DateTime.now(),
        providerHash: providerHash,
        messageId: params.message.id,
        event: 'Unsubscribed from DB stream',
      ));
    }
  },
);
