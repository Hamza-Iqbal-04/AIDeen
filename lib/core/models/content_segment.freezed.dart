// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_segment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ContentSegment {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String text) text,
    required TResult Function(String url, String altText) image,
    required TResult Function(String url, String text) link,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String text)? text,
    TResult? Function(String url, String altText)? image,
    TResult? Function(String url, String text)? link,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String text)? text,
    TResult Function(String url, String altText)? image,
    TResult Function(String url, String text)? link,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(TextSegment value) text,
    required TResult Function(ImageSegment value) image,
    required TResult Function(LinkSegment value) link,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(TextSegment value)? text,
    TResult? Function(ImageSegment value)? image,
    TResult? Function(LinkSegment value)? link,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(TextSegment value)? text,
    TResult Function(ImageSegment value)? image,
    TResult Function(LinkSegment value)? link,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ContentSegmentCopyWith<$Res> {
  factory $ContentSegmentCopyWith(
    ContentSegment value,
    $Res Function(ContentSegment) then,
  ) = _$ContentSegmentCopyWithImpl<$Res, ContentSegment>;
}

/// @nodoc
class _$ContentSegmentCopyWithImpl<$Res, $Val extends ContentSegment>
    implements $ContentSegmentCopyWith<$Res> {
  _$ContentSegmentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ContentSegment
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$TextSegmentImplCopyWith<$Res> {
  factory _$$TextSegmentImplCopyWith(
    _$TextSegmentImpl value,
    $Res Function(_$TextSegmentImpl) then,
  ) = __$$TextSegmentImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String text});
}

/// @nodoc
class __$$TextSegmentImplCopyWithImpl<$Res>
    extends _$ContentSegmentCopyWithImpl<$Res, _$TextSegmentImpl>
    implements _$$TextSegmentImplCopyWith<$Res> {
  __$$TextSegmentImplCopyWithImpl(
    _$TextSegmentImpl _value,
    $Res Function(_$TextSegmentImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ContentSegment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? text = null}) {
    return _then(
      _$TextSegmentImpl(
        text: null == text
            ? _value.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$TextSegmentImpl implements TextSegment {
  const _$TextSegmentImpl({required this.text});

  @override
  final String text;

  @override
  String toString() {
    return 'ContentSegment.text(text: $text)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TextSegmentImpl &&
            (identical(other.text, text) || other.text == text));
  }

  @override
  int get hashCode => Object.hash(runtimeType, text);

  /// Create a copy of ContentSegment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TextSegmentImplCopyWith<_$TextSegmentImpl> get copyWith =>
      __$$TextSegmentImplCopyWithImpl<_$TextSegmentImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String text) text,
    required TResult Function(String url, String altText) image,
    required TResult Function(String url, String text) link,
  }) {
    return text(this.text);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String text)? text,
    TResult? Function(String url, String altText)? image,
    TResult? Function(String url, String text)? link,
  }) {
    return text?.call(this.text);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String text)? text,
    TResult Function(String url, String altText)? image,
    TResult Function(String url, String text)? link,
    required TResult orElse(),
  }) {
    if (text != null) {
      return text(this.text);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(TextSegment value) text,
    required TResult Function(ImageSegment value) image,
    required TResult Function(LinkSegment value) link,
  }) {
    return text(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(TextSegment value)? text,
    TResult? Function(ImageSegment value)? image,
    TResult? Function(LinkSegment value)? link,
  }) {
    return text?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(TextSegment value)? text,
    TResult Function(ImageSegment value)? image,
    TResult Function(LinkSegment value)? link,
    required TResult orElse(),
  }) {
    if (text != null) {
      return text(this);
    }
    return orElse();
  }
}

abstract class TextSegment implements ContentSegment {
  const factory TextSegment({required final String text}) = _$TextSegmentImpl;

  String get text;

  /// Create a copy of ContentSegment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TextSegmentImplCopyWith<_$TextSegmentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ImageSegmentImplCopyWith<$Res> {
  factory _$$ImageSegmentImplCopyWith(
    _$ImageSegmentImpl value,
    $Res Function(_$ImageSegmentImpl) then,
  ) = __$$ImageSegmentImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String url, String altText});
}

