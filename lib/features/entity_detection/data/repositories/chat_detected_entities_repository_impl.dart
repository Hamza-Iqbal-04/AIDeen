import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../domain/entities/chat_detected_entity.dart';
import '../../domain/repositories/chat_detected_entities_repository.dart';

class ChatDetectedEntitiesRepositoryImpl implements ChatDetectedEntitiesRepository {
  final AppDatabase _db;

  ChatDetectedEntitiesRepositoryImpl(this._db);

  ChatDetectedEntity _toDomain(ChatDetectedEntitiesTableData data) {
    return ChatDetectedEntity(
      id: data.id,
      chatId: data.chatId,
      characterName: data.characterName,
      normalizedName: data.normalizedName,
      universe: data.universe,
      currentImageUrl: data.currentImageUrl,
      localImagePath: data.localImagePath,
      imageSource: data.imageSource,
      firstSeen: data.firstSeen,
      lastSeen: data.lastSeen,
      isLocked: data.isLocked,
      searchStatus: data.searchStatus,
      lastSearchTime: data.lastSearchTime,
      mediaType: data.mediaType,
      fandomWiki: data.fandomWiki,
      detectedName: data.detectedName,
      resolvedPageTitle: data.resolvedPageTitle,
      imageProvider: data.imageProvider,
      imageUrl: data.imageUrl,
      failureReason: data.failureReason,
      aliases: ChatDetectedEntity.parseAliases(data.aliasesJson),
      extensions: ChatDetectedEntity.parseExtensions(data.extensionsJson),
    );
  }

  ChatDetectedEntitiesTableCompanion _toCompanion(ChatDetectedEntity entity) {
    return ChatDetectedEntitiesTableCompanion(
      id: drift.Value(entity.id),
      chatId: drift.Value(entity.chatId),
      characterName: drift.Value(entity.characterName),
      normalizedName: drift.Value(entity.normalizedName),
      universe: drift.Value(entity.universe),
      currentImageUrl: drift.Value(entity.currentImageUrl),
      localImagePath: drift.Value(entity.localImagePath),
      imageSource: drift.Value(entity.imageSource),
      firstSeen: drift.Value(entity.firstSeen),
      lastSeen: drift.Value(entity.lastSeen),
      isLocked: drift.Value(entity.isLocked),
      searchStatus: drift.Value(entity.searchStatus),
      lastSearchTime: drift.Value(entity.lastSearchTime),
      mediaType: drift.Value(entity.mediaType),
      fandomWiki: drift.Value(entity.fandomWiki),
      detectedName: drift.Value(entity.detectedName),
      resolvedPageTitle: drift.Value(entity.resolvedPageTitle),
      imageProvider: drift.Value(entity.imageProvider),
      imageUrl: drift.Value(entity.imageUrl),
      failureReason: drift.Value(entity.failureReason),
      aliasesJson: drift.Value(jsonEncode(entity.aliases)),
      extensionsJson: drift.Value(jsonEncode(entity.extensions)),
    );
  }

  @override
  Stream<List<ChatDetectedEntity>> watchEntitiesForChat(String chatId) {
    return (_db.select(_db.chatDetectedEntitiesTable)
          ..where((t) => t.chatId.equals(chatId))
          ..orderBy([(t) => drift.OrderingTerm.desc(t.lastSeen)]))
        .watch()
        .map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<List<ChatDetectedEntity>> getEntitiesForChat(String chatId) async {
    final rows = await (_db.select(_db.chatDetectedEntitiesTable)
          ..where((t) => t.chatId.equals(chatId))
          ..orderBy([(t) => drift.OrderingTerm.desc(t.lastSeen)]))
        .get();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<ChatDetectedEntity?> getEntityByNameOrAlias(String chatId, String name) async {
    final all = await getEntitiesForChat(chatId);
    for (final entity in all) {
      if (entity.matchesName(name)) return entity;
    }
    return null;
  }

  @override
  Future<void> saveOrUpdateEntity(ChatDetectedEntity entity) async {
    await _db.into(_db.chatDetectedEntitiesTable).insertOnConflictUpdate(_toCompanion(entity));
  }

  @override
  Future<void> deleteEntity(String entityId) async {
    await (_db.delete(_db.chatDetectedEntitiesTable)..where((t) => t.id.equals(entityId))).go();
  }

  @override
  Future<void> deleteEntitiesForChat(String chatId) async {
    await (_db.delete(_db.chatDetectedEntitiesTable)..where((t) => t.chatId.equals(chatId))).go();
  }
}

final chatDetectedEntitiesRepositoryProvider = Provider<ChatDetectedEntitiesRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ChatDetectedEntitiesRepositoryImpl(db);
});
