import 'package:drift/drift.dart';
import 'characters_table.dart';

class LoreBooksTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get description => text()();
  TextColumn get characterId => text().nullable().references(CharactersTable, #id, onDelete: KeyAction.cascade)(); // null means global lorebook
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
