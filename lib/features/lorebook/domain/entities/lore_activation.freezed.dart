// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lore_activation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

LoreActivation _$LoreActivationFromJson(Map<String, dynamic> json) {
  return _LoreActivation.fromJson(json);
}

/// @nodoc
mixin _$LoreActivation {
  LoreEntry get entry => throw _privateConstructorUsedError;
  List<String> get matchedKeywords => throw _privateConstructorUsedError;
  int get tokensConsumed => throw _privateConstructorUsedError;
  bool get isExcluded => throw _privateConstructorUsedError;
  String get exclusionReason => throw _privateConstructorUsedError;

  /// Serializes this LoreActivation to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LoreActivation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoreActivationCopyWith<LoreActivation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LoreActivationCopyWith<$Res> {
  factory $LoreActivationCopyWith(
    LoreActivation value,
    $Res Function(LoreActivation) then,
  ) = _$LoreActivationCopyWithImpl<$Res, LoreActivation>;
  @useResult
  $Res call({
    LoreEntry entry,
    List<String> matchedKeywords,
    int tokensConsumed,
    bool isExcluded,
    String exclusionReason,
  });

  $LoreEntryCopyWith<$Res> get entry;
}

/// @nodoc
class _$LoreActivationCopyWithImpl<$Res, $Val extends LoreActivation>
    implements $LoreActivationCopyWith<$Res> {
  _$LoreActivationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LoreActivation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? entry = null,
    Object? matchedKeywords = null,
    Object? tokensConsumed = null,
    Object? isExcluded = null,
    Object? exclusionReason = null,
  }) {
    return _then(
      _value.copyWith(
            entry: null == entry
                ? _value.entry
                : entry // ignore: cast_nullable_to_non_nullable
                      as LoreEntry,
            matchedKeywords: null == matchedKeywords
                ? _value.matchedKeywords
                : matchedKeywords // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            tokensConsumed: null == tokensConsumed
                ? _value.tokensConsumed
                : tokensConsumed // ignore: cast_nullable_to_non_nullable
                      as int,
            isExcluded: null == isExcluded
                ? _value.isExcluded
                : isExcluded // ignore: cast_nullable_to_non_nullable
                      as bool,
            exclusionReason: null == exclusionReason
                ? _value.exclusionReason
                : exclusionReason // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }

  /// Create a copy of LoreActivation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LoreEntryCopyWith<$Res> get entry {
    return $LoreEntryCopyWith<$Res>(_value.entry, (value) {
      return _then(_value.copyWith(entry: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$LoreActivationImplCopyWith<$Res>
    implements $LoreActivationCopyWith<$Res> {
  factory _$$LoreActivationImplCopyWith(
    _$LoreActivationImpl value,
    $Res Function(_$LoreActivationImpl) then,
  ) = __$$LoreActivationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    LoreEntry entry,
    List<String> matchedKeywords,
    int tokensConsumed,
    bool isExcluded,
    String exclusionReason,
  });

  @override
  $LoreEntryCopyWith<$Res> get entry;
}

/// @nodoc
class __$$LoreActivationImplCopyWithImpl<$Res>
    extends _$LoreActivationCopyWithImpl<$Res, _$LoreActivationImpl>
    implements _$$LoreActivationImplCopyWith<$Res> {
  __$$LoreActivationImplCopyWithImpl(
    _$LoreActivationImpl _value,
    $Res Function(_$LoreActivationImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of LoreActivation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? entry = null,
    Object? matchedKeywords = null,
    Object? tokensConsumed = null,
    Object? isExcluded = null,
    Object? exclusionReason = null,
  }) {
    return _then(
      _$LoreActivationImpl(
        entry: null == entry
            ? _value.entry
            : entry // ignore: cast_nullable_to_non_nullable
                  as LoreEntry,
        matchedKeywords: null == matchedKeywords
            ? _value._matchedKeywords
            : matchedKeywords // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        tokensConsumed: null == tokensConsumed
            ? _value.tokensConsumed
            : tokensConsumed // ignore: cast_nullable_to_non_nullable
                  as int,
        isExcluded: null == isExcluded
            ? _value.isExcluded
            : isExcluded // ignore: cast_nullable_to_non_nullable
                  as bool,
        exclusionReason: null == exclusionReason
            ? _value.exclusionReason
            : exclusionReason // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$LoreActivationImpl implements _LoreActivation {
  const _$LoreActivationImpl({
    required this.entry,
    required final List<String> matchedKeywords,
    required this.tokensConsumed,
    required this.isExcluded,
    required this.exclusionReason,
  }) : _matchedKeywords = matchedKeywords;

  factory _$LoreActivationImpl.fromJson(Map<String, dynamic> json) =>
      _$$LoreActivationImplFromJson(json);

  @override
  final LoreEntry entry;
  final List<String> _matchedKeywords;
  @override
  List<String> get matchedKeywords {
    if (_matchedKeywords is EqualUnmodifiableListView) return _matchedKeywords;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_matchedKeywords);
  }

  @override
  final int tokensConsumed;
  @override
  final bool isExcluded;
  @override
  final String exclusionReason;

  @override
  String toString() {
    return 'LoreActivation(entry: $entry, matchedKeywords: $matchedKeywords, tokensConsumed: $tokensConsumed, isExcluded: $isExcluded, exclusionReason: $exclusionReason)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoreActivationImpl &&
            (identical(other.entry, entry) || other.entry == entry) &&
            const DeepCollectionEquality().equals(
              other._matchedKeywords,
              _matchedKeywords,
            ) &&
            (identical(other.tokensConsumed, tokensConsumed) ||
                other.tokensConsumed == tokensConsumed) &&
            (identical(other.isExcluded, isExcluded) ||
                other.isExcluded == isExcluded) &&
            (identical(other.exclusionReason, exclusionReason) ||
                other.exclusionReason == exclusionReason));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    entry,
    const DeepCollectionEquality().hash(_matchedKeywords),
    tokensConsumed,
    isExcluded,
    exclusionReason,
  );

  /// Create a copy of LoreActivation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoreActivationImplCopyWith<_$LoreActivationImpl> get copyWith =>
      __$$LoreActivationImplCopyWithImpl<_$LoreActivationImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$LoreActivationImplToJson(this);
  }
}

abstract class _LoreActivation implements LoreActivation {
  const factory _LoreActivation({
    required final LoreEntry entry,
    required final List<String> matchedKeywords,
    required final int tokensConsumed,
    required final bool isExcluded,
    required final String exclusionReason,
  }) = _$LoreActivationImpl;

  factory _LoreActivation.fromJson(Map<String, dynamic> json) =
      _$LoreActivationImpl.fromJson;

  @override
  LoreEntry get entry;
  @override
  List<String> get matchedKeywords;
  @override
  int get tokensConsumed;
  @override
  bool get isExcluded;
  @override
  String get exclusionReason;

  /// Create a copy of LoreActivation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoreActivationImplCopyWith<_$LoreActivationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
