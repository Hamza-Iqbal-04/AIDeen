import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:pocket_tts_coreml/pocket_tts_coreml.dart';

import '../../domain/repositories/voice_repository.dart';
import '../../domain/entities/voice_profile.dart';
import '../../domain/entities/voice_metadata.dart';
import '../../domain/exceptions/voice_already_exists_exception.dart';
import '../datasources/voice_local_datasource.dart';

class VoiceRepositoryImpl implements VoiceRepository {
  final VoiceLocalDatasource _datasource;

  VoiceRepositoryImpl(this._datasource) {
    // Fire and forget sync on creation
    syncCoremlVoices();
  }

  static String syncDebugLog = '';

  void _log(String msg) {
    print(msg);
    syncDebugLog += '$msg\n';
  }

  @override
  Future<void> syncCoremlVoices() async {
    _log('--- syncCoremlVoices START ---');
    try {
      final fsVoices = await PocketTtsCoreml.getAvailableVoices();
      _log('Filesystem voices discovered: $fsVoices');

      final allDbVoices = await _datasource.getAllVoices();
      _log('All DB voices (ID + Engine): ${allDbVoices.map((v) => '${v.id} (${v.preferredEngineId})').toList()}');

      final coremlDbVoices = allDbVoices.where((v) => v.preferredEngineId == 'pocket_tts_coreml').toList();

      final fsSet = fsVoices.toSet();
      final dbSet = coremlDbVoices.map((v) => v.id).toSet();

      final now = DateTime.now();

      // Insert missing
      final toInsert = fsSet.difference(dbSet);
      _log('Selected for insertion: $toInsert');
      for (final id in toInsert) {
        _log('Attempting to insert: $id');
        final profile = VoiceProfile(
          id: id,
          name: '$id (CoreML)',
          referenceTranscript: '',
          preferredEngineId: 'pocket_tts_coreml',
          engineVersion: '1.0',
          createdAt: now,
          updatedAt: now,
        );
        try {
          await _datasource.insertVoice(profile);
          _log('Successfully inserted: $id');
        } catch (e, st) {
          _log('Exception inserting $id: $e');
          _log('Stack trace: $st');
        }
      }

      // Delete removed
      final toDelete = dbSet.difference(fsSet);
      _log('Selected for deletion: $toDelete');
      for (final id in toDelete) {
        _log('Attempting to delete: $id');
        try {
          await _datasource.deleteVoice(id);
          _log('Successfully deleted: $id');
        } catch (e, st) {
          _log('Exception deleting $id: $e');
          _log('Stack trace: $st');
        }
      }
    } catch (e, st) {
      _log('Top-level exception: $e\n$st');
    }
    _log('--- syncCoremlVoices END ---');
  }

  @override
  Future<List<VoiceProfile>> getAllVoices() async {
    return _datasource.getAllVoices();
  }

  @override
  Stream<List<VoiceProfile>> watchAllVoices() {
    return _datasource.watchAllVoices();
  }

  @override
  Future<VoiceProfile?> getVoiceById(String id) async {
    return _datasource.getVoiceById(id);
  }

  @override
  Future<void> saveVoice(VoiceProfile voice) async {
    await _datasource.insertVoice(voice);
  }

  @override
  Future<void> deleteVoice(String id) async {
    // 1. Get the voice to know the file paths (mostly the UUID dir)
    final voice = await _datasource.getVoiceById(id);
    if (voice == null) return;

    // 2. Delete from database
    await _datasource.deleteVoice(id);

    // 3. Delete from filesystem
    try {
      if (voice.preferredEngineId == 'pocket_tts_coreml') {
        await PocketTtsCoreml.deleteVoice(id);
        await syncCoremlVoices();
        return;
      }

      final appDir = await getApplicationDocumentsDirectory();
      final voiceDir = Directory(p.join(appDir.path, 'voices', id));
      if (await voiceDir.exists()) {
        await voiceDir.delete(recursive: true);
      }
    } catch (e) {
      _log('Failed to delete files for voice $id: $e');
    }
  }

  @override
  Future<void> renameVoice(String id, String newName) async {
    await _datasource.updateName(id, newName);
  }

  @override
  Future<void> updateMetadata(String id, VoiceMetadata metadata) async {
    await _datasource.updateMetadata(id, metadata);
  }

  @override
  Future<VoiceProfile> duplicateVoice(String id) async {
    // TODO: implement duplicateVoice logic (copy files, generate new UUID, save to DB)
    throw UnimplementedError();
  }

