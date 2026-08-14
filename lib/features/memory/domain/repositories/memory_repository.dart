import '../entities/memory_entry.dart';

abstract class MemoryRepository {
  /// Returns all memories for a chat, pinned first then by recency.
  Future<List<MemoryEntry>> getMemories(String chatId);

  /// Returns a single memory by ID.
  Future<MemoryEntry?> getMemoryById(String id);

  /// Creates or updates a memory entry.
  Future<void> saveMemory(MemoryEntry entry);

  /// Deletes a memory by ID.
  Future<void> deleteMemory(String id);

  /// Sets the pinned status on a memory entry.
  Future<void> setPinned(String id, bool pinned);

  /// Returns total token count of all memories for a chat.
  Future<int> getTotalTokenCount(String chatId);
}
