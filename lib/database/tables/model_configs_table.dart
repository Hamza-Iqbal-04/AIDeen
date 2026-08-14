import 'package:drift/drift.dart';

class ModelConfigsTable extends Table {
  TextColumn get id => text()(); // Path or unique identifier for the model
  TextColumn get modelPath => text()();
  IntColumn get contextSize => integer()();
  IntColumn get threads => integer()();
  IntColumn get batchSize => integer()();
  IntColumn get gpuLayers => integer()();
  TextColumn get samplingJson => text()(); // JSON string storing sampling parameters
  TextColumn get promptFormatOverride => text().nullable()();
  TextColumn get customPromptTemplate => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