  @override
  Future<String> exportVoice(String id) async {
    final voice = await _datasource.getVoiceById(id);
    if (voice == null) {
      throw Exception('Voice not found in database: $id');
    }

    // Locate safetensors file
    String? constantsDir = await PocketTtsCoreml.getConstantsBinDirectory();
    if (constantsDir == null) {
      final initResult = await PocketTtsCoreml.initialize();
      constantsDir = initResult['constantsBinDirectory'];
    }
    if (constantsDir == null) {
      throw Exception('Failed to resolve constants_bin directory.');
    }

    final safetensorsPath = p.join(constantsDir, '$id.safetensors');
    final safetensorsFile = File(safetensorsPath);
    if (!safetensorsFile.existsSync()) {
      throw Exception('Cannot export: $safetensorsPath missing on disk.');
    }

    final safetensorsBytes = safetensorsFile.readAsBytesSync();
    final computedSha256 = sha256.convert(safetensorsBytes).toString();

    // Check for local voice directory assets / manifest
    final appDir = await getApplicationDocumentsDirectory();
    final localVoiceDir = Directory(p.join(appDir.path, 'voices', id));

    Map<String, dynamic> manifestMap = {};
    final localManifestFile = File(p.join(localVoiceDir.path, 'manifest.json'));
    if (localManifestFile.existsSync()) {
      try {
        manifestMap = jsonDecode(localManifestFile.readAsStringSync()) as Map<String, dynamic>;
      } catch (e) {
        _log('Failed to parse existing manifest.json for $id: $e');
      }
    }

    // Ensure/update compatibility fields
    manifestMap['packageVersion'] = manifestMap['packageVersion'] ?? 1;
    manifestMap['voiceVersion'] = manifestMap['voiceVersion'] ?? '1.0.0';
    manifestMap['id'] = voice.id;
    manifestMap['displayName'] = voice.name;
    manifestMap['preferredEngineId'] = voice.preferredEngineId;
    manifestMap['engineVersion'] = voice.engineVersion;
    manifestMap['requiredModel'] = manifestMap['requiredModel'] ?? 'pocket-tts-v2.1-en';
    manifestMap['author'] = manifestMap['author'] ?? 'Unknown';
    manifestMap['franchise'] = manifestMap['franchise'] ?? '';
    manifestMap['description'] = manifestMap['description'] ?? '';
    manifestMap['language'] = voice.metadata.language ?? manifestMap['language'] ?? 'en';
    manifestMap['gender'] = voice.metadata.gender ?? manifestMap['gender'];
    manifestMap['tags'] = voice.metadata.tags.isNotEmpty ? voice.metadata.tags : (manifestMap['tags'] ?? []);
    manifestMap['sha256'] = computedSha256;
    manifestMap['referenceTranscript'] = voice.referenceTranscript;

    final archive = Archive();
    archive.addFile(ArchiveFile('voice.safetensors', safetensorsBytes.length, safetensorsBytes));

    // Add optional preview/thumbnail if present
    final previewFile = File(p.join(localVoiceDir.path, 'preview.wav'));
    if (previewFile.existsSync()) {
      final bytes = previewFile.readAsBytesSync();
      archive.addFile(ArchiveFile('preview.wav', bytes.length, bytes));
      manifestMap['previewFilename'] = 'preview.wav';
    } else if (voice.previewAudioPath != null) {
      final legacyPreview = File(p.join(appDir.path, voice.previewAudioPath!));
      if (legacyPreview.existsSync()) {
        final bytes = legacyPreview.readAsBytesSync();
        archive.addFile(ArchiveFile('preview.wav', bytes.length, bytes));
        manifestMap['previewFilename'] = 'preview.wav';
      }
    }

    final thumbnailFile = File(p.join(localVoiceDir.path, 'thumbnail.png'));
    if (thumbnailFile.existsSync()) {
      final bytes = thumbnailFile.readAsBytesSync();
      archive.addFile(ArchiveFile('thumbnail.png', bytes.length, bytes));
      manifestMap['thumbnailFilename'] = 'thumbnail.png';
    }

    final manifestBytes = utf8.encode(jsonEncode(manifestMap));
    archive.addFile(ArchiveFile('manifest.json', manifestBytes.length, manifestBytes));

    final zipEncoder = ZipEncoder();
    final encodedZip = zipEncoder.encode(archive);
    if (encodedZip == null) {
      throw Exception('Failed to encode ZIP archive for $id');
    }

    final exportDir = Directory(p.join(appDir.path, 'exports'));
    exportDir.createSync(recursive: true);
    final exportPath = p.join(exportDir.path, '$id.ptvoice');
    File(exportPath).writeAsBytesSync(encodedZip);

    return exportPath;
  }

