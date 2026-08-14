import '../entities/story_knowledge.dart';

abstract class StoryKnowledgeRepository {
  Future<List<StoryKnowledge>> getEntries(String chatId);
  Future<List<StoryKnowledge>> getEntriesByCategory(String chatId, String category);
  Future<void> saveEntry(StoryKnowledge entry, {bool isAI = false});
  Future<void> deleteEntry(String id, {bool isAI = false});
  Future<String> upsertAIEntries(String chatId, List<StoryKnowledge> entries, int chunkIndex);
  Stream<List<StoryKnowledge>> watchEntries(String chatId);
  bool canAIModify(StoryKnowledge entry);
}
