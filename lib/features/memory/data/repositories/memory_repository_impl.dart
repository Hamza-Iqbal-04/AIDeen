import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';
import '../../domain/entities/memory_entry.dart';
import '../../domain/repositories/memory_repository.dart';
import '../datasources/memory_local_datasource.dart';

class MemoryRepositoryImpl implements MemoryRepository {
  final MemoryLocalDatasource _datasource;

  MemoryRepositoryImpl({required MemoryLocalDatasource datasource})
      : _datasource = datasource;

  @override
  Future<List<MemoryEntry>> getMemories(String chatId) async {
    final rows = await _datasource.getMemoriesForChat(chatId);
    return rows.map(_mapToEntity).toList();
  }

  @override
  Future<MemoryEntry?> getMemoryById(String id) async {
    final row = await _datasource.getMemoryById(id);
    return row != null ? _mapToEntity(row) : null;
  }

  @override
  Future<void> saveMemory(MemoryEntry entry) async {
    await _datasource.upsertMemory(_mapToCompanion(entry));
  }

  @override
  Future<void> deleteMemory(String id) async {
    await _datasource.deleteMemory(id);
  }

  @override
  Future<void> setPinned(String id, bool pinned) async {
    await _datasource.setPinned(id, pinned);
  }

  @override
  Future<int> getTotalTokenCount(String chatId) async {
    return _datasource.getTotalTokenCount(chatId);
  }

  MemoryEntry _mapToEntity(dynamic row) {
    int tokens = row.tokenCount as int;
    final content = row.content as String;
    if (tokens == 0 && content.isNotEmpty) {
      tokens = content.length ~/ 4;
    }
    return MemoryEntry(
      id: row.id as String,
      chatId: row.chatId as String,
      content: content,
      pinned: row.pinned as bool,
      tokenCount: tokens,
      createdAt: row.createdAt as DateTime,
      updatedAt: row.updatedAt as DateTime,
    );
  }

  MemoriesTableCompanion _mapToCompanion(MemoryEntry entry) {
    return MemoriesTableCompanion(
      id: Value(entry.id),
      chatId: Value(entry.chatId),
      content: Value(entry.content),
      pinned: Value(entry.pinned),
      tokenCount: Value(entry.tokenCount),
      createdAt: Value(entry.createdAt),
      updatedAt: Value(entry.updatedAt),
    );
  }
}
