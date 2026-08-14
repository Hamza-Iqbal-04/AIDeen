import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';

class StoryKnowledgeLocalDatasource {
  final AppDatabase _db;

  StoryKnowledgeLocalDatasource(this._db);

  Future<List<StoryKnowledgeTableData>> getEntriesForChat(String chatId) {
    return (_db.select(_db.storyKnowledgeTable)
          ..where((t) => t.chatId.equals(chatId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.pinned),
            (t) => OrderingTerm.desc(t.updatedAt),
          ]))
        .get();
  }

  Future<List<StoryKnowledgeTableData>> getEntriesByCategory(String chatId, String category) {
    return (_db.select(_db.storyKnowledgeTable)
          ..where((t) => t.chatId.equals(chatId) & t.category.equals(category))
          ..orderBy([
            (t) => OrderingTerm.desc(t.pinned),
            (t) => OrderingTerm.desc(t.updatedAt),
          ]))
        .get();
  }

  Future<StoryKnowledgeTableData?> getEntryByTitle(String chatId, String category, String title) {
    return (_db.select(_db.storyKnowledgeTable)
          ..where((t) =>
              t.chatId.equals(chatId) &
              t.category.equals(category) &
              t.title.equals(title)))
        .getSingleOrNull();
  }

  Future<StoryKnowledgeTableData?> getEntryById(String id) {
    return (_db.select(_db.storyKnowledgeTable)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> upsertEntry(StoryKnowledgeTableCompanion entry) {
    return _db.into(_db.storyKnowledgeTable).insertOnConflictUpdate(entry);
  }

  Future<void> deleteEntry(String id) {
    return (_db.delete(_db.storyKnowledgeTable)
          ..where((t) => t.id.equals(id)))
        .go();
  }

  Stream<List<StoryKnowledgeTableData>> watchEntriesForChat(String chatId) {
    return (_db.select(_db.storyKnowledgeTable)
          ..where((t) => t.chatId.equals(chatId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.pinned),
            (t) => OrderingTerm.desc(t.updatedAt),
          ]))
        .watch();
  }
}
