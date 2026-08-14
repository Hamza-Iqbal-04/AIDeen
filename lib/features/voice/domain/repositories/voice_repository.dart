import '../entities/voice_profile.dart';
import '../entities/voice_metadata.dart';

abstract class VoiceRepository {
  Future<List<VoiceProfile>> getAllVoices();
  Stream<List<VoiceProfile>> watchAllVoices();
  Future<VoiceProfile?> getVoiceById(String id);
  Future<void> saveVoice(VoiceProfile voice);
  Future<void> deleteVoice(String id);
  Future<void> renameVoice(String id, String newName);
  Future<void> updateMetadata(String id, VoiceMetadata metadata);
  Future<VoiceProfile> duplicateVoice(String id);
  Future<String> exportVoice(String id);
  Future<VoiceProfile> importVoice(
    String filePath, {
    bool overwrite = false,
    String? newId,
    String? newName,
  });
  Future<void> syncCoremlVoices();
}
