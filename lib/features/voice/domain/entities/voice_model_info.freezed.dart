// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_model_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

VoiceModelAsset _$VoiceModelAssetFromJson(Map<String, dynamic> json) {
  return _VoiceModelAsset.fromJson(json);
}

/// @nodoc
mixin _$VoiceModelAsset {
  String get downloadUrl => throw _privateConstructorUsedError;
  String get localFileName => throw _privateConstructorUsedError;
  int get fileSizeBytes => throw _privateConstructorUsedError;
  String get sha256 => throw _privateConstructorUsedError;

  /// Serializes this VoiceModelAsset to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of VoiceModelAsset
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $VoiceModelAssetCopyWith<VoiceModelAsset> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $VoiceModelAssetCopyWith<$Res> {
  factory $VoiceModelAssetCopyWith(
    VoiceModelAsset value,
    $Res Function(VoiceModelAsset) then,
  ) = _$VoiceModelAssetCopyWithImpl<$Res, VoiceModelAsset>;
  @useResult
  $Res call({
    String downloadUrl,
    String localFileName,
    int fileSizeBytes,
    String sha256,
  });
}

/// @nodoc
class _$VoiceModelAssetCopyWithImpl<$Res, $Val extends VoiceModelAsset>
    implements $VoiceModelAssetCopyWith<$Res> {
  _$VoiceModelAssetCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of VoiceModelAsset
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? downloadUrl = null,
    Object? localFileName = null,
    Object? fileSizeBytes = null,
    Object? sha256 = null,
  }) {
    return _then(
      _value.copyWith(
            downloadUrl: null == downloadUrl
                ? _value.downloadUrl
                : downloadUrl // ignore: cast_nullable_to_non_nullable
                      as String,
            localFileName: null == localFileName
                ? _value.localFileName
                : localFileName // ignore: cast_nullable_to_non_nullable
                      as String,
            fileSizeBytes: null == fileSizeBytes
                ? _value.fileSizeBytes
                : fileSizeBytes // ignore: cast_nullable_to_non_nullable
                      as int,
            sha256: null == sha256
                ? _value.sha256
                : sha256 // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$VoiceModelAssetImplCopyWith<$Res>
    implements $VoiceModelAssetCopyWith<$Res> {
  factory _$$VoiceModelAssetImplCopyWith(
    _$VoiceModelAssetImpl value,
    $Res Function(_$VoiceModelAssetImpl) then,
  ) = __$$VoiceModelAssetImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String downloadUrl,
    String localFileName,
    int fileSizeBytes,
    String sha256,
  });
}

/// @nodoc
class __$$VoiceModelAssetImplCopyWithImpl<$Res>
    extends _$VoiceModelAssetCopyWithImpl<$Res, _$VoiceModelAssetImpl>
    implements _$$VoiceModelAssetImplCopyWith<$Res> {
  __$$VoiceModelAssetImplCopyWithImpl(
    _$VoiceModelAssetImpl _value,
    $Res Function(_$VoiceModelAssetImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of VoiceModelAsset
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? downloadUrl = null,
    Object? localFileName = null,
    Object? fileSizeBytes = null,
    Object? sha256 = null,
  }) {
    return _then(
      _$VoiceModelAssetImpl(
        downloadUrl: null == downloadUrl
            ? _value.downloadUrl
            : downloadUrl // ignore: cast_nullable_to_non_nullable
                  as String,
        localFileName: null == localFileName
            ? _value.localFileName
            : localFileName // ignore: cast_nullable_to_non_nullable
                  as String,
        fileSizeBytes: null == fileSizeBytes
            ? _value.fileSizeBytes
            : fileSizeBytes // ignore: cast_nullable_to_non_nullable
                  as int,
        sha256: null == sha256
            ? _value.sha256
            : sha256 // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$VoiceModelAssetImpl implements _VoiceModelAsset {
  const _$VoiceModelAssetImpl({
    required this.downloadUrl,
    required this.localFileName,
    required this.fileSizeBytes,
    this.sha256 = '',
  });

  factory _$VoiceModelAssetImpl.fromJson(Map<String, dynamic> json) =>
      _$$VoiceModelAssetImplFromJson(json);

  @override
  final String downloadUrl;
  @override
  final String localFileName;
  @override
  final int fileSizeBytes;
  @override
  @JsonKey()
  final String sha256;

  @override
  String toString() {
    return 'VoiceModelAsset(downloadUrl: $downloadUrl, localFileName: $localFileName, fileSizeBytes: $fileSizeBytes, sha256: $sha256)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VoiceModelAssetImpl &&
            (identical(other.downloadUrl, downloadUrl) ||
                other.downloadUrl == downloadUrl) &&
            (identical(other.localFileName, localFileName) ||
                other.localFileName == localFileName) &&
            (identical(other.fileSizeBytes, fileSizeBytes) ||
                other.fileSizeBytes == fileSizeBytes) &&
            (identical(other.sha256, sha256) || other.sha256 == sha256));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    downloadUrl,
    localFileName,
    fileSizeBytes,
    sha256,
  );

  /// Create a copy of VoiceModelAsset
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$VoiceModelAssetImplCopyWith<_$VoiceModelAssetImpl> get copyWith =>
      __$$VoiceModelAssetImplCopyWithImpl<_$VoiceModelAssetImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$VoiceModelAssetImplToJson(this);
  }
}

abstract class _VoiceModelAsset implements VoiceModelAsset {
  const factory _VoiceModelAsset({
    required final String downloadUrl,
    required final String localFileName,
    required final int fileSizeBytes,
    final String sha256,
  }) = _$VoiceModelAssetImpl;

  factory _VoiceModelAsset.fromJson(Map<String, dynamic> json) =
      _$VoiceModelAssetImpl.fromJson;

  @override
  String get downloadUrl;
  @override
  String get localFileName;
  @override
  int get fileSizeBytes;
  @override
  String get sha256;

  /// Create a copy of VoiceModelAsset
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$VoiceModelAssetImplCopyWith<_$VoiceModelAssetImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

VoiceModelInfo _$VoiceModelInfoFromJson(Map<String, dynamic> json) {
  return _VoiceModelInfo.fromJson(json);
}

/// @nodoc
mixin _$VoiceModelInfo {
  String get modelId => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  List<VoiceModelAsset> get assets => throw _privateConstructorUsedError;
  VoiceModelStatus get status => throw _privateConstructorUsedError;
  double get downloadProgress => throw _privateConstructorUsedError;

  /// Serializes this VoiceModelInfo to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of VoiceModelInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $VoiceModelInfoCopyWith<VoiceModelInfo> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $VoiceModelInfoCopyWith<$Res> {
  factory $VoiceModelInfoCopyWith(
    VoiceModelInfo value,
    $Res Function(VoiceModelInfo) then,
  ) = _$VoiceModelInfoCopyWithImpl<$Res, VoiceModelInfo>;
  @useResult
  $Res call({
    String modelId,
    String displayName,
    String category,
    List<VoiceModelAsset> assets,
    VoiceModelStatus status,
    double downloadProgress,
  });
}

/// @nodoc
class _$VoiceModelInfoCopyWithImpl<$Res, $Val extends VoiceModelInfo>
    implements $VoiceModelInfoCopyWith<$Res> {
  _$VoiceModelInfoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of VoiceModelInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? modelId = null,
    Object? displayName = null,
    Object? category = null,
    Object? assets = null,
    Object? status = null,
    Object? downloadProgress = null,
  }) {
    return _then(
      _value.copyWith(
            modelId: null == modelId
                ? _value.modelId
                : modelId // ignore: cast_nullable_to_non_nullable
                      as String,
            displayName: null == displayName
                ? _value.displayName
                : displayName // ignore: cast_nullable_to_non_nullable
                      as String,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String,
            assets: null == assets
                ? _value.assets
                : assets // ignore: cast_nullable_to_non_nullable
                      as List<VoiceModelAsset>,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as VoiceModelStatus,
            downloadProgress: null == downloadProgress
                ? _value.downloadProgress
                : downloadProgress // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$VoiceModelInfoImplCopyWith<$Res>
    implements $VoiceModelInfoCopyWith<$Res> {
  factory _$$VoiceModelInfoImplCopyWith(
    _$VoiceModelInfoImpl value,
    $Res Function(_$VoiceModelInfoImpl) then,
  ) = __$$VoiceModelInfoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String modelId,
    String displayName,
    String category,
    List<VoiceModelAsset> assets,
    VoiceModelStatus status,
    double downloadProgress,
  });
}

/// @nodoc
class __$$VoiceModelInfoImplCopyWithImpl<$Res>
    extends _$VoiceModelInfoCopyWithImpl<$Res, _$VoiceModelInfoImpl>
    implements _$$VoiceModelInfoImplCopyWith<$Res> {
  __$$VoiceModelInfoImplCopyWithImpl(
    _$VoiceModelInfoImpl _value,
    $Res Function(_$VoiceModelInfoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of VoiceModelInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? modelId = null,
    Object? displayName = null,
    Object? category = null,
    Object? assets = null,
    Object? status = null,
    Object? downloadProgress = null,
  }) {
    return _then(
      _$VoiceModelInfoImpl(
        modelId: null == modelId
            ? _value.modelId
            : modelId // ignore: cast_nullable_to_non_nullable
                  as String,
        displayName: null == displayName
            ? _value.displayName
            : displayName // ignore: cast_nullable_to_non_nullable
                  as String,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        assets: null == assets
            ? _value._assets
            : assets // ignore: cast_nullable_to_non_nullable
                  as List<VoiceModelAsset>,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as VoiceModelStatus,
        downloadProgress: null == downloadProgress
            ? _value.downloadProgress
            : downloadProgress // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$VoiceModelInfoImpl extends _VoiceModelInfo {
  const _$VoiceModelInfoImpl({
    required this.modelId,
    required this.displayName,
    required this.category,
    final List<VoiceModelAsset> assets = const [],
    this.status = VoiceModelStatus.notDownloaded,
    this.downloadProgress = 0.0,
  }) : _assets = assets,
       super._();

  factory _$VoiceModelInfoImpl.fromJson(Map<String, dynamic> json) =>
      _$$VoiceModelInfoImplFromJson(json);

  @override
  final String modelId;
  @override
  final String displayName;
  @override
  final String category;
  final List<VoiceModelAsset> _assets;
  @override
  @JsonKey()
  List<VoiceModelAsset> get assets {
    if (_assets is EqualUnmodifiableListView) return _assets;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_assets);
  }

  @override
  @JsonKey()
  final VoiceModelStatus status;
  @override
  @JsonKey()
  final double downloadProgress;

  @override
  String toString() {
    return 'VoiceModelInfo(modelId: $modelId, displayName: $displayName, category: $category, assets: $assets, status: $status, downloadProgress: $downloadProgress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VoiceModelInfoImpl &&
            (identical(other.modelId, modelId) || other.modelId == modelId) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.category, category) ||
                other.category == category) &&
            const DeepCollectionEquality().equals(other._assets, _assets) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.downloadProgress, downloadProgress) ||
                other.downloadProgress == downloadProgress));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    modelId,
    displayName,
    category,
    const DeepCollectionEquality().hash(_assets),
    status,
    downloadProgress,
  );

  /// Create a copy of VoiceModelInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$VoiceModelInfoImplCopyWith<_$VoiceModelInfoImpl> get copyWith =>
      __$$VoiceModelInfoImplCopyWithImpl<_$VoiceModelInfoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$VoiceModelInfoImplToJson(this);
  }
}

abstract class _VoiceModelInfo extends VoiceModelInfo {
  const factory _VoiceModelInfo({
    required final String modelId,
    required final String displayName,
    required final String category,
    final List<VoiceModelAsset> assets,
    final VoiceModelStatus status,
    final double downloadProgress,
  }) = _$VoiceModelInfoImpl;
  const _VoiceModelInfo._() : super._();

  factory _VoiceModelInfo.fromJson(Map<String, dynamic> json) =
      _$VoiceModelInfoImpl.fromJson;

  @override
  String get modelId;
  @override
  String get displayName;
  @override
  String get category;
  @override
  List<VoiceModelAsset> get assets;
  @override
  VoiceModelStatus get status;
  @override
  double get downloadProgress;

  /// Create a copy of VoiceModelInfo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$VoiceModelInfoImplCopyWith<_$VoiceModelInfoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
