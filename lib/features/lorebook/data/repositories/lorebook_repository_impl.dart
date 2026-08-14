import 'package:uuid/uuid.dart';
import '../../domain/entities/lorebook.dart';
import '../../domain/entities/lore_entry.dart';
import '../../domain/repositories/lorebook_repository.dart';
import '../datasources/lorebook_local_datasource.dart';

class LorebookRepositoryImpl implements LorebookRepository {
  final LorebookLocalDatasource _datasource;

  LorebookRepositoryImpl(this._datasource);

  @override
  Future<List<Lorebook>> getLorebooks({String? characterId}) async {
    return _datasource.getLorebooks(characterId: characterId);
  }

  @override
  Future<Lorebook?> getLorebookById(String id) async {
    return _datasource.getLorebookById(id);
  }

  @override
  Future<Lorebook> createLorebook({required String name, String? characterId}) async {
    final book = Lorebook(
      id: const Uuid().v4(),
      name: name,
      description: 'Lorebook for character $characterId',
      characterId: characterId,
      createdAt: DateTime.now(),
    );

    await _datasource.saveLorebook(book);
    return book;
  }

  @override
  Future<void> saveLorebook(Lorebook lorebook) async {
    return _datasource.saveLorebook(lorebook);
  }

  @override
  Future<void> deleteLorebook(String id) async {
    return _datasource.deleteLorebook(id);
  }

  @override
  Future<List<LoreEntry>> getLoreEntries(String bookId) async {
    return _datasource.getLoreEntries(bookId);
  }

  @override
  Future<LoreEntry?> getLoreEntryById(String id) async {
    return _datasource.getLoreEntryById(id);
  }

  @override
  Future<void> saveLoreEntry(LoreEntry entry) async {
    return _datasource.saveLoreEntry(entry);
  }

  @override
  Future<void> deleteLoreEntry(String id) async {
    return _datasource.deleteLoreEntry(id);
  }
}
