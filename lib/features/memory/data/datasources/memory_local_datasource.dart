import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';

class MemoryLocalDatasource {
  final AppDatabase _db;

  MemoryLocalDatasource(this._db);

  /// Gets all memories for a chat, pinned first then by creation time descending.
  Future<List<MemoriesTableData>> getMemoriesForChat(String chatId) {
    return (_db.select(_db.memoriesTable)
          ..where((t) => t.chatId.equals(chatId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.pinned),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .get();
  }

  /// Gets a single memory by ID.
  Future<MemoriesTableData?> getMemoryById(String id) {
    return (_db.select(_db.memoriesTable)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Inserts or updates a memory entry.
  Future<void> upsertMemory(MemoriesTableCompanion entry) {
    return _db.into(_db.memoriesTable).insertOnConflictUpdate(entry);
  }

  /// Deletes a memory by ID.
  Future<void> deleteMemory(String id) {
    return (_db.delete(_db.memoriesTable)
          ..where((t) => t.id.equals(id)))
        .go();
  }

  /// Updates only the pinned status.
  Future<void> setPinned(String id, bool pinned) {
    return (_db.update(_db.memoriesTable)
          ..where((t) => t.id.equals(id)))
        .write(MemoriesTableCompanion(
      pinned: Value(pinned),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Returns the sum of all token counts for memories of a chat.
  Future<int> getTotalTokenCount(String chatId) async {
    final memories = await getMemoriesForChat(chatId);
    return memories.fold<int>(0, (sum, m) => sum + m.tokenCount);
  }
}
