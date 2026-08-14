// ignore_for_file: non_constant_identifier_names
import 'package:freezed_annotation/freezed_annotation.dart';

part 'character_card_v2_dto.freezed.dart';
part 'character_card_v2_dto.g.dart';

@freezed
class CharacterCardV2Dto with _$CharacterCardV2Dto {
  const factory CharacterCardV2Dto({
    @Default('chara_card_v2') String spec,
    @Default('2.0') String spec_version,
    required CharacterCardV2DataDto data,
  }) = _CharacterCardV2Dto;

  factory CharacterCardV2Dto.fromJson(Map<String, dynamic> json) => _$CharacterCardV2DtoFromJson(json);
}

@freezed
class CharacterCardV2DataDto with _$CharacterCardV2DataDto {
  const factory CharacterCardV2DataDto({
    required String name,
    @Default('') String description,
    @Default('') String personality,
    @Default('') String scenario,
    @Default('') String first_mes,
    @Default('') String mes_example,
    @Default('') String creator_notes,
    @Default('') String system_prompt,
    @Default('') String post_history_instructions,
    @Default([]) List<String> alternate_greetings,
    @Default([]) List<String> tags,
    @Default({}) Map<String, dynamic> extensions,
  }) = _CharacterCardV2DataDto;

  factory CharacterCardV2DataDto.fromJson(Map<String, dynamic> json) => _$CharacterCardV2DataDtoFromJson(json);
}
