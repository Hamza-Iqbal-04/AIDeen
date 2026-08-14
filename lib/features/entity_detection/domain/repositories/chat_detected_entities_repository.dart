import '../entities/chat_detected_entity.dart';

abstract class ChatDetectedEntitiesRepository {
  /// Watches all detected entities for a specific chat session, ordered by lastSeen descending.
  Stream<List<ChatDetectedEntity>> watchEntitiesForChat(String chatId);

  /// Gets all detected entities for a specific chat session.
  Future<List<ChatDetectedEntity>> getEntitiesForChat(String chatId);

  /// Looks up an entity by name or any of its stored aliases in a specific chat session.
  Future<ChatDetectedEntity?> getEntityByNameOrAlias(String chatId, String name);

  /// Saves a new entity or updates an existing entity.
  Future<void> saveOrUpdateEntity(ChatDetectedEntity entity);

  /// Deletes an entity by ID.
  Future<void> deleteEntity(String entityId);

  /// Deletes all entities for a chat session.
  Future<void> deleteEntitiesForChat(String chatId);
}
