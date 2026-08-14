import 'dart:convert';
import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';
import '../../domain/entities/lorebook.dart';
import '../../domain/entities/lore_entry.dart';

class LorebookLocalDatasource {
  final AppDatabase _db;

  LorebookLocalDatasource(this._db);

  // Mappers: Database to Domain
  Lorebook _mapToDomainBook(LoreBooksTableData row) {
    return Lorebook(
      id: row.id,
      name: row.name,
      description: row.description,
      characterId: row.characterId,
      enabled: row.enabled,
      createdAt: row.createdAt,
    );
  }

  LoreEntry _mapToDomainEntry(LoreEntriesTableData row) {
    List<String> keywords = [];
    try {
      final list = json.decode(row.keywordsJson);
      if (list is List) {
        keywords = list.map((e) => e.toString()).toList();
      }
    } catch (_) {}

    List<String> secondaryKeywords = [];
    try {
      final list = json.decode(row.secondaryKeywordsJson);
      if (list is List) {
        secondaryKeywords = list.map((e) => e.toString()).toList();
      }
    } catch (_) {}

    final content = row.content;
    int tokens = row.tokenCount;
    if (tokens == 0 && content.isNotEmpty) {
      tokens = (content.length / 4).ceil();
    }

    return LoreEntry(
      id: row.id,
      bookId: row.bookId,
      title: row.title,
      content: content,
      keywords: keywords,
      secondaryKeywords: secondaryKeywords,
      priority: row.priority,
      insertionOrder: row.insertionOrder,
      tokenCount: tokens,
      enabled: row.enabled,
      isConstant: row.isConstant,
      caseSensitive: row.caseSensitive,
      wholeWord: row.wholeWord,
      useRegex: row.useRegex,
      recursive: row.recursive,
      characterId: row.characterId,
    );
  }

  // Mappers: Domain to Companion
  LoreBooksTableCompanion _mapToBookCompanion(Lorebook book) {
    return LoreBooksTableCompanion(
      id: Value(book.id),
      name: Value(book.name),
      description: Value(book.description),
      characterId: Value(book.characterId),
      enabled: Value(book.enabled),
      createdAt: Value(book.createdAt),
    );
  }

  LoreEntriesTableCompanion _mapToEntryCompanion(LoreEntry entry) {
    return LoreEntriesTableCompanion(
      id: Value(entry.id),
      bookId: Value(entry.bookId),
      title: Value(entry.title),
      content: Value(entry.content),
      keywordsJson: Value(json.encode(entry.keywords)),
      secondaryKeywordsJson: Value(json.encode(entry.secondaryKeywords)),
      priority: Value(entry.priority),
      insertionOrder: Value(entry.insertionOrder),
      tokenCount: Value(entry.tokenCount),
      enabled: Value(entry.enabled),
      isConstant: Value(entry.isConstant),
      caseSensitive: Value(entry.caseSensitive),
      wholeWord: Value(entry.wholeWord),
      useRegex: Value(entry.useRegex),
      recursive: Value(entry.recursive),
      characterId: Value(entry.characterId),
    );
  }

  // Book CRUD
  Future<List<Lorebook>> getLorebooks({String? characterId}) async {
    final selectQuery = _db.select(_db.loreBooksTable);
    if (characterId != null) {
      selectQuery.where((tbl) => tbl.characterId.equals(characterId));
    }
    final rows = await selectQuery.get();
    return rows.map(_mapToDomainBook).toList();
  }

  Future<Lorebook?> getLorebookById(String id) async {
    final row = await (_db.select(_db.loreBooksTable)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    return row != null ? _mapToDomainBook(row) : null;
  }

  Future<void> saveLorebook(Lorebook book) async {
    await _db.into(_db.loreBooksTable).insertOnConflictUpdate(_mapToBookCompanion(book));
  }

  Future<void> deleteLorebook(String id) async {
    await (_db.delete(_db.loreBooksTable)..where((tbl) => tbl.id.equals(id))).go();
  }

  // Entry CRUD
  Future<List<LoreEntry>> getLoreEntries(String bookId) async {
    final rows = await (_db.select(_db.loreEntriesTable)
          ..where((tbl) => tbl.bookId.equals(bookId))
          ..orderBy([(tbl) => OrderingTerm(expression: tbl.priority, mode: OrderingMode.asc)]))
        .get();
    return rows.map(_mapToDomainEntry).toList();
  }

  Future<LoreEntry?> getLoreEntryById(String id) async {
    final row = await (_db.select(_db.loreEntriesTable)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    return row != null ? _mapToDomainEntry(row) : null;
  }

  Future<void> saveLoreEntry(LoreEntry entry) async {
    await _db.into(_db.loreEntriesTable).insertOnConflictUpdate(_mapToEntryCompanion(entry));
  }

  Future<void> deleteLoreEntry(String id) async {
    await (_db.delete(_db.loreEntriesTable)..where((tbl) => tbl.id.equals(id))).go();
  }
}
