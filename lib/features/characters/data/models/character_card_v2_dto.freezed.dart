// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'character_card_v2_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

CharacterCardV2Dto _$CharacterCardV2DtoFromJson(Map<String, dynamic> json) {
  return _CharacterCardV2Dto.fromJson(json);
}

/// @nodoc
mixin _$CharacterCardV2Dto {
  String get spec => throw _privateConstructorUsedError;
  String get spec_version => throw _privateConstructorUsedError;
  CharacterCardV2DataDto get data => throw _privateConstructorUsedError;

  /// Serializes this CharacterCardV2Dto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CharacterCardV2Dto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CharacterCardV2DtoCopyWith<CharacterCardV2Dto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CharacterCardV2DtoCopyWith<$Res> {
  factory $CharacterCardV2DtoCopyWith(
    CharacterCardV2Dto value,
    $Res Function(CharacterCardV2Dto) then,
  ) = _$CharacterCardV2DtoCopyWithImpl<$Res, CharacterCardV2Dto>;
  @useResult
  $Res call({String spec, String spec_version, CharacterCardV2DataDto data});

  $CharacterCardV2DataDtoCopyWith<$Res> get data;
}

/// @nodoc
class _$CharacterCardV2DtoCopyWithImpl<$Res, $Val extends CharacterCardV2Dto>
    implements $CharacterCardV2DtoCopyWith<$Res> {
  _$CharacterCardV2DtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CharacterCardV2Dto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? spec = null,
    Object? spec_version = null,
    Object? data = null,
  }) {
    return _then(
      _value.copyWith(
            spec: null == spec
                ? _value.spec
                : spec // ignore: cast_nullable_to_non_nullable
                      as String,
            spec_version: null == spec_version
                ? _value.spec_version
                : spec_version // ignore: cast_nullable_to_non_nullable
                      as String,
            data: null == data
                ? _value.data
                : data // ignore: cast_nullable_to_non_nullable
                      as CharacterCardV2DataDto,
          )
          as $Val,
    );
  }

  /// Create a copy of CharacterCardV2Dto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CharacterCardV2DataDtoCopyWith<$Res> get data {
    return $CharacterCardV2DataDtoCopyWith<$Res>(_value.data, (value) {
      return _then(_value.copyWith(data: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$CharacterCardV2DtoImplCopyWith<$Res>
    implements $CharacterCardV2DtoCopyWith<$Res> {
  factory _$$CharacterCardV2DtoImplCopyWith(
    _$CharacterCardV2DtoImpl value,
    $Res Function(_$CharacterCardV2DtoImpl) then,
  ) = __$$CharacterCardV2DtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String spec, String spec_version, CharacterCardV2DataDto data});

  @override
  $CharacterCardV2DataDtoCopyWith<$Res> get data;
}

/// @nodoc
class __$$CharacterCardV2DtoImplCopyWithImpl<$Res>
    extends _$CharacterCardV2DtoCopyWithImpl<$Res, _$CharacterCardV2DtoImpl>
    implements _$$CharacterCardV2DtoImplCopyWith<$Res> {
  __$$CharacterCardV2DtoImplCopyWithImpl(
    _$CharacterCardV2DtoImpl _value,
    $Res Function(_$CharacterCardV2DtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CharacterCardV2Dto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? spec = null,
    Object? spec_version = null,
    Object? data = null,
  }) {
    return _then(
      _$CharacterCardV2DtoImpl(
        spec: null == spec
            ? _value.spec
            : spec // ignore: cast_nullable_to_non_nullable
                  as String,
        spec_version: null == spec_version
            ? _value.spec_version
            : spec_version // ignore: cast_nullable_to_non_nullable
                  as String,
        data: null == data
            ? _value.data
            : data // ignore: cast_nullable_to_non_nullable
                  as CharacterCardV2DataDto,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CharacterCardV2DtoImpl implements _CharacterCardV2Dto {
  const _$CharacterCardV2DtoImpl({
    this.spec = 'chara_card_v2',
    this.spec_version = '2.0',
    required this.data,
  });

  factory _$CharacterCardV2DtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$CharacterCardV2DtoImplFromJson(json);

  @override
  @JsonKey()
  final String spec;
  @override
  @JsonKey()
  final String spec_version;
  @override
  final CharacterCardV2DataDto data;

  @override
  String toString() {
    return 'CharacterCardV2Dto(spec: $spec, spec_version: $spec_version, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CharacterCardV2DtoImpl &&
            (identical(other.spec, spec) || other.spec == spec) &&
            (identical(other.spec_version, spec_version) ||
                other.spec_version == spec_version) &&
            (identical(other.data, data) || other.data == data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, spec, spec_version, data);

  /// Create a copy of CharacterCardV2Dto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CharacterCardV2DtoImplCopyWith<_$CharacterCardV2DtoImpl> get copyWith =>
      __$$CharacterCardV2DtoImplCopyWithImpl<_$CharacterCardV2DtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$CharacterCardV2DtoImplToJson(this);
  }
}

abstract class _CharacterCardV2Dto implements CharacterCardV2Dto {
  const factory _CharacterCardV2Dto({
    final String spec,
    final String spec_version,
    required final CharacterCardV2DataDto data,
  }) = _$CharacterCardV2DtoImpl;

  factory _CharacterCardV2Dto.fromJson(Map<String, dynamic> json) =
      _$CharacterCardV2DtoImpl.fromJson;

  @override
  String get spec;
  @override
  String get spec_version;
  @override
  CharacterCardV2DataDto get data;

  /// Create a copy of CharacterCardV2Dto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CharacterCardV2DtoImplCopyWith<_$CharacterCardV2DtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CharacterCardV2DataDto _$CharacterCardV2DataDtoFromJson(
  Map<String, dynamic> json,
) {
  return _CharacterCardV2DataDto.fromJson(json);
}

/// @nodoc
mixin _$CharacterCardV2DataDto {
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get personality => throw _privateConstructorUsedError;
  String get scenario => throw _privateConstructorUsedError;
  String get first_mes => throw _privateConstructorUsedError;
  String get mes_example => throw _privateConstructorUsedError;
  String get creator_notes => throw _privateConstructorUsedError;
  String get system_prompt => throw _privateConstructorUsedError;
  String get post_history_instructions => throw _privateConstructorUsedError;
  List<String> get alternate_greetings => throw _privateConstructorUsedError;
  List<String> get tags => throw _privateConstructorUsedError;
  Map<String, dynamic> get extensions => throw _privateConstructorUsedError;

  /// Serializes this CharacterCardV2DataDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CharacterCardV2DataDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CharacterCardV2DataDtoCopyWith<CharacterCardV2DataDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CharacterCardV2DataDtoCopyWith<$Res> {
  factory $CharacterCardV2DataDtoCopyWith(
    CharacterCardV2DataDto value,
    $Res Function(CharacterCardV2DataDto) then,
  ) = _$CharacterCardV2DataDtoCopyWithImpl<$Res, CharacterCardV2DataDto>;
  @useResult
  $Res call({
    String name,
    String description,
    String personality,
    String scenario,
    String first_mes,
    String mes_example,
    String creator_notes,
    String system_prompt,
    String post_history_instructions,
    List<String> alternate_greetings,
    List<String> tags,
    Map<String, dynamic> extensions,
  });
}

/// @nodoc
class _$CharacterCardV2DataDtoCopyWithImpl<
  $Res,
  $Val extends CharacterCardV2DataDto
>
    implements $CharacterCardV2DataDtoCopyWith<$Res> {
  _$CharacterCardV2DataDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CharacterCardV2DataDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? description = null,
    Object? personality = null,
    Object? scenario = null,
    Object? first_mes = null,
    Object? mes_example = null,
    Object? creator_notes = null,
    Object? system_prompt = null,
    Object? post_history_instructions = null,
    Object? alternate_greetings = null,
    Object? tags = null,
    Object? extensions = null,
  }) {
    return _then(
      _value.copyWith(
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            personality: null == personality
                ? _value.personality
                : personality // ignore: cast_nullable_to_non_nullable
                      as String,
            scenario: null == scenario
                ? _value.scenario
                : scenario // ignore: cast_nullable_to_non_nullable
                      as String,
            first_mes: null == first_mes
                ? _value.first_mes
                : first_mes // ignore: cast_nullable_to_non_nullable
                      as String,
            mes_example: null == mes_example
                ? _value.mes_example
                : mes_example // ignore: cast_nullable_to_non_nullable
                      as String,
            creator_notes: null == creator_notes
                ? _value.creator_notes
                : creator_notes // ignore: cast_nullable_to_non_nullable
                      as String,
            system_prompt: null == system_prompt
                ? _value.system_prompt
                : system_prompt // ignore: cast_nullable_to_non_nullable
                      as String,
            post_history_instructions: null == post_history_instructions
                ? _value.post_history_instructions
                : post_history_instructions // ignore: cast_nullable_to_non_nullable
                      as String,
            alternate_greetings: null == alternate_greetings
                ? _value.alternate_greetings
                : alternate_greetings // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            tags: null == tags
                ? _value.tags
                : tags // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            extensions: null == extensions
                ? _value.extensions
                : extensions // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CharacterCardV2DataDtoImplCopyWith<$Res>
    implements $CharacterCardV2DataDtoCopyWith<$Res> {
  factory _$$CharacterCardV2DataDtoImplCopyWith(
    _$CharacterCardV2DataDtoImpl value,
    $Res Function(_$CharacterCardV2DataDtoImpl) then,
  ) = __$$CharacterCardV2DataDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String name,
    String description,
    String personality,
    String scenario,
    String first_mes,
    String mes_example,
    String creator_notes,
    String system_prompt,
    String post_history_instructions,
    List<String> alternate_greetings,
    List<String> tags,
    Map<String, dynamic> extensions,
  });
}

/// @nodoc
class __$$CharacterCardV2DataDtoImplCopyWithImpl<$Res>
    extends
        _$CharacterCardV2DataDtoCopyWithImpl<$Res, _$CharacterCardV2DataDtoImpl>
    implements _$$CharacterCardV2DataDtoImplCopyWith<$Res> {
  __$$CharacterCardV2DataDtoImplCopyWithImpl(
    _$CharacterCardV2DataDtoImpl _value,
    $Res Function(_$CharacterCardV2DataDtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CharacterCardV2DataDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? description = null,
    Object? personality = null,
    Object? scenario = null,
    Object? first_mes = null,
    Object? mes_example = null,
    Object? creator_notes = null,
    Object? system_prompt = null,
    Object? post_history_instructions = null,
    Object? alternate_greetings = null,
    Object? tags = null,
    Object? extensions = null,
  }) {
    return _then(
      _$CharacterCardV2DataDtoImpl(
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        personality: null == personality
            ? _value.personality
            : personality // ignore: cast_nullable_to_non_nullable
                  as String,
        scenario: null == scenario
            ? _value.scenario
            : scenario // ignore: cast_nullable_to_non_nullable
                  as String,
        first_mes: null == first_mes
            ? _value.first_mes
            : first_mes // ignore: cast_nullable_to_non_nullable
                  as String,
        mes_example: null == mes_example
            ? _value.mes_example
            : mes_example // ignore: cast_nullable_to_non_nullable
                  as String,
        creator_notes: null == creator_notes
            ? _value.creator_notes
            : creator_notes // ignore: cast_nullable_to_non_nullable
                  as String,
        system_prompt: null == system_prompt
            ? _value.system_prompt
            : system_prompt // ignore: cast_nullable_to_non_nullable
                  as String,
        post_history_instructions: null == post_history_instructions
            ? _value.post_history_instructions
            : post_history_instructions // ignore: cast_nullable_to_non_nullable
                  as String,
        alternate_greetings: null == alternate_greetings
            ? _value._alternate_greetings
            : alternate_greetings // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        tags: null == tags
            ? _value._tags
            : tags // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        extensions: null == extensions
            ? _value._extensions
            : extensions // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CharacterCardV2DataDtoImpl implements _CharacterCardV2DataDto {
  const _$CharacterCardV2DataDtoImpl({
    required this.name,
    this.description = '',
    this.personality = '',
    this.scenario = '',
    this.first_mes = '',
    this.mes_example = '',
    this.creator_notes = '',
    this.system_prompt = '',
    this.post_history_instructions = '',
    final List<String> alternate_greetings = const [],
    final List<String> tags = const [],
    final Map<String, dynamic> extensions = const {},
  }) : _alternate_greetings = alternate_greetings,
       _tags = tags,
       _extensions = extensions;

  factory _$CharacterCardV2DataDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$CharacterCardV2DataDtoImplFromJson(json);

  @override
  final String name;
  @override
  @JsonKey()
  final String description;
  @override
  @JsonKey()
  final String personality;
  @override
  @JsonKey()
  final String scenario;
  @override
  @JsonKey()
  final String first_mes;
  @override
  @JsonKey()
  final String mes_example;
  @override
  @JsonKey()
  final String creator_notes;
  @override
  @JsonKey()
  final String system_prompt;
  @override
  @JsonKey()
  final String post_history_instructions;
  final List<String> _alternate_greetings;
  @override
  @JsonKey()
  List<String> get alternate_greetings {
    if (_alternate_greetings is EqualUnmodifiableListView)
      return _alternate_greetings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_alternate_greetings);
  }

  final List<String> _tags;
  @override
  @JsonKey()
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  final Map<String, dynamic> _extensions;
  @override
  @JsonKey()
  Map<String, dynamic> get extensions {
    if (_extensions is EqualUnmodifiableMapView) return _extensions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_extensions);
  }

  @override
  String toString() {
    return 'CharacterCardV2DataDto(name: $name, description: $description, personality: $personality, scenario: $scenario, first_mes: $first_mes, mes_example: $mes_example, creator_notes: $creator_notes, system_prompt: $system_prompt, post_history_instructions: $post_history_instructions, alternate_greetings: $alternate_greetings, tags: $tags, extensions: $extensions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CharacterCardV2DataDtoImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.personality, personality) ||
                other.personality == personality) &&
            (identical(other.scenario, scenario) ||
                other.scenario == scenario) &&
            (identical(other.first_mes, first_mes) ||
                other.first_mes == first_mes) &&
            (identical(other.mes_example, mes_example) ||
                other.mes_example == mes_example) &&
            (identical(other.creator_notes, creator_notes) ||
                other.creator_notes == creator_notes) &&
            (identical(other.system_prompt, system_prompt) ||
                other.system_prompt == system_prompt) &&
            (identical(
                  other.post_history_instructions,
                  post_history_instructions,
                ) ||
                other.post_history_instructions == post_history_instructions) &&
            const DeepCollectionEquality().equals(
              other._alternate_greetings,
              _alternate_greetings,
            ) &&
            const DeepCollectionEquality().equals(other._tags, _tags) &&
            const DeepCollectionEquality().equals(
              other._extensions,
              _extensions,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    name,
    description,
    personality,
    scenario,
    first_mes,
    mes_example,
    creator_notes,
    system_prompt,
    post_history_instructions,
    const DeepCollectionEquality().hash(_alternate_greetings),
    const DeepCollectionEquality().hash(_tags),
    const DeepCollectionEquality().hash(_extensions),
  );

  /// Create a copy of CharacterCardV2DataDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CharacterCardV2DataDtoImplCopyWith<_$CharacterCardV2DataDtoImpl>
  get copyWith =>
      __$$CharacterCardV2DataDtoImplCopyWithImpl<_$CharacterCardV2DataDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$CharacterCardV2DataDtoImplToJson(this);
  }
}

abstract class _CharacterCardV2DataDto implements CharacterCardV2DataDto {
  const factory _CharacterCardV2DataDto({
    required final String name,
    final String description,
    final String personality,
    final String scenario,
    final String first_mes,
    final String mes_example,
    final String creator_notes,
    final String system_prompt,
    final String post_history_instructions,
    final List<String> alternate_greetings,
    final List<String> tags,
    final Map<String, dynamic> extensions,
  }) = _$CharacterCardV2DataDtoImpl;

  factory _CharacterCardV2DataDto.fromJson(Map<String, dynamic> json) =
      _$CharacterCardV2DataDtoImpl.fromJson;

  @override
  String get name;
  @override
  String get description;
  @override
  String get personality;
  @override
  String get scenario;
  @override
  String get first_mes;
  @override
  String get mes_example;
  @override
  String get creator_notes;
  @override
  String get system_prompt;
  @override
  String get post_history_instructions;
  @override
  List<String> get alternate_greetings;
  @override
  List<String> get tags;
  @override
  Map<String, dynamic> get extensions;

  /// Create a copy of CharacterCardV2DataDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CharacterCardV2DataDtoImplCopyWith<_$CharacterCardV2DataDtoImpl>
  get copyWith => throw _privateConstructorUsedError;
}
