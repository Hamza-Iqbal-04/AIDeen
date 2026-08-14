// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'character_card_v2_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CharacterCardV2DtoImpl _$$CharacterCardV2DtoImplFromJson(
  Map<String, dynamic> json,
) => _$CharacterCardV2DtoImpl(
  spec: json['spec'] as String? ?? 'chara_card_v2',
  spec_version: json['spec_version'] as String? ?? '2.0',
  data: CharacterCardV2DataDto.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$$CharacterCardV2DtoImplToJson(
  _$CharacterCardV2DtoImpl instance,
) => <String, dynamic>{
  'spec': instance.spec,
  'spec_version': instance.spec_version,
  'data': instance.data,
};

_$CharacterCardV2DataDtoImpl _$$CharacterCardV2DataDtoImplFromJson(
  Map<String, dynamic> json,
) => _$CharacterCardV2DataDtoImpl(
  name: json['name'] as String,
  description: json['description'] as String? ?? '',
  personality: json['personality'] as String? ?? '',
  scenario: json['scenario'] as String? ?? '',
  first_mes: json['first_mes'] as String? ?? '',
  mes_example: json['mes_example'] as String? ?? '',
  creator_notes: json['creator_notes'] as String? ?? '',
  system_prompt: json['system_prompt'] as String? ?? '',
  post_history_instructions: json['post_history_instructions'] as String? ?? '',
  alternate_greetings:
      (json['alternate_greetings'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  extensions: json['extensions'] as Map<String, dynamic>? ?? const {},
);

Map<String, dynamic> _$$CharacterCardV2DataDtoImplToJson(
  _$CharacterCardV2DataDtoImpl instance,
) => <String, dynamic>{
  'name': instance.name,
  'description': instance.description,
  'personality': instance.personality,
  'scenario': instance.scenario,
  'first_mes': instance.first_mes,
  'mes_example': instance.mes_example,
  'creator_notes': instance.creator_notes,
  'system_prompt': instance.system_prompt,
  'post_history_instructions': instance.post_history_instructions,
  'alternate_greetings': instance.alternate_greetings,
  'tags': instance.tags,
  'extensions': instance.extensions,
};
