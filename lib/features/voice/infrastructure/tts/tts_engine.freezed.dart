// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tts_engine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$TtsCapabilities {
  bool get supportsStreaming => throw _privateConstructorUsedError;
  bool get supportsEmotion => throw _privateConstructorUsedError;
  bool get supportsMultipleSpeakers => throw _privateConstructorUsedError;
  bool get supportsVoiceConversion => throw _privateConstructorUsedError;
  bool get supportsSSML => throw _privateConstructorUsedError;

  /// Create a copy of TtsCapabilities
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TtsCapabilitiesCopyWith<TtsCapabilities> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TtsCapabilitiesCopyWith<$Res> {
  factory $TtsCapabilitiesCopyWith(
    TtsCapabilities value,
    $Res Function(TtsCapabilities) then,
  ) = _$TtsCapabilitiesCopyWithImpl<$Res, TtsCapabilities>;
  @useResult
  $Res call({
    bool supportsStreaming,
    bool supportsEmotion,
    bool supportsMultipleSpeakers,
    bool supportsVoiceConversion,
    bool supportsSSML,
  });
}

/// @nodoc
class _$TtsCapabilitiesCopyWithImpl<$Res, $Val extends TtsCapabilities>
    implements $TtsCapabilitiesCopyWith<$Res> {
  _$TtsCapabilitiesCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TtsCapabilities
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? supportsStreaming = null,
    Object? supportsEmotion = null,
    Object? supportsMultipleSpeakers = null,
    Object? supportsVoiceConversion = null,
    Object? supportsSSML = null,
  }) {
    return _then(
      _value.copyWith(
            supportsStreaming: null == supportsStreaming
                ? _value.supportsStreaming
                : supportsStreaming // ignore: cast_nullable_to_non_nullable
                      as bool,
            supportsEmotion: null == supportsEmotion
                ? _value.supportsEmotion
                : supportsEmotion // ignore: cast_nullable_to_non_nullable
                      as bool,
            supportsMultipleSpeakers: null == supportsMultipleSpeakers
                ? _value.supportsMultipleSpeakers
                : supportsMultipleSpeakers // ignore: cast_nullable_to_non_nullable
                      as bool,
            supportsVoiceConversion: null == supportsVoiceConversion
                ? _value.supportsVoiceConversion
                : supportsVoiceConversion // ignore: cast_nullable_to_non_nullable
                      as bool,
            supportsSSML: null == supportsSSML
                ? _value.supportsSSML
                : supportsSSML // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TtsCapabilitiesImplCopyWith<$Res>
    implements $TtsCapabilitiesCopyWith<$Res> {
  factory _$$TtsCapabilitiesImplCopyWith(
    _$TtsCapabilitiesImpl value,
    $Res Function(_$TtsCapabilitiesImpl) then,
  ) = __$$TtsCapabilitiesImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    bool supportsStreaming,
    bool supportsEmotion,
    bool supportsMultipleSpeakers,
    bool supportsVoiceConversion,
    bool supportsSSML,
  });
}

/// @nodoc
class __$$TtsCapabilitiesImplCopyWithImpl<$Res>
    extends _$TtsCapabilitiesCopyWithImpl<$Res, _$TtsCapabilitiesImpl>
    implements _$$TtsCapabilitiesImplCopyWith<$Res> {
  __$$TtsCapabilitiesImplCopyWithImpl(
    _$TtsCapabilitiesImpl _value,
    $Res Function(_$TtsCapabilitiesImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TtsCapabilities
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? supportsStreaming = null,
    Object? supportsEmotion = null,
    Object? supportsMultipleSpeakers = null,
    Object? supportsVoiceConversion = null,
    Object? supportsSSML = null,
  }) {
    return _then(
      _$TtsCapabilitiesImpl(
        supportsStreaming: null == supportsStreaming
            ? _value.supportsStreaming
            : supportsStreaming // ignore: cast_nullable_to_non_nullable
                  as bool,
        supportsEmotion: null == supportsEmotion
            ? _value.supportsEmotion
            : supportsEmotion // ignore: cast_nullable_to_non_nullable
                  as bool,
        supportsMultipleSpeakers: null == supportsMultipleSpeakers
            ? _value.supportsMultipleSpeakers
            : supportsMultipleSpeakers // ignore: cast_nullable_to_non_nullable
                  as bool,
        supportsVoiceConversion: null == supportsVoiceConversion
            ? _value.supportsVoiceConversion
            : supportsVoiceConversion // ignore: cast_nullable_to_non_nullable
                  as bool,
        supportsSSML: null == supportsSSML
            ? _value.supportsSSML
            : supportsSSML // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$TtsCapabilitiesImpl implements _TtsCapabilities {
  const _$TtsCapabilitiesImpl({
    this.supportsStreaming = false,
    this.supportsEmotion = false,
    this.supportsMultipleSpeakers = false,
    this.supportsVoiceConversion = false,
    this.supportsSSML = false,
  });

  @override
  @JsonKey()
  final bool supportsStreaming;
  @override
  @JsonKey()
  final bool supportsEmotion;
  @override
  @JsonKey()
  final bool supportsMultipleSpeakers;
  @override
  @JsonKey()
  final bool supportsVoiceConversion;
  @override
  @JsonKey()
  final bool supportsSSML;

  @override
  String toString() {
    return 'TtsCapabilities(supportsStreaming: $supportsStreaming, supportsEmotion: $supportsEmotion, supportsMultipleSpeakers: $supportsMultipleSpeakers, supportsVoiceConversion: $supportsVoiceConversion, supportsSSML: $supportsSSML)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TtsCapabilitiesImpl &&
            (identical(other.supportsStreaming, supportsStreaming) ||
                other.supportsStreaming == supportsStreaming) &&
            (identical(other.supportsEmotion, supportsEmotion) ||
                other.supportsEmotion == supportsEmotion) &&
            (identical(
                  other.supportsMultipleSpeakers,
                  supportsMultipleSpeakers,
                ) ||
                other.supportsMultipleSpeakers == supportsMultipleSpeakers) &&
            (identical(
                  other.supportsVoiceConversion,
                  supportsVoiceConversion,
                ) ||
                other.supportsVoiceConversion == supportsVoiceConversion) &&
            (identical(other.supportsSSML, supportsSSML) ||
                other.supportsSSML == supportsSSML));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    supportsStreaming,
    supportsEmotion,
    supportsMultipleSpeakers,
    supportsVoiceConversion,
    supportsSSML,
  );

  /// Create a copy of TtsCapabilities
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TtsCapabilitiesImplCopyWith<_$TtsCapabilitiesImpl> get copyWith =>
      __$$TtsCapabilitiesImplCopyWithImpl<_$TtsCapabilitiesImpl>(
        this,
        _$identity,
      );
}

abstract class _TtsCapabilities implements TtsCapabilities {
  const factory _TtsCapabilities({
    final bool supportsStreaming,
    final bool supportsEmotion,
    final bool supportsMultipleSpeakers,
    final bool supportsVoiceConversion,
    final bool supportsSSML,
  }) = _$TtsCapabilitiesImpl;

  @override
  bool get supportsStreaming;
  @override
  bool get supportsEmotion;
  @override
  bool get supportsMultipleSpeakers;
  @override
  bool get supportsVoiceConversion;
  @override
  bool get supportsSSML;

  /// Create a copy of TtsCapabilities
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TtsCapabilitiesImplCopyWith<_$TtsCapabilitiesImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TtsLoadProgress {
  TtsLoadPhase get phase => throw _privateConstructorUsedError;
  double get progress => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;

  /// Create a copy of TtsLoadProgress
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TtsLoadProgressCopyWith<TtsLoadProgress> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TtsLoadProgressCopyWith<$Res> {
  factory $TtsLoadProgressCopyWith(
    TtsLoadProgress value,
    $Res Function(TtsLoadProgress) then,
  ) = _$TtsLoadProgressCopyWithImpl<$Res, TtsLoadProgress>;
  @useResult
  $Res call({TtsLoadPhase phase, double progress, String? errorMessage});
}

/// @nodoc
class _$TtsLoadProgressCopyWithImpl<$Res, $Val extends TtsLoadProgress>
    implements $TtsLoadProgressCopyWith<$Res> {
  _$TtsLoadProgressCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TtsLoadProgress
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? phase = null,
    Object? progress = null,
    Object? errorMessage = freezed,
  }) {
    return _then(
      _value.copyWith(
            phase: null == phase
                ? _value.phase
                : phase // ignore: cast_nullable_to_non_nullable
                      as TtsLoadPhase,
            progress: null == progress
                ? _value.progress
                : progress // ignore: cast_nullable_to_non_nullable
                      as double,
            errorMessage: freezed == errorMessage
                ? _value.errorMessage
                : errorMessage // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TtsLoadProgressImplCopyWith<$Res>
    implements $TtsLoadProgressCopyWith<$Res> {
  factory _$$TtsLoadProgressImplCopyWith(
    _$TtsLoadProgressImpl value,
    $Res Function(_$TtsLoadProgressImpl) then,
  ) = __$$TtsLoadProgressImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({TtsLoadPhase phase, double progress, String? errorMessage});
}

/// @nodoc
class __$$TtsLoadProgressImplCopyWithImpl<$Res>
    extends _$TtsLoadProgressCopyWithImpl<$Res, _$TtsLoadProgressImpl>
    implements _$$TtsLoadProgressImplCopyWith<$Res> {
  __$$TtsLoadProgressImplCopyWithImpl(
    _$TtsLoadProgressImpl _value,
    $Res Function(_$TtsLoadProgressImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TtsLoadProgress
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? phase = null,
    Object? progress = null,
    Object? errorMessage = freezed,
  }) {
    return _then(
      _$TtsLoadProgressImpl(
        phase: null == phase
            ? _value.phase
            : phase // ignore: cast_nullable_to_non_nullable
                  as TtsLoadPhase,
        progress: null == progress
            ? _value.progress
            : progress // ignore: cast_nullable_to_non_nullable
                  as double,
        errorMessage: freezed == errorMessage
            ? _value.errorMessage
            : errorMessage // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$TtsLoadProgressImpl implements _TtsLoadProgress {
  const _$TtsLoadProgressImpl({
    required this.phase,
    this.progress = 0.0,
    this.errorMessage,
  });

  @override
  final TtsLoadPhase phase;
  @override
  @JsonKey()
  final double progress;
  @override
  final String? errorMessage;

  @override
  String toString() {
    return 'TtsLoadProgress(phase: $phase, progress: $progress, errorMessage: $errorMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TtsLoadProgressImpl &&
            (identical(other.phase, phase) || other.phase == phase) &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(runtimeType, phase, progress, errorMessage);

  /// Create a copy of TtsLoadProgress
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TtsLoadProgressImplCopyWith<_$TtsLoadProgressImpl> get copyWith =>
      __$$TtsLoadProgressImplCopyWithImpl<_$TtsLoadProgressImpl>(
        this,
        _$identity,
      );
}

abstract class _TtsLoadProgress implements TtsLoadProgress {
  const factory _TtsLoadProgress({
    required final TtsLoadPhase phase,
    final double progress,
    final String? errorMessage,
  }) = _$TtsLoadProgressImpl;

  @override
  TtsLoadPhase get phase;
  @override
  double get progress;
  @override
  String? get errorMessage;

  /// Create a copy of TtsLoadProgress
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TtsLoadProgressImplCopyWith<_$TtsLoadProgressImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
