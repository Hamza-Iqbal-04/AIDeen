// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'model_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ModelInfo _$ModelInfoFromJson(Map<String, dynamic> json) {
  return _ModelInfo.fromJson(json);
}

/// @nodoc
mixin _$ModelInfo {
  String get path => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  int get fileSize => throw _privateConstructorUsedError;
  String get quantization => throw _privateConstructorUsedError;
  int get contextSize => throw _privateConstructorUsedError;
  String? get chatTemplateString => throw _privateConstructorUsedError;
  String? get architecture => throw _privateConstructorUsedError;
  String? get parameterCount => throw _privateConstructorUsedError;
  PromptFormat get detectedFormat => throw _privateConstructorUsedError;
  PromptFormat? get promptFormatOverride => throw _privateConstructorUsedError;
  String? get customPromptTemplate => throw _privateConstructorUsedError;

  /// Serializes this ModelInfo to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ModelInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ModelInfoCopyWith<ModelInfo> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ModelInfoCopyWith<$Res> {
  factory $ModelInfoCopyWith(ModelInfo value, $Res Function(ModelInfo) then) =
      _$ModelInfoCopyWithImpl<$Res, ModelInfo>;
  @useResult
  $Res call({
    String path,
    String name,
    int fileSize,
    String quantization,
    int contextSize,
    String? chatTemplateString,
    String? architecture,
    String? parameterCount,
    PromptFormat detectedFormat,
    PromptFormat? promptFormatOverride,
    String? customPromptTemplate,
  });
}