  @override
  Future<VoiceProfile> importVoice(
    String filePath, {
    bool overwrite = false,
    String? newId,
    String? newName,
  }) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FormatException('Package file not found: $filePath');
    }

    final bytes = file.readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(bytes);

    // 1. Check required files
    ArchiveFile? manifestFile;
    ArchiveFile? safetensorsFile;
    ArchiveFile? previewFile;
    ArchiveFile? thumbnailFile;

    for (final item in archive) {
      if (!item.isFile) continue;
      final name = p.basename(item.name);
      if (name == 'manifest.json') {
        manifestFile = item;
      } else if (name == 'voice.safetensors' || name.endsWith('.safetensors')) {
        safetensorsFile = item;
      } else if (name == 'preview.wav') {
        previewFile = item;
      } else if (name == 'thumbnail.png') {
        thumbnailFile = item;
      }
    }

    if (manifestFile == null || safetensorsFile == null) {
      throw const FormatException(
        'Invalid .ptvoice package: required manifest.json or .safetensors missing.',
      );
    }

    // 2. Parse manifest
    final manifestBytes = manifestFile.content as List<int>;
    final manifestJson = jsonDecode(utf8.decode(manifestBytes)) as Map<String, dynamic>;

    // Package format version check
    final packageVersion = manifestJson['packageVersion'] as int? ?? 1;
    if (packageVersion < 1) {
      _log('Warning: Unknown packageVersion $packageVersion');
    }

    // Extract ID and names
    final id = newId ?? (manifestJson['id'] as String? ?? p.basenameWithoutExtension(filePath));
    final displayName = newName ?? (manifestJson['displayName'] as String? ?? id);

    // 3. Conflict detection
    if (!overwrite) {
      final existingDb = await _datasource.getVoiceById(id);
      if (existingDb != null) {
        throw VoiceAlreadyExistsException(id, existingDb.name);
      }
      // Also check constants_bin directory
      String? constantsDir = await PocketTtsCoreml.getConstantsBinDirectory();
      if (constantsDir == null) {
        final initResult = await PocketTtsCoreml.initialize();
        constantsDir = initResult['constantsBinDirectory'];
      }
      if (constantsDir != null && File(p.join(constantsDir, '$id.safetensors')).existsSync()) {
        throw VoiceAlreadyExistsException(id, displayName);
      }
    }

    // 4. Verify SHA-256 Checksum
    final safetensorsBytes = safetensorsFile.content as List<int>;
    final expectedSha256 = manifestJson['sha256'] as String?;
    if (expectedSha256 != null && expectedSha256.isNotEmpty) {
      final computedSha256 = sha256.convert(safetensorsBytes).toString();
      if (computedSha256.toLowerCase() != expectedSha256.toLowerCase()) {
        throw FormatException(
          'Package integrity check failed for voice.safetensors. '
          'Expected: $expectedSha256, computed: $computedSha256',
        );
      }
    }

    // 5. Write voice.safetensors to constants_bin
    String? constantsDir = await PocketTtsCoreml.getConstantsBinDirectory();
    if (constantsDir == null) {
      final initResult = await PocketTtsCoreml.initialize();
      constantsDir = initResult['constantsBinDirectory'];
    }
    if (constantsDir == null) {
      throw Exception('Failed to resolve constants_bin directory.');
    }
    final targetSafetensorsFile = File(p.join(constantsDir, '$id.safetensors'));
    targetSafetensorsFile.parent.createSync(recursive: true);
    targetSafetensorsFile.writeAsBytesSync(safetensorsBytes);

    // 6. Write manifest and optional assets to local voices dir
    final appDir = await getApplicationDocumentsDirectory();
    final localVoiceDir = Directory(p.join(appDir.path, 'voices', id));
    localVoiceDir.createSync(recursive: true);

    File(p.join(localVoiceDir.path, 'manifest.json')).writeAsBytesSync(manifestBytes);

    String? previewRelativePath;
    if (previewFile != null) {
      final previewData = previewFile.content as List<int>;
      File(p.join(localVoiceDir.path, 'preview.wav')).writeAsBytesSync(previewData);
      previewRelativePath = 'voices/$id/preview.wav';
    }

    if (thumbnailFile != null) {
      final thumbnailData = thumbnailFile.content as List<int>;
      File(p.join(localVoiceDir.path, 'thumbnail.png')).writeAsBytesSync(thumbnailData);
    }

    // 7. Create VoiceProfile and insert to DB
    final preferredEngineId = manifestJson['preferredEngineId'] as String? ?? 'pocket_tts_coreml';
    final engineVersion = manifestJson['engineVersion'] as String? ?? '1.0';
    final referenceTranscript = manifestJson['referenceTranscript'] as String? ?? '';
    final language = manifestJson['language'] as String? ?? 'en';
    final gender = manifestJson['gender'] as String?;
    final tags = (manifestJson['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];

    final profile = VoiceProfile(
      id: id,
      name: displayName,
      previewAudioPath: previewRelativePath,
      referenceTranscript: referenceTranscript,
      preferredEngineId: preferredEngineId,
      engineVersion: engineVersion,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      metadata: VoiceMetadata(
        gender: gender,
        language: language,
        tags: tags,
      ),
    );

    await _datasource.insertVoice(profile);
    await syncCoremlVoices();

    return profile;
  }
}
