import 'package:drift/drift.dart';
import 'lore_books_table.dart';
import 'characters_table.dart';

class LoreEntriesTable extends Table {
  TextColumn get id => text()();
  TextColumn get bookId => text().references(LoreBooksTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 255)();
  TextColumn get content => text()();
  TextColumn get keywordsJson => text()(); // JSON list of primary keyword strings
  TextColumn get secondaryKeywordsJson => text()(); // JSON list of secondary keyword strings
  IntColumn get priority => integer().withDefault(const Constant(10))();
  IntColumn get insertionOrder => integer().withDefault(const Constant(0))();
  IntColumn get tokenCount => integer()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  BoolColumn get isConstant => boolean().withDefault(const Constant(false))();
  BoolColumn get caseSensitive => boolean().withDefault(const Constant(false))();
  BoolColumn get wholeWord => boolean().withDefault(const Constant(false))(); // default false so partial matches work
  BoolColumn get useRegex => boolean().withDefault(const Constant(false))();
  BoolColumn get recursive => boolean().withDefault(const Constant(false))();
  TextColumn get characterId => text().nullable().references(CharactersTable, #id, onDelete: KeyAction.cascade)(); // null means global entry

  @override
  Set<Column> get primaryKey => {id};
}
