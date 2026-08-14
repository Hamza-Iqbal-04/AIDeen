import 'dart:convert';
import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';
import '../../domain/entities/voice_profile.dart';
import '../../domain/entities/voice_metadata.dart';

class VoiceLocalDatasource {
  final AppDatabase _db;

  VoiceLocalDatasource(this._db);

  VoiceProfile _mapToEntity(VoiceLibraryTableData data) {
    List<String> tags = [];
    try {
      if (data.tagsJson.isNotEmpty) {
        tags = List<String>.from(jsonDecode(data.tagsJson));
      }
    } catch (_) {}

    return VoiceProfile(
      id: data.id,
      name: data.name,

      previewAudioPath: data.previewAudioPath,
      referenceAudioPath: data.referenceAudioPath,
      referenceTranscript: data.referenceTranscript,
      preferredEngineId: data.preferredEngineId,
      engineVersion: data.preferredEngineVersion,

      durationSeconds: data.durationSeconds,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      metadata: VoiceMetadata(
        tags: tags,
        language: data.language,
        gender: data.gender,
      ),
    );
  }

  VoiceLibraryTableCompanion _mapToCompanion(VoiceProfile entry) {
    return VoiceLibraryTableCompanion.insert(
      id: entry.id,
      name: entry.name,

      previewAudioPath: Value(entry.previewAudioPath),
      referenceAudioPath: Value(entry.referenceAudioPath),
      referenceTranscript: entry.referenceTranscript,
      preferredEngineId: Value(entry.preferredEngineId),
      preferredEngineVersion: Value(entry.engineVersion),

      durationSeconds: Value(entry.durationSeconds),
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
      tagsJson: Value(jsonEncode(entry.metadata.tags)),
      language: Value(entry.metadata.language),
      gender: Value(entry.metadata.gender),
    );
  }

  Future<List<VoiceProfile>> getAllVoices() async {
    final query = _db.select(_db.voiceLibraryTable)
      ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)]);
    final results = await query.get();
    return results.map(_mapToEntity).toList();
  }

  Stream<List<VoiceProfile>> watchAllVoices() {
    final query = _db.select(_db.voiceLibraryTable)
      ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)]);
    return query.watch().map((results) => results.map(_mapToEntity).toList());
  }

  Future<VoiceProfile?> getVoiceById(String id) async {
    final query = _db.select(_db.voiceLibraryTable)..where((t) => t.id.equals(id));
    final result = await query.getSingleOrNull();
    return result != null ? _mapToEntity(result) : null;
  }

  Future<void> insertVoice(VoiceProfile voice) async {
    await _db.into(_db.voiceLibraryTable).insertOnConflictUpdate(_mapToCompanion(voice));
  }

  Future<void> deleteVoice(String id) async {
    await (_db.delete(_db.voiceLibraryTable)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateName(String id, String newName) async {
    await (_db.update(_db.voiceLibraryTable)..where((t) => t.id.equals(id)))
        .write(VoiceLibraryTableCompanion(name: Value(newName), updatedAt: Value(DateTime.now())));
  }

  Future<void> updateMetadata(String id, VoiceMetadata metadata) async {
    await (_db.update(_db.voiceLibraryTable)..where((t) => t.id.equals(id)))
        .write(VoiceLibraryTableCompanion(
      tagsJson: Value(jsonEncode(metadata.tags)),
      language: Value(metadata.language),
      gender: Value(metadata.gender),
      updatedAt: Value(DateTime.now()),
    ));
  }
}
