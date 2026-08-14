import 'package:drift/drift.dart';

class VoiceLibraryTable extends Table {
  // Identity
  TextColumn get id => text()(); // UUID v4
  TextColumn get name => text().withLength(min: 1, max: 255)();

  // File paths (relative; resolved to absolute at runtime)

  TextColumn get previewAudioPath => text().nullable()(); // voices/{id}/preview.wav
  TextColumn get referenceAudioPath => text().nullable()(); // voices/{id}/original.wav (optional)

  // Transcript used to generate the embedding
  TextColumn get referenceTranscript => text()();

  // Engine provenance
  TextColumn get preferredEngineId => text().withDefault(const Constant('pocket_tts'))();
  TextColumn get preferredEngineVersion => text().withDefault(const Constant('q4'))();

  // Rich metadata
  TextColumn get gender => text().nullable()(); // 'female' | 'male' | 'neutral' | null
  TextColumn get ageGroup => text().nullable()(); // 'child' | 'young' | 'adult' | 'elderly' | null
  TextColumn get language => text().nullable()(); // BCP-47: 'en', 'fr', 'ja', etc.
  TextColumn get accent => text().nullable()(); // e.g. 'british', 'southern-us'
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))(); // JSON string[]

  // Technical stats
  RealColumn get durationSeconds => real().nullable()();


  // Timestamps
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
