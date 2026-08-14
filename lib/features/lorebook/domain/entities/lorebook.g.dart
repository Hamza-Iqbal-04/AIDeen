// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lorebook.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LorebookImpl _$$LorebookImplFromJson(Map<String, dynamic> json) =>
    _$LorebookImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      characterId: json['characterId'] as String?,
      enabled: json['enabled'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$LorebookImplToJson(_$LorebookImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'characterId': instance.characterId,
      'enabled': instance.enabled,
      'createdAt': instance.createdAt.toIso8601String(),
    };
