import 'package:drift/drift.dart';
import 'voice_library_table.dart';

class CharactersTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get description => text()();
  TextColumn get personality => text()();
  TextColumn get scenario => text()();
  TextColumn get greetingsJson => text()(); // JSON array of alternative greetings
  TextColumn get exampleMessages => text()();
  TextColumn get creatorNotes => text()();
  TextColumn get systemPrompt => text()();
  TextColumn get tagsJson => text()(); // JSON array of tag strings
  BlobColumn get avatar => blob().nullable()();
  BoolColumn get enableOnlineImages => boolean().withDefault(const Constant(false))();
  TextColumn get universe => text().withDefault(const Constant(''))();
  TextColumn get mediaType => text().withDefault(const Constant('Other'))();
  TextColumn get fandomWiki => text().nullable()();
  
  // Voice fields
  TextColumn get voiceId => text().nullable().references(VoiceLibraryTable, #id, onDelete: KeyAction.setNull)();
  TextColumn get voicePlaybackSettingsJson => text().nullable()();

  // V2 prompt extensions
  TextColumn get postHistoryInstructions => text().nullable()();
  TextColumn get depthPrompt => text().nullable()();
  IntColumn get depthPromptDepth => integer().nullable().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
