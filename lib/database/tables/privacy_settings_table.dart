import 'package:drift/drift.dart';

@DataClassName('PrivacySettingsTableData')
class PrivacySettingsTable extends Table {
  TextColumn get id => text()();
  IntColumn get modeIndex => integer().withDefault(const Constant(0))(); // Maps to PrivacyMode enum
  BoolColumn get userAcknowledgedWebDisclosure => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastModeChangeAt => dateTime().nullable()();
  TextColumn get configuredSearchProvider => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
