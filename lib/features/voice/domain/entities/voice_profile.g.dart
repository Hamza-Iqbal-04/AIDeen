// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$VoiceProfileImpl _$$VoiceProfileImplFromJson(Map<String, dynamic> json) =>
    _$VoiceProfileImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      referenceAudioPath: json['referenceAudioPath'] as String?,
      referenceTranscript: json['referenceTranscript'] as String,
      previewAudioPath: json['previewAudioPath'] as String?,
      preferredEngineId: json['preferredEngineId'] as String? ?? 'pocket_tts',
      engineVersion: json['engineVersion'] as String? ?? 'q4',
      metadata: json['metadata'] == null
          ? const VoiceMetadata()
          : VoiceMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
      durationSeconds: (json['durationSeconds'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$VoiceProfileImplToJson(_$VoiceProfileImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'referenceAudioPath': instance.referenceAudioPath,
      'referenceTranscript': instance.referenceTranscript,
      'previewAudioPath': instance.previewAudioPath,
      'preferredEngineId': instance.preferredEngineId,
      'engineVersion': instance.engineVersion,
      'metadata': instance.metadata,
      'durationSeconds': instance.durationSeconds,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
