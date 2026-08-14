// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'memory_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

MemoryEntry _$MemoryEntryFromJson(Map<String, dynamic> json) {
  return _MemoryEntry.fromJson(json);
}

/// @nodoc
mixin _$MemoryEntry {
  String get id => throw _privateConstructorUsedError;
  String get chatId => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  bool get pinned => throw _privateConstructorUsedError;
  int get tokenCount => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this MemoryEntry to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MemoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MemoryEntryCopyWith<MemoryEntry> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MemoryEntryCopyWith<$Res> {
  factory $MemoryEntryCopyWith(
    MemoryEntry value,
    $Res Function(MemoryEntry) then,
  ) = _$MemoryEntryCopyWithImpl<$Res, MemoryEntry>;
  @useResult
  $Res call({
    String id,
    String chatId,
    String content,
    bool pinned,
    int tokenCount,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$MemoryEntryCopyWithImpl<$Res, $Val extends MemoryEntry>
    implements $MemoryEntryCopyWith<$Res> {
  _$MemoryEntryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MemoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? chatId = null,
    Object? content = null,
    Object? pinned = null,
    Object? tokenCount = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            chatId: null == chatId
                ? _value.chatId
                : chatId // ignore: cast_nullable_to_non_nullable
                      as String,
            content: null == content
                ? _value.content
                : content // ignore: cast_nullable_to_non_nullable
                      as String,
            pinned: null == pinned
                ? _value.pinned
                : pinned // ignore: cast_nullable_to_non_nullable
                      as bool,
            tokenCount: null == tokenCount
                ? _value.tokenCount
                : tokenCount // ignore: cast_nullable_to_non_nullable
                      as int,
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
}

/// @nodoc
abstract class _$$MemoryEntryImplCopyWith<$Res>
    implements $MemoryEntryCopyWith<$Res> {
  factory _$$MemoryEntryImplCopyWith(
    _$MemoryEntryImpl value,
    $Res Function(_$MemoryEntryImpl) then,
  ) = __$$MemoryEntryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String chatId,
    String content,
    bool pinned,
    int tokenCount,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class __$$MemoryEntryImplCopyWithImpl<$Res>
    extends _$MemoryEntryCopyWithImpl<$Res, _$MemoryEntryImpl>
    implements _$$MemoryEntryImplCopyWith<$Res> {
  __$$MemoryEntryImplCopyWithImpl(
    _$MemoryEntryImpl _value,
    $Res Function(_$MemoryEntryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MemoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? chatId = null,
    Object? content = null,
    Object? pinned = null,
    Object? tokenCount = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$MemoryEntryImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        chatId: null == chatId
            ? _value.chatId
            : chatId // ignore: cast_nullable_to_non_nullable
                  as String,
        content: null == content
            ? _value.content
            : content // ignore: cast_nullable_to_non_nullable
                  as String,
        pinned: null == pinned
            ? _value.pinned
            : pinned // ignore: cast_nullable_to_non_nullable
                  as bool,
        tokenCount: null == tokenCount
            ? _value.tokenCount
            : tokenCount // ignore: cast_nullable_to_non_nullable
                  as int,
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
class _$MemoryEntryImpl implements _MemoryEntry {
  const _$MemoryEntryImpl({
    required this.id,
    required this.chatId,
    required this.content,
    this.pinned = false,
    required this.tokenCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory _$MemoryEntryImpl.fromJson(Map<String, dynamic> json) =>
      _$$MemoryEntryImplFromJson(json);

  @override
  final String id;
  @override
  final String chatId;
  @override
  final String content;
  @override
  @JsonKey()
  final bool pinned;
  @override
  final int tokenCount;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'MemoryEntry(id: $id, chatId: $chatId, content: $content, pinned: $pinned, tokenCount: $tokenCount, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MemoryEntryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.chatId, chatId) || other.chatId == chatId) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.pinned, pinned) || other.pinned == pinned) &&
            (identical(other.tokenCount, tokenCount) ||
                other.tokenCount == tokenCount) &&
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
    chatId,
    content,
    pinned,
    tokenCount,
    createdAt,
    updatedAt,
  );

  /// Create a copy of MemoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MemoryEntryImplCopyWith<_$MemoryEntryImpl> get copyWith =>
      __$$MemoryEntryImplCopyWithImpl<_$MemoryEntryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MemoryEntryImplToJson(this);
  }
}

abstract class _MemoryEntry implements MemoryEntry {
  const factory _MemoryEntry({
    required final String id,
    required final String chatId,
    required final String content,
    final bool pinned,
    required final int tokenCount,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$MemoryEntryImpl;

  factory _MemoryEntry.fromJson(Map<String, dynamic> json) =
      _$MemoryEntryImpl.fromJson;

  @override
  String get id;
  @override
  String get chatId;
  @override
  String get content;
  @override
  bool get pinned;
  @override
  int get tokenCount;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of MemoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MemoryEntryImplCopyWith<_$MemoryEntryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
