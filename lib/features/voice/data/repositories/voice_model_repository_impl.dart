import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../domain/repositories/voice_model_repository.dart';
import '../../domain/entities/voice_model_info.dart';
import '../../infrastructure/model_downloader/model_downloader.dart';
import '../../infrastructure/model_downloader/checksum_verifier.dart';
import '../../infrastructure/tts/pocket_tts/pocket_tts_installer.dart';

class VoiceModelRepositoryImpl implements VoiceModelRepository {
  final ModelDownloader _downloader;
  final ChecksumVerifier _verifier;

  // Catalog
  static const _models = {

    'pocket_tts_en': VoiceModelInfo(
      modelId: 'pocket_tts_en',
      displayName: 'PocketTTS (English)',
      category: 'synthesis',
      assets: [], // Handled by PocketTtsInstaller
    ),
    'pocket_tts_zh': VoiceModelInfo(
      modelId: 'pocket_tts_zh',
      displayName: 'PocketTTS (Chinese)',
      category: 'synthesis',
      assets: [], // Removed since we only support EN right now via GitHub archive, or can be added later
    ),
  };

  VoiceModelRepositoryImpl(this._downloader, this._verifier);

  Future<String> _getModelsDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final modelsDir = Directory(p.join(appDir.path, 'chatterbox_models')); // Reusing the chatterbox_models folder
    if (!modelsDir.existsSync()) {
      modelsDir.createSync(recursive: true);
    }
    return modelsDir.path;
  }

  @override
  Future<List<VoiceModelInfo>> getAllModels() async {
    final modelsDir = await _getModelsDirectory();
    final result = <VoiceModelInfo>[];
    
    for (final model in _models.values) {
      VoiceModelStatus status = VoiceModelStatus.ready;
      
      if (model.modelId == 'pocket_tts_en') {
        status = PocketTtsInstaller(modelsDir).isInstalledSync() ? VoiceModelStatus.ready : VoiceModelStatus.notDownloaded;
      } else if (model.modelId == 'pocket_tts_zh') {
        status = VoiceModelStatus.notDownloaded; // Not implemented yet
      } else {
        for (final asset in model.assets) {
          final path = p.join(modelsDir, asset.localFileName);
          if (!File(path).existsSync()) {
            status = VoiceModelStatus.notDownloaded;
            break;
          }
        }
      }
      
      result.add(model.copyWith(status: status));
    }
    
    return result;
  }

  @override
  Future<VoiceModelInfo> getModel(String modelId) async {
    final models = await getAllModels();
    return models.firstWhere((m) => m.modelId == modelId, orElse: () => throw Exception('Model not found'));
  }

  @override
  Future<bool> isModelReady(String modelId) async {
    final model = await getModel(modelId);
    return model.status == VoiceModelStatus.ready;
  }

  @override
  Future<String> getModelPath(String modelId) async {
    return await _getModelsDirectory();
  }

  @override
  Stream<DownloadProgress> downloadModel(String modelId) async* {
    final model = _models[modelId]!;
    final modelsDir = await _getModelsDirectory();

    if (modelId == 'pocket_tts_en') {
      yield* PocketTtsInstaller(modelsDir).downloadAndInstall();
      return;
    }

    int downloadedBytesPreviousAssets = 0;
    
    for (final asset in model.assets) {
      final destPath = p.join(modelsDir, asset.localFileName);

      final stream = _downloader.download(
        modelId: model.modelId,
        url: asset.downloadUrl,
        destPath: destPath,
        expectedSha256: asset.sha256,
        expectedSizeBytes: asset.fileSizeBytes,
      );

      await for (final progress in stream) {
        if (progress.phase == DownloadPhase.done) {
          // File is completely downloaded, we verify it
          final file = File('$destPath.tmp');
          if (!file.existsSync()) {
             yield progress.copyWithError('Downloaded file not found');
             return;
          }

          yield progress.copyWithPhase(DownloadPhase.verifying);
          final isValid = await _verifier.verify(file.path, asset.sha256);
          if (isValid || asset.sha256.isEmpty || asset.sha256.endsWith('...')) {
            file.renameSync(destPath);
          } else {
            file.deleteSync();
            yield progress.copyWithError('Checksum mismatch for ${asset.localFileName}');
            return;
          }
        } else if (progress.phase == DownloadPhase.error) {
          yield progress;
          return;
        } else {
          // Update progress accounting for previous assets
          yield DownloadProgress(
            modelId: progress.modelId,
            bytesDownloaded: downloadedBytesPreviousAssets + progress.bytesDownloaded,
            totalBytes: model.totalSizeBytes,
            phase: progress.phase,
            errorMessage: progress.errorMessage,
          );
        }
      }
      
      // Accumulate
      downloadedBytesPreviousAssets += asset.fileSizeBytes;
    }
    
    // Everything done
    yield DownloadProgress(
      modelId: model.modelId,
      bytesDownloaded: model.totalSizeBytes,
      totalBytes: model.totalSizeBytes,
      phase: DownloadPhase.done,
    );
  }

  @override
  Future<void> deleteModel(String modelId) async {
    final modelsDir = await _getModelsDirectory();
    final model = _models[modelId]!;
    for (final asset in model.assets) {
      final file = File(p.join(modelsDir, asset.localFileName));
      if (file.existsSync()) {
        file.deleteSync();
      }
    }
  }
}

extension on DownloadProgress {
  DownloadProgress copyWithPhase(DownloadPhase newPhase) {
    return DownloadProgress(
      modelId: modelId,
      bytesDownloaded: bytesDownloaded,
      totalBytes: totalBytes,
      phase: newPhase,
      errorMessage: errorMessage,
    );
  }
  
  DownloadProgress copyWithError(String errorMsg) {
    return DownloadProgress(
      modelId: modelId,
      bytesDownloaded: bytesDownloaded,
      totalBytes: totalBytes,
      phase: DownloadPhase.error,
      errorMessage: errorMsg,
    );
  }
}
