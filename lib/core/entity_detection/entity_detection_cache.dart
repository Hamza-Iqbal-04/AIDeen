import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'entity.dart';

class CachedEntityResult {
  final List<DetectedEntity> entities;
  final bool cachedWhileStreaming;
  final int messageLengthWhenCached;
  final bool generationComplete;

  CachedEntityResult({
    required this.entities,
    required this.cachedWhileStreaming,
    required this.messageLengthWhenCached,
    required this.generationComplete,
  });
}

class EntityDetectionCache {
  // LRU or simple Map cache. Key: messageId. Value: CachedEntityResult.
  final Map<String, CachedEntityResult> _cache = {};

  EntityDetectionCache();

  List<DetectedEntity> getEntitiesForMessage(String messageId, String messageContent, String defaultCharacterName, {String? playerName, String? chatTitle, String? universe, bool isStreaming = false}) {
    final key = '$messageId|${playerName ?? "none"}';
    if (_cache.containsKey(key)) {
      return _cache[key]!.entities;
    }
    return [];
  }

  bool hasCachedEntities(String messageId, String? playerName) {
    final key = '$messageId|${playerName ?? "none"}';
    return _cache.containsKey(key);
  }

  List<DetectedEntity>? getCachedEntities(String messageId, String? playerName) {
    final key = '$messageId|${playerName ?? "none"}';
    return _cache[key]?.entities;
  }

  CachedEntityResult? getCachedResult(String messageId, String? playerName) {
    final key = '$messageId|${playerName ?? "none"}';
    return _cache[key];
  }

  void setCachedEntities(String messageId, String? playerName, List<DetectedEntity> entities, {
    required bool isGenerating,
    required int messageLength,
  }) {
    final key = '$messageId|${playerName ?? "none"}';
    _cache[key] = CachedEntityResult(
      entities: entities,
      cachedWhileStreaming: isGenerating,
      messageLengthWhenCached: messageLength,
      generationComplete: !isGenerating,
    );
  }
}

final entityDetectionCacheProvider = Provider<EntityDetectionCache>((ref) {
  return EntityDetectionCache();
});
