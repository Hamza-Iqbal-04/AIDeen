import 'package:drift/drift.dart';

@DataClassName('AssistantProfileTableData')
class AssistantProfileTable extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text()();
  TextColumn get customSystemPrompt => text().nullable()();
  TextColumn get defaultMadhhab => text().withDefault(const Constant('general'))();
  TextColumn get perspectiveMode => text().withDefault(const Constant('general'))();
  TextColumn get citationStyle => text().withDefault(const Constant('inline_ids'))();
  TextColumn get confidenceMode => text().withDefault(const Constant('when_low'))();
  TextColumn get responseStyle => text().withDefault(const Constant('detailed'))();
  TextColumn get languagePreference => text().withDefault(const Constant('en'))();
  BoolColumn get ttsEnabled => boolean().withDefault(const Constant(false))();
  TextColumn get voiceId => text().nullable()();
  TextColumn get voicePlaybackSettingsJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
