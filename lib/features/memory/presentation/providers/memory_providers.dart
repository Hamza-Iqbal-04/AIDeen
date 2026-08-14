import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../data/datasources/memory_local_datasource.dart';
import '../../data/repositories/memory_repository_impl.dart';
import '../../domain/entities/memory_entry.dart';
import '../../domain/repositories/memory_repository.dart';

final memoryLocalDatasourceProvider = Provider<MemoryLocalDatasource>((ref) {
  final db = ref.watch(databaseProvider);
  return MemoryLocalDatasource(db);
});

final memoryRepositoryProvider = Provider<MemoryRepository>((ref) {
  final datasource = ref.watch(memoryLocalDatasourceProvider);
  return MemoryRepositoryImpl(datasource: datasource);
});

/// Provides the list of memories for a given chat, pinned first.
final memoriesForChatProvider =
    FutureProvider.family<List<MemoryEntry>, String>((ref, chatId) async {
  final repo = ref.watch(memoryRepositoryProvider);
  return repo.getMemories(chatId);
});

/// Provides total token count for all memories in a chat.
final memoryTokenCountProvider =
    FutureProvider.family<int, String>((ref, chatId) async {
  final repo = ref.watch(memoryRepositoryProvider);
  return repo.getTotalTokenCount(chatId);
});
