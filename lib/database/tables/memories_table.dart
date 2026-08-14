import 'package:drift/drift.dart';
import 'chats_table.dart';

class MemoriesTable extends Table {
  TextColumn get id => text()();
  TextColumn get chatId => text().references(ChatsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get content => text()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  IntColumn get tokenCount => integer()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
