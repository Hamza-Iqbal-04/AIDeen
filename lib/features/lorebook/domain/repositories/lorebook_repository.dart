import '../entities/lorebook.dart';
import '../entities/lore_entry.dart';

abstract class LorebookRepository {
  Future<List<Lorebook>> getLorebooks({String? characterId});
  
  Future<Lorebook?> getLorebookById(String id);
  
  Future<Lorebook> createLorebook({required String name, String? characterId});
  
  Future<void> saveLorebook(Lorebook lorebook);
  
  Future<void> deleteLorebook(String id);
  
  Future<List<LoreEntry>> getLoreEntries(String bookId);
  
  Future<LoreEntry?> getLoreEntryById(String id);
  
  Future<void> saveLoreEntry(LoreEntry entry);
  
  Future<void> deleteLoreEntry(String id);
}