/// @nodoc
class __$$ImageSegmentImplCopyWithImpl<$Res>
    extends _$ContentSegmentCopyWithImpl<$Res, _$ImageSegmentImpl>
    implements _$$ImageSegmentImplCopyWith<$Res> {
  __$$ImageSegmentImplCopyWithImpl(
    _$ImageSegmentImpl _value,
    $Res Function(_$ImageSegmentImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ContentSegment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? url = null, Object? altText = null}) {
    return _then(
      _$ImageSegmentImpl(
        url: null == url
            ? _value.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String,
        altText: null == altText
            ? _value.altText
            : altText // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$ImageSegmentImpl implements ImageSegment {
  const _$ImageSegmentImpl({required this.url, required this.altText});

  @override
  final String url;
  @override
  final String altText;

  @override
  String toString() {
    return 'ContentSegment.image(url: $url, altText: $altText)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ImageSegmentImpl &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.altText, altText) || other.altText == altText));
  }

  @override
  int get hashCode => Object.hash(runtimeType, url, altText);

  /// Create a copy of ContentSegment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ImageSegmentImplCopyWith<_$ImageSegmentImpl> get copyWith =>
      __$$ImageSegmentImplCopyWithImpl<_$ImageSegmentImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String text) text,
    required TResult Function(String url, String altText) image,
    required TResult Function(String url, String text) link,
  }) {
    return image(url, altText);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String text)? text,
    TResult? Function(String url, String altText)? image,
    TResult? Function(String url, String text)? link,
  }) {
    return image?.call(url, altText);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String text)? text,
    TResult Function(String url, String altText)? image,
    TResult Function(String url, String text)? link,
    required TResult orElse(),
  }) {
    if (image != null) {
      return image(url, altText);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(TextSegment value) text,
    required TResult Function(ImageSegment value) image,
    required TResult Function(LinkSegment value) link,
  }) {
    return image(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(TextSegment value)? text,
    TResult? Function(ImageSegment value)? image,
    TResult? Function(LinkSegment value)? link,
  }) {
    return image?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(TextSegment value)? text,
    TResult Function(ImageSegment value)? image,
    TResult Function(LinkSegment value)? link,
    required TResult orElse(),
  }) {
    if (image != null) {
      return image(this);
    }
    return orElse();
  }
}

abstract class ImageSegment implements ContentSegment {
  const factory ImageSegment({
    required final String url,
    required final String altText,
  }) = _$ImageSegmentImpl;

  String get url;
  String get altText;

  /// Create a copy of ContentSegment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ImageSegmentImplCopyWith<_$ImageSegmentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$LinkSegmentImplCopyWith<$Res> {
  factory _$$LinkSegmentImplCopyWith(
    _$LinkSegmentImpl value,
    $Res Function(_$LinkSegmentImpl) then,
  ) = __$$LinkSegmentImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String url, String text});
}

/// @nodoc
class __$$LinkSegmentImplCopyWithImpl<$Res>
    extends _$ContentSegmentCopyWithImpl<$Res, _$LinkSegmentImpl>
    implements _$$LinkSegmentImplCopyWith<$Res> {
  __$$LinkSegmentImplCopyWithImpl(
    _$LinkSegmentImpl _value,
    $Res Function(_$LinkSegmentImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ContentSegment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? url = null, Object? text = null}) {
    return _then(
      _$LinkSegmentImpl(
        url: null == url
            ? _value.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String,
        text: null == text
            ? _value.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$LinkSegmentImpl implements LinkSegment {
  const _$LinkSegmentImpl({required this.url, required this.text});

  @override
  final String url;
  @override
  final String text;

  @override
  String toString() {
    return 'ContentSegment.link(url: $url, text: $text)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LinkSegmentImpl &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.text, text) || other.text == text));
  }

  @override
  int get hashCode => Object.hash(runtimeType, url, text);

  /// Create a copy of ContentSegment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LinkSegmentImplCopyWith<_$LinkSegmentImpl> get copyWith =>
      __$$LinkSegmentImplCopyWithImpl<_$LinkSegmentImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String text) text,
    required TResult Function(String url, String altText) image,
    required TResult Function(String url, String text) link,
  }) {
    return link(url, this.text);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String text)? text,
    TResult? Function(String url, String altText)? image,
    TResult? Function(String url, String text)? link,
  }) {
    return link?.call(url, this.text);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String text)? text,
    TResult Function(String url, String altText)? image,
    TResult Function(String url, String text)? link,
    required TResult orElse(),
  }) {
    if (link != null) {
      return link(url, this.text);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(TextSegment value) text,
    required TResult Function(ImageSegment value) image,
    required TResult Function(LinkSegment value) link,
  }) {
    return link(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(TextSegment value)? text,
    TResult? Function(ImageSegment value)? image,
    TResult? Function(LinkSegment value)? link,
  }) {
    return link?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(TextSegment value)? text,
    TResult Function(ImageSegment value)? image,
    TResult Function(LinkSegment value)? link,
    required TResult orElse(),
  }) {
    if (link != null) {
      return link(this);
    }
    return orElse();
  }
}

abstract class LinkSegment implements ContentSegment {
  const factory LinkSegment({
    required final String url,
    required final String text,
  }) = _$LinkSegmentImpl;

  String get url;
  String get text;

  /// Create a copy of ContentSegment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LinkSegmentImplCopyWith<_$LinkSegmentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
