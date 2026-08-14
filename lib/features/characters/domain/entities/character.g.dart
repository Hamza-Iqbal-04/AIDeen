// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'character.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CharacterImpl _$$CharacterImplFromJson(Map<String, dynamic> json) =>
    _$CharacterImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      personality: json['personality'] as String,
      scenario: json['scenario'] as String,
      greetings: (json['greetings'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      exampleMessages: json['exampleMessages'] as String,
      creatorNotes: json['creatorNotes'] as String,
      systemPrompt: json['systemPrompt'] as String,
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      enableOnlineImages: json['enableOnlineImages'] as bool? ?? false,
      universe: json['universe'] as String? ?? '',
      mediaType: json['mediaType'] as String? ?? 'Other',
      fandomWiki: json['fandomWiki'] as String?,
      voiceId: json['voiceId'] as String?,
      voicePlaybackSettings: json['voicePlaybackSettings'] == null
          ? null
          : VoicePlaybackSettings.fromJson(
              json['voicePlaybackSettings'] as Map<String, dynamic>,
            ),
      postHistoryInstructions: json['postHistoryInstructions'] as String?,
      depthPrompt: json['depthPrompt'] as String?,
      depthPromptDepth: (json['depthPromptDepth'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$CharacterImplToJson(_$CharacterImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'personality': instance.personality,
      'scenario': instance.scenario,
      'greetings': instance.greetings,
      'exampleMessages': instance.exampleMessages,
      'creatorNotes': instance.creatorNotes,
      'systemPrompt': instance.systemPrompt,
      'tags': instance.tags,
      'enableOnlineImages': instance.enableOnlineImages,
      'universe': instance.universe,
      'mediaType': instance.mediaType,
      'fandomWiki': instance.fandomWiki,
      'voiceId': instance.voiceId,
      'voicePlaybackSettings': instance.voicePlaybackSettings,
      'postHistoryInstructions': instance.postHistoryInstructions,
      'depthPrompt': instance.depthPrompt,
      'depthPromptDepth': instance.depthPromptDepth,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
