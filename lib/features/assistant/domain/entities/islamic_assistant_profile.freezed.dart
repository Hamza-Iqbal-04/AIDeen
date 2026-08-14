// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'islamic_assistant_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

IslamicAssistantProfile _$IslamicAssistantProfileFromJson(
  Map<String, dynamic> json,
) {
  return _IslamicAssistantProfile.fromJson(json);
}

/// @nodoc
mixin _$IslamicAssistantProfile {
  String get id => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  String? get customSystemPrompt => throw _privateConstructorUsedError;
  String get defaultMadhhab => throw _privateConstructorUsedError;
  String get perspectiveMode => throw _privateConstructorUsedError;
  String get citationStyle => throw _privateConstructorUsedError;
  String get confidenceMode => throw _privateConstructorUsedError;
  String get responseStyle => throw _privateConstructorUsedError;
  String get languagePreference => throw _privateConstructorUsedError;
  bool get ttsEnabled => throw _privateConstructorUsedError;
  String? get voiceId => throw _privateConstructorUsedError;
  VoicePlaybackSettings? get voiceSettings =>
      throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this IslamicAssistantProfile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IslamicAssistantProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IslamicAssistantProfileCopyWith<IslamicAssistantProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IslamicAssistantProfileCopyWith<$Res> {
  factory $IslamicAssistantProfileCopyWith(
    IslamicAssistantProfile value,
    $Res Function(IslamicAssistantProfile) then,
  ) = _$IslamicAssistantProfileCopyWithImpl<$Res, IslamicAssistantProfile>;
  @useResult
  $Res call({
    String id,
    String displayName,
    String? customSystemPrompt,
    String defaultMadhhab,
    String perspectiveMode,
    String citationStyle,
    String confidenceMode,
    String responseStyle,
    String languagePreference,
    bool ttsEnabled,
    String? voiceId,
    VoicePlaybackSettings? voiceSettings,
    DateTime createdAt,
    DateTime updatedAt,
  });

  $VoicePlaybackSettingsCopyWith<$Res>? get voiceSettings;
}

/// @nodoc
class _$IslamicAssistantProfileCopyWithImpl<
  $Res,
  $Val extends IslamicAssistantProfile
>
    implements $IslamicAssistantProfileCopyWith<$Res> {
  _$IslamicAssistantProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IslamicAssistantProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? displayName = null,
    Object? customSystemPrompt = freezed,
    Object? defaultMadhhab = null,
    Object? perspectiveMode = null,
    Object? citationStyle = null,
    Object? confidenceMode = null,
    Object? responseStyle = null,
    Object? languagePreference = null,
    Object? ttsEnabled = null,
    Object? voiceId = freezed,
    Object? voiceSettings = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            displayName: null == displayName
                ? _value.displayName
                : displayName // ignore: cast_nullable_to_non_nullable
                      as String,
            customSystemPrompt: freezed == customSystemPrompt
                ? _value.customSystemPrompt
                : customSystemPrompt // ignore: cast_nullable_to_non_nullable
                      as String?,
            defaultMadhhab: null == defaultMadhhab
                ? _value.defaultMadhhab
                : defaultMadhhab // ignore: cast_nullable_to_non_nullable
                      as String,
            perspectiveMode: null == perspectiveMode
                ? _value.perspectiveMode
                : perspectiveMode // ignore: cast_nullable_to_non_nullable
                      as String,
            citationStyle: null == citationStyle
                ? _value.citationStyle
                : citationStyle // ignore: cast_nullable_to_non_nullable
                      as String,
            confidenceMode: null == confidenceMode
                ? _value.confidenceMode
                : confidenceMode // ignore: cast_nullable_to_non_nullable
                      as String,
            responseStyle: null == responseStyle
                ? _value.responseStyle
                : responseStyle // ignore: cast_nullable_to_non_nullable
                      as String,
            languagePreference: null == languagePreference
                ? _value.languagePreference
                : languagePreference // ignore: cast_nullable_to_non_nullable
                      as String,
            ttsEnabled: null == ttsEnabled
                ? _value.ttsEnabled
                : ttsEnabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            voiceId: freezed == voiceId
                ? _value.voiceId
                : voiceId // ignore: cast_nullable_to_non_nullable
                      as String?,
            voiceSettings: freezed == voiceSettings
                ? _value.voiceSettings
                : voiceSettings // ignore: cast_nullable_to_non_nullable
                      as VoicePlaybackSettings?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            updatedAt: null == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of IslamicAssistantProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VoicePlaybackSettingsCopyWith<$Res>? get voiceSettings {
    if (_value.voiceSettings == null) {
      return null;
    }

    return $VoicePlaybackSettingsCopyWith<$Res>(_value.voiceSettings!, (value) {
      return _then(_value.copyWith(voiceSettings: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$IslamicAssistantProfileImplCopyWith<$Res>
    implements $IslamicAssistantProfileCopyWith<$Res> {
  factory _$$IslamicAssistantProfileImplCopyWith(
    _$IslamicAssistantProfileImpl value,
    $Res Function(_$IslamicAssistantProfileImpl) then,
  ) = __$$IslamicAssistantProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String displayName,
    String? customSystemPrompt,
    String defaultMadhhab,
    String perspectiveMode,
    String citationStyle,
    String confidenceMode,
    String responseStyle,
    String languagePreference,
    bool ttsEnabled,
    String? voiceId,
    VoicePlaybackSettings? voiceSettings,
    DateTime createdAt,
    DateTime updatedAt,
  });

  @override
  $VoicePlaybackSettingsCopyWith<$Res>? get voiceSettings;
}

/// @nodoc
class __$$IslamicAssistantProfileImplCopyWithImpl<$Res>
    extends
        _$IslamicAssistantProfileCopyWithImpl<
          $Res,
          _$IslamicAssistantProfileImpl
        >
    implements _$$IslamicAssistantProfileImplCopyWith<$Res> {
  __$$IslamicAssistantProfileImplCopyWithImpl(
    _$IslamicAssistantProfileImpl _value,
    $Res Function(_$IslamicAssistantProfileImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of IslamicAssistantProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? displayName = null,
    Object? customSystemPrompt = freezed,
    Object? defaultMadhhab = null,
    Object? perspectiveMode = null,
    Object? citationStyle = null,
    Object? confidenceMode = null,
    Object? responseStyle = null,
    Object? languagePreference = null,
    Object? ttsEnabled = null,
    Object? voiceId = freezed,
    Object? voiceSettings = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$IslamicAssistantProfileImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        displayName: null == displayName
            ? _value.displayName
            : displayName // ignore: cast_nullable_to_non_nullable
                  as String,
        customSystemPrompt: freezed == customSystemPrompt
            ? _value.customSystemPrompt
            : customSystemPrompt // ignore: cast_nullable_to_non_nullable
                  as String?,
        defaultMadhhab: null == defaultMadhhab
            ? _value.defaultMadhhab
            : defaultMadhhab // ignore: cast_nullable_to_non_nullable
                  as String,
        perspectiveMode: null == perspectiveMode
            ? _value.perspectiveMode
            : perspectiveMode // ignore: cast_nullable_to_non_nullable
                  as String,
        citationStyle: null == citationStyle
            ? _value.citationStyle
            : citationStyle // ignore: cast_nullable_to_non_nullable
                  as String,
        confidenceMode: null == confidenceMode
            ? _value.confidenceMode
            : confidenceMode // ignore: cast_nullable_to_non_nullable
                  as String,
        responseStyle: null == responseStyle
            ? _value.responseStyle
            : responseStyle // ignore: cast_nullable_to_non_nullable
                  as String,
        languagePreference: null == languagePreference
            ? _value.languagePreference
            : languagePreference // ignore: cast_nullable_to_non_nullable
                  as String,
        ttsEnabled: null == ttsEnabled
            ? _value.ttsEnabled
            : ttsEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        voiceId: freezed == voiceId
            ? _value.voiceId
            : voiceId // ignore: cast_nullable_to_non_nullable
                  as String?,
        voiceSettings: freezed == voiceSettings
            ? _value.voiceSettings
            : voiceSettings // ignore: cast_nullable_to_non_nullable
                  as VoicePlaybackSettings?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$IslamicAssistantProfileImpl implements _IslamicAssistantProfile {
  const _$IslamicAssistantProfileImpl({
    required this.id,
    required this.displayName,
    this.customSystemPrompt,
    required this.defaultMadhhab,
    required this.perspectiveMode,
    required this.citationStyle,
    required this.confidenceMode,
    required this.responseStyle,
    required this.languagePreference,
    required this.ttsEnabled,
    this.voiceId,
    this.voiceSettings,
    required this.createdAt,
    required this.updatedAt,
  });

  factory _$IslamicAssistantProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$IslamicAssistantProfileImplFromJson(json);

  @override
  final String id;
  @override
  final String displayName;
  @override
  final String? customSystemPrompt;
  @override
  final String defaultMadhhab;
  @override
  final String perspectiveMode;
  @override
  final String citationStyle;
  @override
  final String confidenceMode;
  @override
  final String responseStyle;
  @override
  final String languagePreference;
  @override
  final bool ttsEnabled;
  @override
  final String? voiceId;
  @override
  final VoicePlaybackSettings? voiceSettings;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'IslamicAssistantProfile(id: $id, displayName: $displayName, customSystemPrompt: $customSystemPrompt, defaultMadhhab: $defaultMadhhab, perspectiveMode: $perspectiveMode, citationStyle: $citationStyle, confidenceMode: $confidenceMode, responseStyle: $responseStyle, languagePreference: $languagePreference, ttsEnabled: $ttsEnabled, voiceId: $voiceId, voiceSettings: $voiceSettings, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IslamicAssistantProfileImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.customSystemPrompt, customSystemPrompt) ||
                other.customSystemPrompt == customSystemPrompt) &&
            (identical(other.defaultMadhhab, defaultMadhhab) ||
                other.defaultMadhhab == defaultMadhhab) &&
            (identical(other.perspectiveMode, perspectiveMode) ||
                other.perspectiveMode == perspectiveMode) &&
            (identical(other.citationStyle, citationStyle) ||
                other.citationStyle == citationStyle) &&
            (identical(other.confidenceMode, confidenceMode) ||
                other.confidenceMode == confidenceMode) &&
            (identical(other.responseStyle, responseStyle) ||
                other.responseStyle == responseStyle) &&
            (identical(other.languagePreference, languagePreference) ||
                other.languagePreference == languagePreference) &&
            (identical(other.ttsEnabled, ttsEnabled) ||
                other.ttsEnabled == ttsEnabled) &&
            (identical(other.voiceId, voiceId) || other.voiceId == voiceId) &&
            (identical(other.voiceSettings, voiceSettings) ||
                other.voiceSettings == voiceSettings) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    displayName,
    customSystemPrompt,
    defaultMadhhab,
    perspectiveMode,
    citationStyle,
    confidenceMode,
    responseStyle,
    languagePreference,
    ttsEnabled,
    voiceId,
    voiceSettings,
    createdAt,
    updatedAt,
  );

  /// Create a copy of IslamicAssistantProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IslamicAssistantProfileImplCopyWith<_$IslamicAssistantProfileImpl>
  get copyWith =>
      __$$IslamicAssistantProfileImplCopyWithImpl<
        _$IslamicAssistantProfileImpl
      >(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IslamicAssistantProfileImplToJson(this);
  }
}

abstract class _IslamicAssistantProfile implements IslamicAssistantProfile {
  const factory _IslamicAssistantProfile({
    required final String id,
    required final String displayName,
    final String? customSystemPrompt,
    required final String defaultMadhhab,
    required final String perspectiveMode,
    required final String citationStyle,
    required final String confidenceMode,
    required final String responseStyle,
    required final String languagePreference,
    required final bool ttsEnabled,
    final String? voiceId,
    final VoicePlaybackSettings? voiceSettings,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$IslamicAssistantProfileImpl;

  factory _IslamicAssistantProfile.fromJson(Map<String, dynamic> json) =
      _$IslamicAssistantProfileImpl.fromJson;

  @override
  String get id;
  @override
  String get displayName;
  @override
  String? get customSystemPrompt;
  @override
  String get defaultMadhhab;
  @override
  String get perspectiveMode;
  @override
  String get citationStyle;
  @override
  String get confidenceMode;
  @override
  String get responseStyle;
  @override
  String get languagePreference;
  @override
  bool get ttsEnabled;
  @override
  String? get voiceId;
  @override
  VoicePlaybackSettings? get voiceSettings;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of IslamicAssistantProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IslamicAssistantProfileImplCopyWith<_$IslamicAssistantProfileImpl>
  get copyWith => throw _privateConstructorUsedError;
}
