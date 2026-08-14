import 'package:freezed_annotation/freezed_annotation.dart';
import 'voice_metadata.dart';

part 'voice_profile.freezed.dart';
part 'voice_profile.g.dart';

@freezed
class VoiceProfile with _$VoiceProfile {
  const factory VoiceProfile({
    required String id,
    required String name,
    String? referenceAudioPath, // Canonical processed WAV path (nullable for legacy)
    required String referenceTranscript, // The text spoken in the WAV

    String? previewAudioPath,
    @Default('pocket_tts') String preferredEngineId,
    @Default('q4') String engineVersion,
    @Default(VoiceMetadata()) VoiceMetadata metadata,
    double? durationSeconds,

    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _VoiceProfile;

  factory VoiceProfile.fromJson(Map<String, dynamic> json) => _$VoiceProfileFromJson(json);
}
