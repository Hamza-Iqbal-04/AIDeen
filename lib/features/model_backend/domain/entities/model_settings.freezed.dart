// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'model_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ModelSettings _$ModelSettingsFromJson(Map<String, dynamic> json) {
  return _ModelSettings.fromJson(json);
}

/// @nodoc
mixin _$ModelSettings {
  int get contextSize => throw _privateConstructorUsedError;
  int get threads => throw _privateConstructorUsedError;
  int get batchSize => throw _privateConstructorUsedError;
  int get gpuLayers => throw _privateConstructorUsedError;
  double? get ropeFreqBase => throw _privateConstructorUsedError;
  double? get ropeFreqScale => throw _privateConstructorUsedError;

  /// Serializes this ModelSettings to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ModelSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ModelSettingsCopyWith<ModelSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ModelSettingsCopyWith<$Res> {
  factory $ModelSettingsCopyWith(
    ModelSettings value,
    $Res Function(ModelSettings) then,
  ) = _$ModelSettingsCopyWithImpl<$Res, ModelSettings>;
  @useResult
  $Res call({
    int contextSize,
    int threads,
    int batchSize,
    int gpuLayers,
    double? ropeFreqBase,
    double? ropeFreqScale,
  });
}

/// @nodoc
class _$ModelSettingsCopyWithImpl<$Res, $Val extends ModelSettings>
    implements $ModelSettingsCopyWith<$Res> {
  _$ModelSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ModelSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? contextSize = null,
    Object? threads = null,
    Object? batchSize = null,
    Object? gpuLayers = null,
    Object? ropeFreqBase = freezed,
    Object? ropeFreqScale = freezed,
  }) {
    return _then(
      _value.copyWith(
            contextSize: null == contextSize
                ? _value.contextSize
                : contextSize // ignore: cast_nullable_to_non_nullable
                      as int,
            threads: null == threads
                ? _value.threads
                : threads // ignore: cast_nullable_to_non_nullable
                      as int,
            batchSize: null == batchSize
                ? _value.batchSize
                : batchSize // ignore: cast_nullable_to_non_nullable
                      as int,
            gpuLayers: null == gpuLayers
                ? _value.gpuLayers
                : gpuLayers // ignore: cast_nullable_to_non_nullable
                      as int,
            ropeFreqBase: freezed == ropeFreqBase
                ? _value.ropeFreqBase
                : ropeFreqBase // ignore: cast_nullable_to_non_nullable
                      as double?,
            ropeFreqScale: freezed == ropeFreqScale
                ? _value.ropeFreqScale
                : ropeFreqScale // ignore: cast_nullable_to_non_nullable
                      as double?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ModelSettingsImplCopyWith<$Res>
    implements $ModelSettingsCopyWith<$Res> {
  factory _$$ModelSettingsImplCopyWith(
    _$ModelSettingsImpl value,
    $Res Function(_$ModelSettingsImpl) then,
  ) = __$$ModelSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int contextSize,
    int threads,
    int batchSize,
    int gpuLayers,
    double? ropeFreqBase,
    double? ropeFreqScale,
  });
}

/// @nodoc
class __$$ModelSettingsImplCopyWithImpl<$Res>
    extends _$ModelSettingsCopyWithImpl<$Res, _$ModelSettingsImpl>
    implements _$$ModelSettingsImplCopyWith<$Res> {
  __$$ModelSettingsImplCopyWithImpl(
    _$ModelSettingsImpl _value,
    $Res Function(_$ModelSettingsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ModelSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? contextSize = null,
    Object? threads = null,
    Object? batchSize = null,
    Object? gpuLayers = null,
    Object? ropeFreqBase = freezed,
    Object? ropeFreqScale = freezed,
  }) {
    return _then(
      _$ModelSettingsImpl(
        contextSize: null == contextSize
            ? _value.contextSize
            : contextSize // ignore: cast_nullable_to_non_nullable
                  as int,
        threads: null == threads
            ? _value.threads
            : threads // ignore: cast_nullable_to_non_nullable
                  as int,
        batchSize: null == batchSize
            ? _value.batchSize
            : batchSize // ignore: cast_nullable_to_non_nullable
                  as int,
        gpuLayers: null == gpuLayers
            ? _value.gpuLayers
            : gpuLayers // ignore: cast_nullable_to_non_nullable
                  as int,
        ropeFreqBase: freezed == ropeFreqBase
            ? _value.ropeFreqBase
            : ropeFreqBase // ignore: cast_nullable_to_non_nullable
                  as double?,
        ropeFreqScale: freezed == ropeFreqScale
            ? _value.ropeFreqScale
            : ropeFreqScale // ignore: cast_nullable_to_non_nullable
                  as double?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ModelSettingsImpl implements _ModelSettings {
  const _$ModelSettingsImpl({
    this.contextSize = AppConstants.defaultContextSize,
    this.threads = AppConstants.defaultThreads,
    this.batchSize = AppConstants.defaultBatchSize,
    this.gpuLayers = AppConstants.defaultGpuLayers,
    this.ropeFreqBase,
    this.ropeFreqScale,
  });

  factory _$ModelSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$ModelSettingsImplFromJson(json);

  @override
  @JsonKey()
  final int contextSize;
  @override
  @JsonKey()
  final int threads;
  @override
  @JsonKey()
  final int batchSize;
  @override
  @JsonKey()
  final int gpuLayers;
  @override
  final double? ropeFreqBase;
  @override
  final double? ropeFreqScale;

  @override
  String toString() {
    return 'ModelSettings(contextSize: $contextSize, threads: $threads, batchSize: $batchSize, gpuLayers: $gpuLayers, ropeFreqBase: $ropeFreqBase, ropeFreqScale: $ropeFreqScale)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ModelSettingsImpl &&
            (identical(other.contextSize, contextSize) ||
                other.contextSize == contextSize) &&
            (identical(other.threads, threads) || other.threads == threads) &&
            (identical(other.batchSize, batchSize) ||
                other.batchSize == batchSize) &&
            (identical(other.gpuLayers, gpuLayers) ||
                other.gpuLayers == gpuLayers) &&
            (identical(other.ropeFreqBase, ropeFreqBase) ||
                other.ropeFreqBase == ropeFreqBase) &&
            (identical(other.ropeFreqScale, ropeFreqScale) ||
                other.ropeFreqScale == ropeFreqScale));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    contextSize,
    threads,
    batchSize,
    gpuLayers,
    ropeFreqBase,
    ropeFreqScale,
  );

  /// Create a copy of ModelSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ModelSettingsImplCopyWith<_$ModelSettingsImpl> get copyWith =>
      __$$ModelSettingsImplCopyWithImpl<_$ModelSettingsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ModelSettingsImplToJson(this);
  }
}

abstract class _ModelSettings implements ModelSettings {
  const factory _ModelSettings({
    final int contextSize,
    final int threads,
    final int batchSize,
    final int gpuLayers,
    final double? ropeFreqBase,
    final double? ropeFreqScale,
  }) = _$ModelSettingsImpl;

  factory _ModelSettings.fromJson(Map<String, dynamic> json) =
      _$ModelSettingsImpl.fromJson;

  @override
  int get contextSize;
  @override
  int get threads;
  @override
  int get batchSize;
  @override
  int get gpuLayers;
  @override
  double? get ropeFreqBase;
  @override
  double? get ropeFreqScale;

  /// Create a copy of ModelSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ModelSettingsImplCopyWith<_$ModelSettingsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
