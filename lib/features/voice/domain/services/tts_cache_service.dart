import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:drift/drift.dart' as drift;
import '../../../../database/app_database.dart';
import '../../utils/voice_logger.dart';

final audioCacheServiceProvider = Provider<AudioCacheService>((ref) {
  final db = ref.watch(databaseProvider);
  return AudioCacheService(db);
});

class AudioCacheService {
  final AppDatabase _db;
  Directory? _cacheDir;
  static const int _maxSizeBytes = 200 * 1024 * 1024; // 200 MB

  AudioCacheService(this._db);

  Future<void> _ensureInit() async {
    if (_cacheDir != null) return;
    final appDir = await getApplicationDocumentsDirectory();
    _cacheDir = Directory(p.join(appDir.path, 'tts_cache'));
    if (!await _cacheDir!.exists()) {
      await _cacheDir!.create(recursive: true);
    }
    // Perform orphan cleanup asynchronously to not block initialization
    _cleanupOrphans();
  }
  
  Future<void> _cleanupOrphans() async {
    try {
      if (_cacheDir == null) return;
      final dbEntries = await _db.select(_db.ttsAudioCacheTable).get();
      final validKeys = dbEntries.map((e) => '${e.hashKey}.wav').toSet();
      
      final files = _cacheDir!.listSync();
      int deleted = 0;
      for (final file in files) {
        if (file is File && file.path.endsWith('.wav')) {
          final filename = p.basename(file.path);
          if (!validKeys.contains(filename)) {
            await file.delete();
            deleted++;
          }
        }
      }
      if (deleted > 0) {
        VoiceLogger.logEvent('Orphan cleanup: deleted $deleted unindexed audio files.');
      }
    } catch (e) {
      VoiceLogger.logError('Failed to cleanup orphans', e);
    }
  }

  String _generateKey(String text, String voiceId, double speed, String engineVersion) {
    final raw = '$text|$voiceId|$speed|$engineVersion';
    return sha256.convert(utf8.encode(raw)).toString();
  }

  Future<String?> getCachedAudioPath(String text, String voiceId, double speed, String engineVersion) async {
    await _ensureInit();
    final key = _generateKey(text, voiceId, speed, engineVersion);
    
    // Check DB
    final entry = await (_db.select(_db.ttsAudioCacheTable)..where((t) => t.hashKey.equals(key))).getSingleOrNull();
    
    if (entry != null) {
      final file = File(p.join(_cacheDir!.path, '$key.wav'));
      if (await file.exists()) {
        // Update access time
        await (_db.update(_db.ttsAudioCacheTable)..where((t) => t.hashKey.equals(key))).write(
          TtsAudioCacheTableCompanion(lastAccessedAt: drift.Value(DateTime.now())),
        );
        VoiceLogger.logEvent('Audio cache HIT for key (starts with: ${key.substring(0, 8)})');
        return file.path;
      } else {
        // DB entry exists but file doesn't, clean it up
        await (_db.delete(_db.ttsAudioCacheTable)..where((t) => t.hashKey.equals(key))).go();
      }
    }
    
    VoiceLogger.logEvent('Audio cache MISS for key (starts with: ${key.substring(0, 8)})');
    return null;
  }

  Future<String> cacheAudio(String text, String voiceId, double speed, String engineVersion, Uint8List wavBytes) async {
    await _ensureInit();
    final key = _generateKey(text, voiceId, speed, engineVersion);
    final file = File(p.join(_cacheDir!.path, '$key.wav'));
    
    await file.writeAsBytes(wavBytes);
    
    await _db.into(_db.ttsAudioCacheTable).insert(
      TtsAudioCacheTableCompanion.insert(
        hashKey: key,
        fileSizeBytes: wavBytes.length,
        createdAt: DateTime.now(),
        lastAccessedAt: DateTime.now(),
      ),
      mode: drift.InsertMode.insertOrReplace,
    );
    
    await _enforceSizeLimit();
    
    return file.path;
  }

  Future<void> _enforceSizeLimit() async {
    final allEntries = await (_db.select(_db.ttsAudioCacheTable)
      ..orderBy([(t) => drift.OrderingTerm(expression: t.lastAccessedAt, mode: drift.OrderingMode.desc)])
    ).get();
    
    int totalSize = 0;
    List<String> toDelete = [];
    
    for (final entry in allEntries) {
      totalSize += entry.fileSizeBytes;
      if (totalSize > _maxSizeBytes) {
        toDelete.add(entry.hashKey);
      }
    }
    
    if (toDelete.isNotEmpty) {
      VoiceLogger.logEvent('Cache exceeded limit, evicting ${toDelete.length} files (LRU).');
      for (final key in toDelete) {
        final file = File(p.join(_cacheDir!.path, '$key.wav'));
        if (await file.exists()) await file.delete();
        await (_db.delete(_db.ttsAudioCacheTable)..where((t) => t.hashKey.equals(key))).go();
      }
    }
  }

  Future<void> clearCache() async {
    await _ensureInit();
    if (await _cacheDir!.exists()) {
      await _cacheDir!.delete(recursive: true);
      _cacheDir = null;
    }
    await _db.delete(_db.ttsAudioCacheTable).go();
  }
}
