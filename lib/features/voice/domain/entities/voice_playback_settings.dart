import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_playback_settings.freezed.dart';
part 'voice_playback_settings.g.dart';

@freezed
class VoicePlaybackSettings with _$VoicePlaybackSettings {
  const factory VoicePlaybackSettings({
    bool? autoPlay, // null = use global default
    double? speed, // null = use global default (range 0.5-2.0)
    double? volume, // null = use global default (range 0.0-1.0)
    bool? skipRoleplayNarration, // null = use global default
  }) = _VoicePlaybackSettings;

  factory VoicePlaybackSettings.fromJson(Map<String, dynamic> json) => _$VoicePlaybackSettingsFromJson(json);
}
