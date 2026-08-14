// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_metadata.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$VoiceMetadataImpl _$$VoiceMetadataImplFromJson(Map<String, dynamic> json) =>
    _$VoiceMetadataImpl(
      gender: json['gender'] as String?,
      ageGroup: json['ageGroup'] as String?,
      language: json['language'] as String?,
      accent: json['accent'] as String?,
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
    );

Map<String, dynamic> _$$VoiceMetadataImplToJson(_$VoiceMetadataImpl instance) =>
    <String, dynamic>{
      'gender': instance.gender,
      'ageGroup': instance.ageGroup,
      'language': instance.language,
      'accent': instance.accent,
      'tags': instance.tags,
    };
