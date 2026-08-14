// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sampling_params.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SamplingParams _$SamplingParamsFromJson(Map<String, dynamic> json) {
  return _SamplingParams.fromJson(json);
}

/// @nodoc
mixin _$SamplingParams {
  int get maxTokens => throw _privateConstructorUsedError;
  double get temperature => throw _privateConstructorUsedError;
  double get topP => throw _privateConstructorUsedError;
  int get topK => throw _privateConstructorUsedError;
  double get minP => throw _privateConstructorUsedError;
  double get repeatPenalty => throw _privateConstructorUsedError;
  int get repeatLastN => throw _privateConstructorUsedError;
  int get mirostat =>
      throw _privateConstructorUsedError; // 0 = disabled, 1 = mirostat, 2 = mirostat v2
  double get mirostatTau => throw _privateConstructorUsedError;
  double get mirostatEta => throw _privateConstructorUsedError;
  int get seed => throw _privateConstructorUsedError;
  String get presetName => throw _privateConstructorUsedError;

  /// Serializes this SamplingParams to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SamplingParams
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SamplingParamsCopyWith<SamplingParams> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SamplingParamsCopyWith<$Res> {
  factory $SamplingParamsCopyWith(
    SamplingParams value,
    $Res Function(SamplingParams) then,
  ) = _$SamplingParamsCopyWithImpl<$Res, SamplingParams>;
  @useResult
  $Res call({
    int maxTokens,
    double temperature,
    double topP,
    int topK,
    double minP,
    double repeatPenalty,
    int repeatLastN,
    int mirostat,
    double mirostatTau,
    double mirostatEta,
    int seed,
    String presetName,
  });
}

/// @nodoc
class _$SamplingParamsCopyWithImpl<$Res, $Val extends SamplingParams>
    implements $SamplingParamsCopyWith<$Res> {
  _$SamplingParamsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SamplingParams
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? maxTokens = null,
    Object? temperature = null,
    Object? topP = null,
    Object? topK = null,
    Object? minP = null,
    Object? repeatPenalty = null,
    Object? repeatLastN = null,
    Object? mirostat = null,
    Object? mirostatTau = null,
    Object? mirostatEta = null,
    Object? seed = null,
    Object? presetName = null,
  }) {
    return _then(
      _value.copyWith(
            maxTokens: null == maxTokens
                ? _value.maxTokens
                : maxTokens // ignore: cast_nullable_to_non_nullable
                      as int,
            temperature: null == temperature
                ? _value.temperature
                : temperature // ignore: cast_nullable_to_non_nullable
                      as double,
            topP: null == topP
                ? _value.topP
                : topP // ignore: cast_nullable_to_non_nullable
                      as double,
            topK: null == topK
                ? _value.topK
                : topK // ignore: cast_nullable_to_non_nullable
                      as int,
            minP: null == minP
                ? _value.minP
                : minP // ignore: cast_nullable_to_non_nullable
                      as double,
            repeatPenalty: null == repeatPenalty
                ? _value.repeatPenalty
                : repeatPenalty // ignore: cast_nullable_to_non_nullable
                      as double,
            repeatLastN: null == repeatLastN
                ? _value.repeatLastN
                : repeatLastN // ignore: cast_nullable_to_non_nullable
                      as int,
            mirostat: null == mirostat
                ? _value.mirostat
                : mirostat // ignore: cast_nullable_to_non_nullable
                      as int,
            mirostatTau: null == mirostatTau
                ? _value.mirostatTau
                : mirostatTau // ignore: cast_nullable_to_non_nullable
                      as double,
            mirostatEta: null == mirostatEta
                ? _value.mirostatEta
                : mirostatEta // ignore: cast_nullable_to_non_nullable
                      as double,
            seed: null == seed
                ? _value.seed
                : seed // ignore: cast_nullable_to_non_nullable
                      as int,
            presetName: null == presetName
                ? _value.presetName
                : presetName // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SamplingParamsImplCopyWith<$Res>
    implements $SamplingParamsCopyWith<$Res> {
  factory _$$SamplingParamsImplCopyWith(
    _$SamplingParamsImpl value,
    $Res Function(_$SamplingParamsImpl) then,
  ) = __$$SamplingParamsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int maxTokens,
    double temperature,
    double topP,
    int topK,
    double minP,
    double repeatPenalty,
    int repeatLastN,
    int mirostat,
    double mirostatTau,
    double mirostatEta,
    int seed,
    String presetName,
  });
}

/// @nodoc
class __$$SamplingParamsImplCopyWithImpl<$Res>
    extends _$SamplingParamsCopyWithImpl<$Res, _$SamplingParamsImpl>
    implements _$$SamplingParamsImplCopyWith<$Res> {
  __$$SamplingParamsImplCopyWithImpl(
    _$SamplingParamsImpl _value,
    $Res Function(_$SamplingParamsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SamplingParams
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? maxTokens = null,
    Object? temperature = null,
    Object? topP = null,
    Object? topK = null,
    Object? minP = null,
    Object? repeatPenalty = null,
    Object? repeatLastN = null,
    Object? mirostat = null,
    Object? mirostatTau = null,
    Object? mirostatEta = null,
    Object? seed = null,
    Object? presetName = null,
  }) {
    return _then(
      _$SamplingParamsImpl(
        maxTokens: null == maxTokens
            ? _value.maxTokens
            : maxTokens // ignore: cast_nullable_to_non_nullable
                  as int,
        temperature: null == temperature
            ? _value.temperature
            : temperature // ignore: cast_nullable_to_non_nullable
                  as double,
        topP: null == topP
            ? _value.topP
            : topP // ignore: cast_nullable_to_non_nullable
                  as double,
        topK: null == topK
            ? _value.topK
            : topK // ignore: cast_nullable_to_non_nullable
                  as int,
        minP: null == minP
            ? _value.minP
            : minP // ignore: cast_nullable_to_non_nullable
                  as double,
        repeatPenalty: null == repeatPenalty
            ? _value.repeatPenalty
            : repeatPenalty // ignore: cast_nullable_to_non_nullable
                  as double,
        repeatLastN: null == repeatLastN
            ? _value.repeatLastN
            : repeatLastN // ignore: cast_nullable_to_non_nullable
                  as int,
        mirostat: null == mirostat
            ? _value.mirostat
            : mirostat // ignore: cast_nullable_to_non_nullable
                  as int,
        mirostatTau: null == mirostatTau
            ? _value.mirostatTau
            : mirostatTau // ignore: cast_nullable_to_non_nullable
                  as double,
        mirostatEta: null == mirostatEta
            ? _value.mirostatEta
            : mirostatEta // ignore: cast_nullable_to_non_nullable
                  as double,
        seed: null == seed
            ? _value.seed
            : seed // ignore: cast_nullable_to_non_nullable
                  as int,
        presetName: null == presetName
            ? _value.presetName
            : presetName // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SamplingParamsImpl implements _SamplingParams {
  const _$SamplingParamsImpl({
    this.maxTokens = 400,
    this.temperature = 0.8,
    this.topP = 0.9,
    this.topK = 40,
    this.minP = 0.05,
    this.repeatPenalty = 1.1,
    this.repeatLastN = 64,
    this.mirostat = 0,
    this.mirostatTau = 5.0,
    this.mirostatEta = 0.1,
    this.seed = -1,
    this.presetName = 'Balanced',
  });

  factory _$SamplingParamsImpl.fromJson(Map<String, dynamic> json) =>
      _$$SamplingParamsImplFromJson(json);

  @override
  @JsonKey()
  final int maxTokens;
  @override
  @JsonKey()
  final double temperature;
  @override
  @JsonKey()
  final double topP;
  @override
  @JsonKey()
  final int topK;
  @override
  @JsonKey()
  final double minP;
  @override
  @JsonKey()
  final double repeatPenalty;
  @override
  @JsonKey()
  final int repeatLastN;
  @override
  @JsonKey()
  final int mirostat;
  // 0 = disabled, 1 = mirostat, 2 = mirostat v2
  @override
  @JsonKey()
  final double mirostatTau;
  @override
  @JsonKey()
  final double mirostatEta;
  @override
  @JsonKey()
  final int seed;
  @override
  @JsonKey()
  final String presetName;

  @override
  String toString() {
    return 'SamplingParams(maxTokens: $maxTokens, temperature: $temperature, topP: $topP, topK: $topK, minP: $minP, repeatPenalty: $repeatPenalty, repeatLastN: $repeatLastN, mirostat: $mirostat, mirostatTau: $mirostatTau, mirostatEta: $mirostatEta, seed: $seed, presetName: $presetName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SamplingParamsImpl &&
            (identical(other.maxTokens, maxTokens) ||
                other.maxTokens == maxTokens) &&
            (identical(other.temperature, temperature) ||
                other.temperature == temperature) &&
            (identical(other.topP, topP) || other.topP == topP) &&
            (identical(other.topK, topK) || other.topK == topK) &&
            (identical(other.minP, minP) || other.minP == minP) &&
            (identical(other.repeatPenalty, repeatPenalty) ||
                other.repeatPenalty == repeatPenalty) &&
            (identical(other.repeatLastN, repeatLastN) ||
                other.repeatLastN == repeatLastN) &&
            (identical(other.mirostat, mirostat) ||
                other.mirostat == mirostat) &&
            (identical(other.mirostatTau, mirostatTau) ||
                other.mirostatTau == mirostatTau) &&
            (identical(other.mirostatEta, mirostatEta) ||
                other.mirostatEta == mirostatEta) &&
            (identical(other.seed, seed) || other.seed == seed) &&
            (identical(other.presetName, presetName) ||
                other.presetName == presetName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    maxTokens,
    temperature,
    topP,
    topK,
    minP,
    repeatPenalty,
    repeatLastN,
    mirostat,
    mirostatTau,
    mirostatEta,
    seed,
    presetName,
  );

  /// Create a copy of SamplingParams
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SamplingParamsImplCopyWith<_$SamplingParamsImpl> get copyWith =>
      __$$SamplingParamsImplCopyWithImpl<_$SamplingParamsImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SamplingParamsImplToJson(this);
  }
}

abstract class _SamplingParams implements SamplingParams {
  const factory _SamplingParams({
    final int maxTokens,
    final double temperature,
    final double topP,
    final int topK,
    final double minP,
    final double repeatPenalty,
    final int repeatLastN,
    final int mirostat,
    final double mirostatTau,
    final double mirostatEta,
    final int seed,
    final String presetName,
  }) = _$SamplingParamsImpl;

  factory _SamplingParams.fromJson(Map<String, dynamic> json) =
      _$SamplingParamsImpl.fromJson;

  @override
  int get maxTokens;
  @override
  double get temperature;
  @override
  double get topP;
  @override
  int get topK;
  @override
  double get minP;
  @override
  double get repeatPenalty;
  @override
  int get repeatLastN;
  @override
  int get mirostat; // 0 = disabled, 1 = mirostat, 2 = mirostat v2
  @override
  double get mirostatTau;
  @override
  double get mirostatEta;
  @override
  int get seed;
  @override
  String get presetName;

  /// Create a copy of SamplingParams
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SamplingParamsImplCopyWith<_$SamplingParamsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
