import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:archive/archive_io.dart';
import '../../model_downloader/model_downloader.dart';
import 'pocket_tts_model_manifest.dart';

class PocketTtsInstaller {
  final String baseModelsDir;

  PocketTtsInstaller(this.baseModelsDir);

  String get _archivePath => p.join(baseModelsDir, PocketTtsModelManifest.archiveFilename);
  String get _extractedDirPath => p.join(baseModelsDir, PocketTtsModelManifest.extractedFolderName);
  String get _versionFilePath => p.join(_extractedDirPath, 'version.txt');

  bool isInstalledSync() {
    final versionFile = File(_versionFilePath);
    if (!versionFile.existsSync()) return false;
    
    final version = versionFile.readAsStringSync().trim();
    if (version != PocketTtsModelManifest.version) return false;

    for (final file in PocketTtsModelManifest.requiredFiles) {
      if (!File(p.join(_extractedDirPath, file)).existsSync()) {
        return false;
      }
    }
    return true;
  }

  Stream<DownloadProgress> downloadAndInstall() async* {
    const modelId = 'pocket_tts_en';

    if (isInstalledSync()) {
      yield DownloadProgress(
        modelId: modelId,
        bytesDownloaded: 1,
        totalBytes: 1,
        phase: DownloadPhase.done,
      );
      return;
    }

    bool success = false;
    int retries = 0;
    String lastError = '';

    while (!success && retries < 2) {
      try {
        yield* _attemptDownloadAndInstall(modelId);
        success = true;
      } catch (e) {
        lastError = e.toString();
        retries++;
        
        // Cleanup incomplete extracted directory if any
        final extractedDir = Directory(_extractedDirPath);
        if (extractedDir.existsSync()) {
          extractedDir.deleteSync(recursive: true);
        }
        // Also cleanup corrupt archive
        final archiveFile = File(_archivePath);
        if (archiveFile.existsSync()) {
          archiveFile.deleteSync();
        }
      }
    }

    if (!success) {
      yield DownloadProgress(
        modelId: modelId,
        bytesDownloaded: 0,
        totalBytes: 0,
        phase: DownloadPhase.error,
        errorMessage: 'Installation failed after retries. Last error: $lastError',
      );
    }
  }

  Stream<DownloadProgress> _attemptDownloadAndInstall(String modelId) async* {
      // 1. Download
      if (!File(_archivePath).existsSync()) {
        yield DownloadProgress(
          modelId: modelId,
          bytesDownloaded: 0,
          totalBytes: 0,
          phase: DownloadPhase.downloading,
        );

        final client = http.Client();
        final request = http.Request('GET', Uri.parse(PocketTtsModelManifest.archiveUrl));
        final response = await client.send(request);

        if (response.statusCode != 200) {
          yield DownloadProgress(
            modelId: modelId,
            bytesDownloaded: 0,
            totalBytes: 0,
            phase: DownloadPhase.error,
            errorMessage: 'Download failed with status ${response.statusCode}',
          );
          return;
        }

        final contentLength = response.contentLength ?? 0;
        int downloaded = 0;
        final file = File(_archivePath);
        file.parent.createSync(recursive: true);
        final sink = file.openWrite();

        await for (final chunk in response.stream) {
          sink.add(chunk);
          downloaded += chunk.length;
          yield DownloadProgress(
            modelId: modelId,
            bytesDownloaded: downloaded,
            totalBytes: contentLength,
            phase: DownloadPhase.downloading,
          );
        }
        await sink.close();
        client.close();
      }

      // 2. Verify Archive Size
      final archiveFile = File(_archivePath);
      if (!archiveFile.existsSync() || archiveFile.lengthSync() < 1000) {
        throw Exception('Downloaded archive is missing or invalid.');
      }

      // 3. Extracting
      yield DownloadProgress(
        modelId: modelId,
        bytesDownloaded: 1,
        totalBytes: 1,
        phase: DownloadPhase.extracting,
      );

      final extractedDir = Directory(_extractedDirPath);
      if (extractedDir.existsSync()) {
        extractedDir.deleteSync(recursive: true);
      }

      final bytes = archiveFile.readAsBytesSync();
      final tarBytes = BZip2Decoder().decodeBytes(bytes);
      final archive = TarDecoder().decodeBytes(tarBytes);
      
      for (final file in archive) {
        if (file.isFile) {
          final outPath = p.join(baseModelsDir, file.name);
          final outFile = File(outPath);
          outFile.parent.createSync(recursive: true);
          outFile.writeAsBytesSync(file.content as List<int>);
        }
      }

      // 4. Validating files
      yield DownloadProgress(
        modelId: modelId,
        bytesDownloaded: 1,
        totalBytes: 1,
        phase: DownloadPhase.validatingFiles,
      );

      for (final file in PocketTtsModelManifest.requiredFiles) {
        if (!File(p.join(_extractedDirPath, file)).existsSync()) {
          throw Exception('Missing required file: $file');
        }
      }

      // 5. Finalize
      File(_versionFilePath).writeAsStringSync(PocketTtsModelManifest.version);
      
      // Cleanup tar.bz2
      if (archiveFile.existsSync()) {
        archiveFile.deleteSync();
      }

      yield DownloadProgress(
        modelId: modelId,
        bytesDownloaded: 1,
        totalBytes: 1,
        phase: DownloadPhase.done,
      );
  }
}
