// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_playback_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$VoicePlaybackSettingsImpl _$$VoicePlaybackSettingsImplFromJson(
  Map<String, dynamic> json,
) => _$VoicePlaybackSettingsImpl(
  autoPlay: json['autoPlay'] as bool?,
  speed: (json['speed'] as num?)?.toDouble(),
  volume: (json['volume'] as num?)?.toDouble(),
  skipRoleplayNarration: json['skipRoleplayNarration'] as bool?,
);

Map<String, dynamic> _$$VoicePlaybackSettingsImplToJson(
  _$VoicePlaybackSettingsImpl instance,
) => <String, dynamic>{
  'autoPlay': instance.autoPlay,
  'speed': instance.speed,
  'volume': instance.volume,
  'skipRoleplayNarration': instance.skipRoleplayNarration,
};
