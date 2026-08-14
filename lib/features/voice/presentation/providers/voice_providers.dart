import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../data/datasources/voice_local_datasource.dart';
import '../../data/repositories/voice_model_repository_impl.dart';
import '../../data/repositories/voice_repository_impl.dart';
import '../../domain/repositories/voice_model_repository.dart';
import '../../domain/repositories/voice_repository.dart';
import '../../infrastructure/model_downloader/model_downloader.dart';
import '../../infrastructure/model_downloader/checksum_verifier.dart';
import '../../domain/entities/voice_profile.dart';

export '../../domain/services/audio_playback_service.dart';
export '../../domain/services/tts_cache_service.dart';
export '../../domain/services/speech_synthesis_service.dart';
export '../../domain/services/chat_voice_service.dart';
export '../../domain/services/tts_engine_lifecycle_service.dart';

final modelDownloaderProvider = Provider((ref) => ModelDownloader());
final checksumVerifierProvider = Provider((ref) => ChecksumVerifier());

final voiceModelRepositoryProvider = Provider<VoiceModelRepository>((ref) {
  final downloader = ref.watch(modelDownloaderProvider);
  final verifier = ref.watch(checksumVerifierProvider);
  return VoiceModelRepositoryImpl(downloader, verifier);
});

final voiceLocalDatasourceProvider = Provider((ref) {
  final db = ref.watch(databaseProvider);
  return VoiceLocalDatasource(db);
});

final voiceRepositoryProvider = Provider<VoiceRepository>((ref) {
  final ds = ref.watch(voiceLocalDatasourceProvider);
  return VoiceRepositoryImpl(ds);
});

final voiceLibraryProvider = StreamProvider<List<VoiceProfile>>((ref) {
  final repo = ref.watch(voiceRepositoryProvider);
  return repo.watchAllVoices();
});