/// @nodoc
class _$ModelInfoCopyWithImpl<$Res, $Val extends ModelInfo>
    implements $ModelInfoCopyWith<$Res> {
  _$ModelInfoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ModelInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? path = null,
    Object? name = null,
    Object? fileSize = null,
    Object? quantization = null,
    Object? contextSize = null,
    Object? chatTemplateString = freezed,
    Object? architecture = freezed,
    Object? parameterCount = freezed,
    Object? detectedFormat = null,
    Object? promptFormatOverride = freezed,
    Object? customPromptTemplate = freezed,
  }) {
    return _then(
      _value.copyWith(
            path: null == path
                ? _value.path
                : path // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            fileSize: null == fileSize
                ? _value.fileSize
                : fileSize // ignore: cast_nullable_to_non_nullable
                      as int,
            quantization: null == quantization
                ? _value.quantization
                : quantization // ignore: cast_nullable_to_non_nullable
                      as String,
            contextSize: null == contextSize
                ? _value.contextSize
                : contextSize // ignore: cast_nullable_to_non_nullable
                      as int,
            chatTemplateString: freezed == chatTemplateString
                ? _value.chatTemplateString
                : chatTemplateString // ignore: cast_nullable_to_non_nullable
                      as String?,
            architecture: freezed == architecture
                ? _value.architecture
                : architecture // ignore: cast_nullable_to_non_nullable
                      as String?,
            parameterCount: freezed == parameterCount
                ? _value.parameterCount
                : parameterCount // ignore: cast_nullable_to_non_nullable
                      as String?,
            detectedFormat: null == detectedFormat
                ? _value.detectedFormat
                : detectedFormat // ignore: cast_nullable_to_non_nullable
                      as PromptFormat,
            promptFormatOverride: freezed == promptFormatOverride
                ? _value.promptFormatOverride
                : promptFormatOverride // ignore: cast_nullable_to_non_nullable
                      as PromptFormat?,
            customPromptTemplate: freezed == customPromptTemplate
                ? _value.customPromptTemplate
                : customPromptTemplate // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ModelInfoImplCopyWith<$Res>
    implements $ModelInfoCopyWith<$Res> {
  factory _$$ModelInfoImplCopyWith(
    _$ModelInfoImpl value,
    $Res Function(_$ModelInfoImpl) then,
  ) = __$$ModelInfoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String path,
    String name,
    int fileSize,
    String quantization,
    int contextSize,
    String? chatTemplateString,
    String? architecture,
    String? parameterCount,
    PromptFormat detectedFormat,
    PromptFormat? promptFormatOverride,
    String? customPromptTemplate,
  });
}

/// @nodoc
class __$$ModelInfoImplCopyWithImpl<$Res>
    extends _$ModelInfoCopyWithImpl<$Res, _$ModelInfoImpl>
    implements _$$ModelInfoImplCopyWith<$Res> {
  __$$ModelInfoImplCopyWithImpl(
    _$ModelInfoImpl _value,
    $Res Function(_$ModelInfoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ModelInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? path = null,
    Object? name = null,
    Object? fileSize = null,
    Object? quantization = null,
    Object? contextSize = null,
    Object? chatTemplateString = freezed,
    Object? architecture = freezed,
    Object? parameterCount = freezed,
    Object? detectedFormat = null,
    Object? promptFormatOverride = freezed,
    Object? customPromptTemplate = freezed,
  }) {
    return _then(
      _$ModelInfoImpl(
        path: null == path
            ? _value.path
            : path // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        fileSize: null == fileSize
            ? _value.fileSize
            : fileSize // ignore: cast_nullable_to_non_nullable
                  as int,
        quantization: null == quantization
            ? _value.quantization
            : quantization // ignore: cast_nullable_to_non_nullable
                  as String,
        contextSize: null == contextSize
            ? _value.contextSize
            : contextSize // ignore: cast_nullable_to_non_nullable
                  as int,
        chatTemplateString: freezed == chatTemplateString
            ? _value.chatTemplateString
            : chatTemplateString // ignore: cast_nullable_to_non_nullable
                  as String?,
        architecture: freezed == architecture
            ? _value.architecture
            : architecture // ignore: cast_nullable_to_non_nullable
                  as String?,
        parameterCount: freezed == parameterCount
            ? _value.parameterCount
            : parameterCount // ignore: cast_nullable_to_non_nullable
                  as String?,
        detectedFormat: null == detectedFormat
            ? _value.detectedFormat
            : detectedFormat // ignore: cast_nullable_to_non_nullable
                  as PromptFormat,
        promptFormatOverride: freezed == promptFormatOverride
            ? _value.promptFormatOverride
            : promptFormatOverride // ignore: cast_nullable_to_non_nullable
                  as PromptFormat?,
        customPromptTemplate: freezed == customPromptTemplate
            ? _value.customPromptTemplate
            : customPromptTemplate // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ModelInfoImpl implements _ModelInfo {
  const _$ModelInfoImpl({
    required this.path,
    required this.name,
    required this.fileSize,
    required this.quantization,
    required this.contextSize,
    this.chatTemplateString,
    this.architecture,
    this.parameterCount,
    this.detectedFormat = PromptFormat.unknown,
    this.promptFormatOverride,
    this.customPromptTemplate,
  });

  factory _$ModelInfoImpl.fromJson(Map<String, dynamic> json) =>
      _$$ModelInfoImplFromJson(json);

  @override
  final String path;
  @override
  final String name;
  @override
  final int fileSize;
  @override
  final String quantization;
  @override
  final int contextSize;
  @override
  final String? chatTemplateString;
  @override
  final String? architecture;
  @override
  final String? parameterCount;
  @override
  @JsonKey()
  final PromptFormat detectedFormat;
  @override
  final PromptFormat? promptFormatOverride;
  @override
  final String? customPromptTemplate;

  @override
  String toString() {
    return 'ModelInfo(path: $path, name: $name, fileSize: $fileSize, quantization: $quantization, contextSize: $contextSize, chatTemplateString: $chatTemplateString, architecture: $architecture, parameterCount: $parameterCount, detectedFormat: $detectedFormat, promptFormatOverride: $promptFormatOverride, customPromptTemplate: $customPromptTemplate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ModelInfoImpl &&
            (identical(other.path, path) || other.path == path) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.fileSize, fileSize) ||
                other.fileSize == fileSize) &&
            (identical(other.quantization, quantization) ||
                other.quantization == quantization) &&
            (identical(other.contextSize, contextSize) ||
                other.contextSize == contextSize) &&
            (identical(other.chatTemplateString, chatTemplateString) ||
                other.chatTemplateString == chatTemplateString) &&
            (identical(other.architecture, architecture) ||
                other.architecture == architecture) &&
            (identical(other.parameterCount, parameterCount) ||
                other.parameterCount == parameterCount) &&
            (identical(other.detectedFormat, detectedFormat) ||
                other.detectedFormat == detectedFormat) &&
            (identical(other.promptFormatOverride, promptFormatOverride) ||
                other.promptFormatOverride == promptFormatOverride) &&
            (identical(other.customPromptTemplate, customPromptTemplate) ||
                other.customPromptTemplate == customPromptTemplate));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    path,
    name,
    fileSize,
    quantization,
    contextSize,
    chatTemplateString,
    architecture,
    parameterCount,
    detectedFormat,
    promptFormatOverride,
    customPromptTemplate,
  );

  /// Create a copy of ModelInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ModelInfoImplCopyWith<_$ModelInfoImpl> get copyWith =>
      __$$ModelInfoImplCopyWithImpl<_$ModelInfoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ModelInfoImplToJson(this);
  }
}

abstract class _ModelInfo implements ModelInfo {
  const factory _ModelInfo({
    required final String path,
    required final String name,
    required final int fileSize,
    required final String quantization,
    required final int contextSize,
    final String? chatTemplateString,
    final String? architecture,
    final String? parameterCount,
    final PromptFormat detectedFormat,
    final PromptFormat? promptFormatOverride,
    final String? customPromptTemplate,
  }) = _$ModelInfoImpl;

  factory _ModelInfo.fromJson(Map<String, dynamic> json) =
      _$ModelInfoImpl.fromJson;

  @override
  String get path;
  @override
  String get name;
  @override
  int get fileSize;
  @override
  String get quantization;
  @override
  int get contextSize;
  @override
  String? get chatTemplateString;
  @override
  String? get architecture;
  @override
  String? get parameterCount;
  @override
  PromptFormat get detectedFormat;
  @override
  PromptFormat? get promptFormatOverride;
  @override
  String? get customPromptTemplate;

  /// Create a copy of ModelInfo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ModelInfoImplCopyWith<_$ModelInfoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
