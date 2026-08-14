// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_playback_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

VoicePlaybackSettings _$VoicePlaybackSettingsFromJson(
  Map<String, dynamic> json,
) {
  return _VoicePlaybackSettings.fromJson(json);
}

/// @nodoc
mixin _$VoicePlaybackSettings {
  bool? get autoPlay =>
      throw _privateConstructorUsedError; // null = use global default
  double? get speed =>
      throw _privateConstructorUsedError; // null = use global default (range 0.5-2.0)
  double? get volume =>
      throw _privateConstructorUsedError; // null = use global default (range 0.0-1.0)
  bool? get skipRoleplayNarration => throw _privateConstructorUsedError;

  /// Serializes this VoicePlaybackSettings to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of VoicePlaybackSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $VoicePlaybackSettingsCopyWith<VoicePlaybackSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $VoicePlaybackSettingsCopyWith<$Res> {
  factory $VoicePlaybackSettingsCopyWith(
    VoicePlaybackSettings value,
    $Res Function(VoicePlaybackSettings) then,
  ) = _$VoicePlaybackSettingsCopyWithImpl<$Res, VoicePlaybackSettings>;
  @useResult
  $Res call({
    bool? autoPlay,
    double? speed,
    double? volume,
    bool? skipRoleplayNarration,
  });
}

/// @nodoc
class _$VoicePlaybackSettingsCopyWithImpl<
  $Res,
  $Val extends VoicePlaybackSettings
>
    implements $VoicePlaybackSettingsCopyWith<$Res> {
  _$VoicePlaybackSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of VoicePlaybackSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? autoPlay = freezed,
    Object? speed = freezed,
    Object? volume = freezed,
    Object? skipRoleplayNarration = freezed,
  }) {
    return _then(
      _value.copyWith(
            autoPlay: freezed == autoPlay
                ? _value.autoPlay
                : autoPlay // ignore: cast_nullable_to_non_nullable
                      as bool?,
            speed: freezed == speed
                ? _value.speed
                : speed // ignore: cast_nullable_to_non_nullable
                      as double?,
            volume: freezed == volume
                ? _value.volume
                : volume // ignore: cast_nullable_to_non_nullable
                      as double?,
            skipRoleplayNarration: freezed == skipRoleplayNarration
                ? _value.skipRoleplayNarration
                : skipRoleplayNarration // ignore: cast_nullable_to_non_nullable
                      as bool?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$VoicePlaybackSettingsImplCopyWith<$Res>
    implements $VoicePlaybackSettingsCopyWith<$Res> {
  factory _$$VoicePlaybackSettingsImplCopyWith(
    _$VoicePlaybackSettingsImpl value,
    $Res Function(_$VoicePlaybackSettingsImpl) then,
  ) = __$$VoicePlaybackSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    bool? autoPlay,
    double? speed,
    double? volume,
    bool? skipRoleplayNarration,
  });
}

/// @nodoc
class __$$VoicePlaybackSettingsImplCopyWithImpl<$Res>
    extends
        _$VoicePlaybackSettingsCopyWithImpl<$Res, _$VoicePlaybackSettingsImpl>
    implements _$$VoicePlaybackSettingsImplCopyWith<$Res> {
  __$$VoicePlaybackSettingsImplCopyWithImpl(
    _$VoicePlaybackSettingsImpl _value,
    $Res Function(_$VoicePlaybackSettingsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of VoicePlaybackSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? autoPlay = freezed,
    Object? speed = freezed,
    Object? volume = freezed,
    Object? skipRoleplayNarration = freezed,
  }) {
    return _then(
      _$VoicePlaybackSettingsImpl(
        autoPlay: freezed == autoPlay
            ? _value.autoPlay
            : autoPlay // ignore: cast_nullable_to_non_nullable
                  as bool?,
        speed: freezed == speed
            ? _value.speed
            : speed // ignore: cast_nullable_to_non_nullable
                  as double?,
        volume: freezed == volume
            ? _value.volume
            : volume // ignore: cast_nullable_to_non_nullable
                  as double?,
        skipRoleplayNarration: freezed == skipRoleplayNarration
            ? _value.skipRoleplayNarration
            : skipRoleplayNarration // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$VoicePlaybackSettingsImpl implements _VoicePlaybackSettings {
  const _$VoicePlaybackSettingsImpl({
    this.autoPlay,
    this.speed,
    this.volume,
    this.skipRoleplayNarration,
  });

  factory _$VoicePlaybackSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$VoicePlaybackSettingsImplFromJson(json);

  @override
  final bool? autoPlay;
  // null = use global default
  @override
  final double? speed;
  // null = use global default (range 0.5-2.0)
  @override
  final double? volume;
  // null = use global default (range 0.0-1.0)
  @override
  final bool? skipRoleplayNarration;

  @override
  String toString() {
    return 'VoicePlaybackSettings(autoPlay: $autoPlay, speed: $speed, volume: $volume, skipRoleplayNarration: $skipRoleplayNarration)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VoicePlaybackSettingsImpl &&
            (identical(other.autoPlay, autoPlay) ||
                other.autoPlay == autoPlay) &&
            (identical(other.speed, speed) || other.speed == speed) &&
            (identical(other.volume, volume) || other.volume == volume) &&
            (identical(other.skipRoleplayNarration, skipRoleplayNarration) ||
                other.skipRoleplayNarration == skipRoleplayNarration));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, autoPlay, speed, volume, skipRoleplayNarration);

  /// Create a copy of VoicePlaybackSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$VoicePlaybackSettingsImplCopyWith<_$VoicePlaybackSettingsImpl>
  get copyWith =>
      __$$VoicePlaybackSettingsImplCopyWithImpl<_$VoicePlaybackSettingsImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$VoicePlaybackSettingsImplToJson(this);
  }
}

abstract class _VoicePlaybackSettings implements VoicePlaybackSettings {
  const factory _VoicePlaybackSettings({
    final bool? autoPlay,
    final double? speed,
    final double? volume,
    final bool? skipRoleplayNarration,
  }) = _$VoicePlaybackSettingsImpl;

  factory _VoicePlaybackSettings.fromJson(Map<String, dynamic> json) =
      _$VoicePlaybackSettingsImpl.fromJson;

  @override
  bool? get autoPlay; // null = use global default
  @override
  double? get speed; // null = use global default (range 0.5-2.0)
  @override
  double? get volume; // null = use global default (range 0.0-1.0)
  @override
  bool? get skipRoleplayNarration;

  /// Create a copy of VoicePlaybackSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$VoicePlaybackSettingsImplCopyWith<_$VoicePlaybackSettingsImpl>
  get copyWith => throw _privateConstructorUsedError;
}
