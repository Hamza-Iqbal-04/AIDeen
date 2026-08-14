import 'package:drift/drift.dart';
import 'chats_table.dart';

@TableIndex(name: 'idx_messages_chat_id_processed', columns: {#chatId, #storyKnowledgeProcessed})
class MessagesTable extends Table {
  TextColumn get id => text()();
  TextColumn get chatId => text().references(ChatsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get role => text()(); // 'system', 'user', 'assistant'
  TextColumn get content => text()();
  IntColumn get tokenCount => integer()();
  BoolColumn get isSummary => boolean().withDefault(const Constant(false))();
  BoolColumn get storyKnowledgeProcessed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
