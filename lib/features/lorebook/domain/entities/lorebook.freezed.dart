// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lorebook.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Lorebook _$LorebookFromJson(Map<String, dynamic> json) {
  return _Lorebook.fromJson(json);
}

/// @nodoc
mixin _$Lorebook {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String? get characterId =>
      throw _privateConstructorUsedError; // null represents global lorebook
  bool get enabled => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this Lorebook to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Lorebook
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LorebookCopyWith<Lorebook> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LorebookCopyWith<$Res> {
  factory $LorebookCopyWith(Lorebook value, $Res Function(Lorebook) then) =
      _$LorebookCopyWithImpl<$Res, Lorebook>;
  @useResult
  $Res call({
    String id,
    String name,
    String description,
    String? characterId,
    bool enabled,
    DateTime createdAt,
  });
}

/// @nodoc
class _$LorebookCopyWithImpl<$Res, $Val extends Lorebook>
    implements $LorebookCopyWith<$Res> {
  _$LorebookCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Lorebook
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? characterId = freezed,
    Object? enabled = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            characterId: freezed == characterId
                ? _value.characterId
                : characterId // ignore: cast_nullable_to_non_nullable
                      as String?,
            enabled: null == enabled
                ? _value.enabled
                : enabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$LorebookImplCopyWith<$Res>
    implements $LorebookCopyWith<$Res> {
  factory _$$LorebookImplCopyWith(
    _$LorebookImpl value,
    $Res Function(_$LorebookImpl) then,
  ) = __$$LorebookImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String description,
    String? characterId,
    bool enabled,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$LorebookImplCopyWithImpl<$Res>
    extends _$LorebookCopyWithImpl<$Res, _$LorebookImpl>
    implements _$$LorebookImplCopyWith<$Res> {
  __$$LorebookImplCopyWithImpl(
    _$LorebookImpl _value,
    $Res Function(_$LorebookImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Lorebook
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? characterId = freezed,
    Object? enabled = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$LorebookImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        characterId: freezed == characterId
            ? _value.characterId
            : characterId // ignore: cast_nullable_to_non_nullable
                  as String?,
        enabled: null == enabled
            ? _value.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$LorebookImpl implements _Lorebook {
  const _$LorebookImpl({
    required this.id,
    required this.name,
    required this.description,
    required this.characterId,
    this.enabled = true,
    required this.createdAt,
  });

  factory _$LorebookImpl.fromJson(Map<String, dynamic> json) =>
      _$$LorebookImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final String? characterId;
  // null represents global lorebook
  @override
  @JsonKey()
  final bool enabled;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'Lorebook(id: $id, name: $name, description: $description, characterId: $characterId, enabled: $enabled, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LorebookImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.characterId, characterId) ||
                other.characterId == characterId) &&
            (identical(other.enabled, enabled) || other.enabled == enabled) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    description,
    characterId,
    enabled,
    createdAt,
  );

  /// Create a copy of Lorebook
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LorebookImplCopyWith<_$LorebookImpl> get copyWith =>
      __$$LorebookImplCopyWithImpl<_$LorebookImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LorebookImplToJson(this);
  }
}

abstract class _Lorebook implements Lorebook {
  const factory _Lorebook({
    required final String id,
    required final String name,
    required final String description,
    required final String? characterId,
    final bool enabled,
    required final DateTime createdAt,
  }) = _$LorebookImpl;

  factory _Lorebook.fromJson(Map<String, dynamic> json) =
      _$LorebookImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get description;
  @override
  String? get characterId; // null represents global lorebook
  @override
  bool get enabled;
  @override
  DateTime get createdAt;

  /// Create a copy of Lorebook
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LorebookImplCopyWith<_$LorebookImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
