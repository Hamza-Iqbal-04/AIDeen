import 'package:drift/drift.dart';
import 'chats_table.dart';

class HistorySummariesTable extends Table {
  TextColumn get id => text()();
  TextColumn get chatId => text().references(ChatsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get content => text()(); // The actual bullet point summary text
  IntColumn get tokenCount => integer()();
  IntColumn get messagesCompressed => integer()();
  BoolColumn get isManuallyEdited => boolean().withDefault(const Constant(false))();
  DateTimeColumn get generatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
