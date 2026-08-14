// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

VoiceProfile _$VoiceProfileFromJson(Map<String, dynamic> json) {
  return _VoiceProfile.fromJson(json);
}

/// @nodoc
mixin _$VoiceProfile {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get referenceAudioPath =>
      throw _privateConstructorUsedError; // Canonical processed WAV path (nullable for legacy)
  String get referenceTranscript =>
      throw _privateConstructorUsedError; // The text spoken in the WAV
  String? get previewAudioPath => throw _privateConstructorUsedError;
  String get preferredEngineId => throw _privateConstructorUsedError;
  String get engineVersion => throw _privateConstructorUsedError;
  VoiceMetadata get metadata => throw _privateConstructorUsedError;
  double? get durationSeconds => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this VoiceProfile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of VoiceProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $VoiceProfileCopyWith<VoiceProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $VoiceProfileCopyWith<$Res> {
  factory $VoiceProfileCopyWith(
    VoiceProfile value,
    $Res Function(VoiceProfile) then,
  ) = _$VoiceProfileCopyWithImpl<$Res, VoiceProfile>;
  @useResult
  $Res call({
    String id,
    String name,
    String? referenceAudioPath,
    String referenceTranscript,
    String? previewAudioPath,
    String preferredEngineId,
    String engineVersion,
    VoiceMetadata metadata,
    double? durationSeconds,
    DateTime createdAt,
    DateTime updatedAt,
  });

  $VoiceMetadataCopyWith<$Res> get metadata;
}

/// @nodoc
class _$VoiceProfileCopyWithImpl<$Res, $Val extends VoiceProfile>
    implements $VoiceProfileCopyWith<$Res> {
  _$VoiceProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of VoiceProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? referenceAudioPath = freezed,
    Object? referenceTranscript = null,
    Object? previewAudioPath = freezed,
    Object? preferredEngineId = null,
    Object? engineVersion = null,
    Object? metadata = null,
    Object? durationSeconds = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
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
            referenceAudioPath: freezed == referenceAudioPath
                ? _value.referenceAudioPath
                : referenceAudioPath // ignore: cast_nullable_to_non_nullable
                      as String?,
            referenceTranscript: null == referenceTranscript
                ? _value.referenceTranscript
                : referenceTranscript // ignore: cast_nullable_to_non_nullable
                      as String,
            previewAudioPath: freezed == previewAudioPath
                ? _value.previewAudioPath
                : previewAudioPath // ignore: cast_nullable_to_non_nullable
                      as String?,
            preferredEngineId: null == preferredEngineId
                ? _value.preferredEngineId
                : preferredEngineId // ignore: cast_nullable_to_non_nullable
                      as String,
            engineVersion: null == engineVersion
                ? _value.engineVersion
                : engineVersion // ignore: cast_nullable_to_non_nullable
                      as String,
            metadata: null == metadata
                ? _value.metadata
                : metadata // ignore: cast_nullable_to_non_nullable
                      as VoiceMetadata,
            durationSeconds: freezed == durationSeconds
                ? _value.durationSeconds
                : durationSeconds // ignore: cast_nullable_to_non_nullable
                      as double?,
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

  /// Create a copy of VoiceProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VoiceMetadataCopyWith<$Res> get metadata {
    return $VoiceMetadataCopyWith<$Res>(_value.metadata, (value) {
      return _then(_value.copyWith(metadata: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$VoiceProfileImplCopyWith<$Res>
    implements $VoiceProfileCopyWith<$Res> {
  factory _$$VoiceProfileImplCopyWith(
    _$VoiceProfileImpl value,
    $Res Function(_$VoiceProfileImpl) then,
  ) = __$$VoiceProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String? referenceAudioPath,
    String referenceTranscript,
    String? previewAudioPath,
    String preferredEngineId,
    String engineVersion,
    VoiceMetadata metadata,
    double? durationSeconds,
    DateTime createdAt,
    DateTime updatedAt,
  });

  @override
  $VoiceMetadataCopyWith<$Res> get metadata;
}

/// @nodoc
class __$$VoiceProfileImplCopyWithImpl<$Res>
    extends _$VoiceProfileCopyWithImpl<$Res, _$VoiceProfileImpl>
    implements _$$VoiceProfileImplCopyWith<$Res> {
  __$$VoiceProfileImplCopyWithImpl(
    _$VoiceProfileImpl _value,
    $Res Function(_$VoiceProfileImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of VoiceProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? referenceAudioPath = freezed,
    Object? referenceTranscript = null,
    Object? previewAudioPath = freezed,
    Object? preferredEngineId = null,
    Object? engineVersion = null,
    Object? metadata = null,
    Object? durationSeconds = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$VoiceProfileImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        referenceAudioPath: freezed == referenceAudioPath
            ? _value.referenceAudioPath
            : referenceAudioPath // ignore: cast_nullable_to_non_nullable
                  as String?,
        referenceTranscript: null == referenceTranscript
            ? _value.referenceTranscript
            : referenceTranscript // ignore: cast_nullable_to_non_nullable
                  as String,
        previewAudioPath: freezed == previewAudioPath
            ? _value.previewAudioPath
            : previewAudioPath // ignore: cast_nullable_to_non_nullable
                  as String?,
        preferredEngineId: null == preferredEngineId
            ? _value.preferredEngineId
            : preferredEngineId // ignore: cast_nullable_to_non_nullable
                  as String,
        engineVersion: null == engineVersion
            ? _value.engineVersion
            : engineVersion // ignore: cast_nullable_to_non_nullable
                  as String,
        metadata: null == metadata
            ? _value.metadata
            : metadata // ignore: cast_nullable_to_non_nullable
                  as VoiceMetadata,
        durationSeconds: freezed == durationSeconds
            ? _value.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as double?,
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
class _$VoiceProfileImpl implements _VoiceProfile {
  const _$VoiceProfileImpl({
    required this.id,
    required this.name,
    this.referenceAudioPath,
    required this.referenceTranscript,
    this.previewAudioPath,
    this.preferredEngineId = 'pocket_tts',
    this.engineVersion = 'q4',
    this.metadata = const VoiceMetadata(),
    this.durationSeconds,
    required this.createdAt,
    required this.updatedAt,
  });

  factory _$VoiceProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$VoiceProfileImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String? referenceAudioPath;
  // Canonical processed WAV path (nullable for legacy)
  @override
  final String referenceTranscript;
  // The text spoken in the WAV
  @override
  final String? previewAudioPath;
  @override
  @JsonKey()
  final String preferredEngineId;
  @override
  @JsonKey()
  final String engineVersion;
  @override
  @JsonKey()
  final VoiceMetadata metadata;
  @override
  final double? durationSeconds;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'VoiceProfile(id: $id, name: $name, referenceAudioPath: $referenceAudioPath, referenceTranscript: $referenceTranscript, previewAudioPath: $previewAudioPath, preferredEngineId: $preferredEngineId, engineVersion: $engineVersion, metadata: $metadata, durationSeconds: $durationSeconds, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VoiceProfileImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.referenceAudioPath, referenceAudioPath) ||
                other.referenceAudioPath == referenceAudioPath) &&
            (identical(other.referenceTranscript, referenceTranscript) ||
                other.referenceTranscript == referenceTranscript) &&
            (identical(other.previewAudioPath, previewAudioPath) ||
                other.previewAudioPath == previewAudioPath) &&
            (identical(other.preferredEngineId, preferredEngineId) ||
                other.preferredEngineId == preferredEngineId) &&
            (identical(other.engineVersion, engineVersion) ||
                other.engineVersion == engineVersion) &&
            (identical(other.metadata, metadata) ||
                other.metadata == metadata) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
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
    name,
    referenceAudioPath,
    referenceTranscript,
    previewAudioPath,
    preferredEngineId,
    engineVersion,
    metadata,
    durationSeconds,
    createdAt,
    updatedAt,
  );

  /// Create a copy of VoiceProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$VoiceProfileImplCopyWith<_$VoiceProfileImpl> get copyWith =>
      __$$VoiceProfileImplCopyWithImpl<_$VoiceProfileImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$VoiceProfileImplToJson(this);
  }
}

abstract class _VoiceProfile implements VoiceProfile {
  const factory _VoiceProfile({
    required final String id,
    required final String name,
    final String? referenceAudioPath,
    required final String referenceTranscript,
    final String? previewAudioPath,
    final String preferredEngineId,
    final String engineVersion,
    final VoiceMetadata metadata,
    final double? durationSeconds,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$VoiceProfileImpl;

  factory _VoiceProfile.fromJson(Map<String, dynamic> json) =
      _$VoiceProfileImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String? get referenceAudioPath; // Canonical processed WAV path (nullable for legacy)
  @override
  String get referenceTranscript; // The text spoken in the WAV
  @override
  String? get previewAudioPath;
  @override
  String get preferredEngineId;
  @override
  String get engineVersion;
  @override
  VoiceMetadata get metadata;
  @override
  double? get durationSeconds;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of VoiceProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$VoiceProfileImplCopyWith<_$VoiceProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
