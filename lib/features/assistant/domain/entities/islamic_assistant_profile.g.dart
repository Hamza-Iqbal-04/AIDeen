// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'islamic_assistant_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$IslamicAssistantProfileImpl _$$IslamicAssistantProfileImplFromJson(
  Map<String, dynamic> json,
) => _$IslamicAssistantProfileImpl(
  id: json['id'] as String,
  displayName: json['displayName'] as String,
  customSystemPrompt: json['customSystemPrompt'] as String?,
  defaultMadhhab: json['defaultMadhhab'] as String,
  perspectiveMode: json['perspectiveMode'] as String,
  citationStyle: json['citationStyle'] as String,
  confidenceMode: json['confidenceMode'] as String,
  responseStyle: json['responseStyle'] as String,
  languagePreference: json['languagePreference'] as String,
  ttsEnabled: json['ttsEnabled'] as bool,
  voiceId: json['voiceId'] as String?,
  voiceSettings: json['voiceSettings'] == null
      ? null
      : VoicePlaybackSettings.fromJson(
          json['voiceSettings'] as Map<String, dynamic>,
        ),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$$IslamicAssistantProfileImplToJson(
  _$IslamicAssistantProfileImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'displayName': instance.displayName,
  'customSystemPrompt': instance.customSystemPrompt,
  'defaultMadhhab': instance.defaultMadhhab,
  'perspectiveMode': instance.perspectiveMode,
  'citationStyle': instance.citationStyle,
  'confidenceMode': instance.confidenceMode,
  'responseStyle': instance.responseStyle,
  'languagePreference': instance.languagePreference,
  'ttsEnabled': instance.ttsEnabled,
  'voiceId': instance.voiceId,
  'voiceSettings': instance.voiceSettings,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
