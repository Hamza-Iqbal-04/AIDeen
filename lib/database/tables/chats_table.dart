import 'package:drift/drift.dart';
import 'characters_table.dart';

class ChatsTable extends Table {
  TextColumn get id => text()();
  TextColumn get characterId => text().references(CharactersTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 255)();
  TextColumn get userName => text().withDefault(const Constant('User'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
