import 'package:drift/drift.dart';

class TtsAudioCacheTable extends Table {
  // Hash key based on sha256(voiceId + engineVersion + text + speedFactor)
  TextColumn get hashKey => text()();
  
  IntColumn get fileSizeBytes => integer()();
  
  DateTimeColumn get lastAccessedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {hashKey};
}
