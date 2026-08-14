// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_metadata.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

VoiceMetadata _$VoiceMetadataFromJson(Map<String, dynamic> json) {
  return _VoiceMetadata.fromJson(json);
}

/// @nodoc
mixin _$VoiceMetadata {
  String? get gender =>
      throw _privateConstructorUsedError; // 'female' | 'male' | 'neutral'
  String? get ageGroup =>
      throw _privateConstructorUsedError; // 'child' | 'young' | 'adult' | 'elderly'
  String? get language =>
      throw _privateConstructorUsedError; // BCP-47 tag e.g. 'en', 'fr-CA'
  String? get accent =>
      throw _privateConstructorUsedError; // free text e.g. 'british', 'texan'
  List<String> get tags => throw _privateConstructorUsedError;

  /// Serializes this VoiceMetadata to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of VoiceMetadata
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $VoiceMetadataCopyWith<VoiceMetadata> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $VoiceMetadataCopyWith<$Res> {
  factory $VoiceMetadataCopyWith(
    VoiceMetadata value,
    $Res Function(VoiceMetadata) then,
  ) = _$VoiceMetadataCopyWithImpl<$Res, VoiceMetadata>;
  @useResult
  $Res call({
    String? gender,
    String? ageGroup,
    String? language,
    String? accent,
    List<String> tags,
  });
}

/// @nodoc
class _$VoiceMetadataCopyWithImpl<$Res, $Val extends VoiceMetadata>
    implements $VoiceMetadataCopyWith<$Res> {
  _$VoiceMetadataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of VoiceMetadata
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? gender = freezed,
    Object? ageGroup = freezed,
    Object? language = freezed,
    Object? accent = freezed,
    Object? tags = null,
  }) {
    return _then(
      _value.copyWith(
            gender: freezed == gender
                ? _value.gender
                : gender // ignore: cast_nullable_to_non_nullable
                      as String?,
            ageGroup: freezed == ageGroup
                ? _value.ageGroup
                : ageGroup // ignore: cast_nullable_to_non_nullable
                      as String?,
            language: freezed == language
                ? _value.language
                : language // ignore: cast_nullable_to_non_nullable
                      as String?,
            accent: freezed == accent
                ? _value.accent
                : accent // ignore: cast_nullable_to_non_nullable
                      as String?,
            tags: null == tags
                ? _value.tags
                : tags // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$VoiceMetadataImplCopyWith<$Res>
    implements $VoiceMetadataCopyWith<$Res> {
  factory _$$VoiceMetadataImplCopyWith(
    _$VoiceMetadataImpl value,
    $Res Function(_$VoiceMetadataImpl) then,
  ) = __$$VoiceMetadataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String? gender,
    String? ageGroup,
    String? language,
    String? accent,
    List<String> tags,
  });
}

/// @nodoc
class __$$VoiceMetadataImplCopyWithImpl<$Res>
    extends _$VoiceMetadataCopyWithImpl<$Res, _$VoiceMetadataImpl>
    implements _$$VoiceMetadataImplCopyWith<$Res> {
  __$$VoiceMetadataImplCopyWithImpl(
    _$VoiceMetadataImpl _value,
    $Res Function(_$VoiceMetadataImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of VoiceMetadata
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? gender = freezed,
    Object? ageGroup = freezed,
    Object? language = freezed,
    Object? accent = freezed,
    Object? tags = null,
  }) {
    return _then(
      _$VoiceMetadataImpl(
        gender: freezed == gender
            ? _value.gender
            : gender // ignore: cast_nullable_to_non_nullable
                  as String?,
        ageGroup: freezed == ageGroup
            ? _value.ageGroup
            : ageGroup // ignore: cast_nullable_to_non_nullable
                  as String?,
        language: freezed == language
            ? _value.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
        accent: freezed == accent
            ? _value.accent
            : accent // ignore: cast_nullable_to_non_nullable
                  as String?,
        tags: null == tags
            ? _value._tags
            : tags // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$VoiceMetadataImpl implements _VoiceMetadata {
  const _$VoiceMetadataImpl({
    this.gender,
    this.ageGroup,
    this.language,
    this.accent,
    final List<String> tags = const [],
  }) : _tags = tags;

  factory _$VoiceMetadataImpl.fromJson(Map<String, dynamic> json) =>
      _$$VoiceMetadataImplFromJson(json);

  @override
  final String? gender;
  // 'female' | 'male' | 'neutral'
  @override
  final String? ageGroup;
  // 'child' | 'young' | 'adult' | 'elderly'
  @override
  final String? language;
  // BCP-47 tag e.g. 'en', 'fr-CA'
  @override
  final String? accent;
  // free text e.g. 'british', 'texan'
  final List<String> _tags;
  // free text e.g. 'british', 'texan'
  @override
  @JsonKey()
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  @override
  String toString() {
    return 'VoiceMetadata(gender: $gender, ageGroup: $ageGroup, language: $language, accent: $accent, tags: $tags)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VoiceMetadataImpl &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.ageGroup, ageGroup) ||
                other.ageGroup == ageGroup) &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.accent, accent) || other.accent == accent) &&
            const DeepCollectionEquality().equals(other._tags, _tags));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    gender,
    ageGroup,
    language,
    accent,
    const DeepCollectionEquality().hash(_tags),
  );

  /// Create a copy of VoiceMetadata
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$VoiceMetadataImplCopyWith<_$VoiceMetadataImpl> get copyWith =>
      __$$VoiceMetadataImplCopyWithImpl<_$VoiceMetadataImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$VoiceMetadataImplToJson(this);
  }
}

abstract class _VoiceMetadata implements VoiceMetadata {
  const factory _VoiceMetadata({
    final String? gender,
    final String? ageGroup,
    final String? language,
    final String? accent,
    final List<String> tags,
  }) = _$VoiceMetadataImpl;

  factory _VoiceMetadata.fromJson(Map<String, dynamic> json) =
      _$VoiceMetadataImpl.fromJson;

  @override
  String? get gender; // 'female' | 'male' | 'neutral'
  @override
  String? get ageGroup; // 'child' | 'young' | 'adult' | 'elderly'
  @override
  String? get language; // BCP-47 tag e.g. 'en', 'fr-CA'
  @override
  String? get accent; // free text e.g. 'british', 'texan'
  @override
  List<String> get tags;

  /// Create a copy of VoiceMetadata
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$VoiceMetadataImplCopyWith<_$VoiceMetadataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
