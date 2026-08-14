import 'package:drift/drift.dart';
import 'chats_table.dart';

@TableIndex(name: 'idx_chat_detected_entities_chat_id', columns: {#chatId})
class ChatDetectedEntitiesTable extends Table {
  TextColumn get id => text()();
  TextColumn get chatId => text().references(ChatsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get characterName => text()();
  TextColumn get normalizedName => text()();
  TextColumn get universe => text().nullable()();
  TextColumn get currentImageUrl => text().nullable()();
  TextColumn get localImagePath => text().nullable()();
  TextColumn get imageSource => text().nullable()(); // 'Wikipedia', 'Gallery', 'Manual'
  IntColumn get firstSeen => integer()();
  IntColumn get lastSeen => integer()();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();
  TextColumn get searchStatus => text().withDefault(const Constant('pending'))();
  IntColumn get lastSearchTime => integer().withDefault(const Constant(0))();
  
  // V11 Diagnostics & Provider Fields
  TextColumn get mediaType => text().nullable()();
  TextColumn get fandomWiki => text().nullable()();
  TextColumn get detectedName => text().nullable()();
  TextColumn get resolvedPageTitle => text().nullable()();
  TextColumn get imageProvider => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get failureReason => text().nullable()();

  TextColumn get aliasesJson => text().nullable()(); // JSON array of strings
  TextColumn get extensionsJson => text().nullable()(); // JSON object for future features (Voice Packs, Themes, etc.)

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {chatId, normalizedName}
      ];
}
