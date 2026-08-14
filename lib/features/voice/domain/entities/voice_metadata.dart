import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_metadata.freezed.dart';
part 'voice_metadata.g.dart';

@freezed
class VoiceMetadata with _$VoiceMetadata {
  const factory VoiceMetadata({
    String? gender, // 'female' | 'male' | 'neutral'
    String? ageGroup, // 'child' | 'young' | 'adult' | 'elderly'
    String? language, // BCP-47 tag e.g. 'en', 'fr-CA'
    String? accent, // free text e.g. 'british', 'texan'
    @Default([]) List<String> tags,
  }) = _VoiceMetadata;

  factory VoiceMetadata.fromJson(Map<String, dynamic> json) => _$VoiceMetadataFromJson(json);
}
