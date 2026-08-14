import '../entities/voice_model_info.dart';
import '../../infrastructure/model_downloader/model_downloader.dart'; // We'll create this later

abstract class VoiceModelRepository {
  Future<List<VoiceModelInfo>> getAllModels();
  Future<VoiceModelInfo> getModel(String modelId);
  Future<bool> isModelReady(String modelId);
  Future<String> getModelPath(String modelId);
  Stream<DownloadProgress> downloadModel(String modelId);
  Future<void> deleteModel(String modelId);
}
