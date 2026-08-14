import 'package:drift/drift.dart';
import 'chats_table.dart';

@TableIndex(name: 'idx_story_knowledge_chat_id', columns: {#chatId})
class StoryKnowledgeTable extends Table {
  TextColumn get id => text()();
  TextColumn get chatId => text().references(ChatsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get category => text()(); // character, relationship, location, etc.
  TextColumn get title => text()(); // e.g. "Jason", "Jason ↔ Alicent", "King's Landing"
  TextColumn get content => text()();
  TextColumn get keywordsJson => text()(); // JSON-encoded List<String>
  TextColumn get importance => text().withDefault(const Constant('medium'))(); // low, medium, high, critical
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  TextColumn get source => text()(); // 'ai' or 'user'
  RealColumn get confidence => real().withDefault(const Constant(0.8))(); // AI=0.8, User=1.0
  IntColumn get lastChunkIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {chatId, category, title}
      ];
}
