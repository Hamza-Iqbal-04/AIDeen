// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lore_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

LoreEntry _$LoreEntryFromJson(Map<String, dynamic> json) {
  return _LoreEntry.fromJson(json);
}

/// @nodoc
mixin _$LoreEntry {
  String get id => throw _privateConstructorUsedError;
  String get bookId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  List<String> get keywords => throw _privateConstructorUsedError;
  List<String> get secondaryKeywords => throw _privateConstructorUsedError;
  int get priority => throw _privateConstructorUsedError;
  int get insertionOrder => throw _privateConstructorUsedError;
  int get tokenCount => throw _privateConstructorUsedError;
  bool get enabled => throw _privateConstructorUsedError;
  bool get isConstant => throw _privateConstructorUsedError;
  bool get caseSensitive => throw _privateConstructorUsedError;
  bool get wholeWord => throw _privateConstructorUsedError;
  bool get useRegex => throw _privateConstructorUsedError;
  bool get recursive => throw _privateConstructorUsedError;
  String? get characterId => throw _privateConstructorUsedError;

  /// Serializes this LoreEntry to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LoreEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoreEntryCopyWith<LoreEntry> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LoreEntryCopyWith<$Res> {
  factory $LoreEntryCopyWith(LoreEntry value, $Res Function(LoreEntry) then) =
      _$LoreEntryCopyWithImpl<$Res, LoreEntry>;
  @useResult
  $Res call({
    String id,
    String bookId,
    String title,
    String content,
    List<String> keywords,
    List<String> secondaryKeywords,
    int priority,
    int insertionOrder,
    int tokenCount,
    bool enabled,
    bool isConstant,
    bool caseSensitive,
    bool wholeWord,
    bool useRegex,
    bool recursive,
    String? characterId,
  });
}

/// @nodoc
class _$LoreEntryCopyWithImpl<$Res, $Val extends LoreEntry>
    implements $LoreEntryCopyWith<$Res> {
  _$LoreEntryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LoreEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? bookId = null,
    Object? title = null,
    Object? content = null,
    Object? keywords = null,
    Object? secondaryKeywords = null,
    Object? priority = null,
    Object? insertionOrder = null,
    Object? tokenCount = null,
    Object? enabled = null,
    Object? isConstant = null,
    Object? caseSensitive = null,
    Object? wholeWord = null,
    Object? useRegex = null,
    Object? recursive = null,
    Object? characterId = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            bookId: null == bookId
                ? _value.bookId
                : bookId // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            content: null == content
                ? _value.content
                : content // ignore: cast_nullable_to_non_nullable
                      as String,
            keywords: null == keywords
                ? _value.keywords
                : keywords // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            secondaryKeywords: null == secondaryKeywords
                ? _value.secondaryKeywords
                : secondaryKeywords // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as int,
            insertionOrder: null == insertionOrder
                ? _value.insertionOrder
                : insertionOrder // ignore: cast_nullable_to_non_nullable
                      as int,
            tokenCount: null == tokenCount
                ? _value.tokenCount
                : tokenCount // ignore: cast_nullable_to_non_nullable
                      as int,
            enabled: null == enabled
                ? _value.enabled
                : enabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            isConstant: null == isConstant
                ? _value.isConstant
                : isConstant // ignore: cast_nullable_to_non_nullable
                      as bool,
            caseSensitive: null == caseSensitive
                ? _value.caseSensitive
                : caseSensitive // ignore: cast_nullable_to_non_nullable
                      as bool,
            wholeWord: null == wholeWord
                ? _value.wholeWord
                : wholeWord // ignore: cast_nullable_to_non_nullable
                      as bool,
            useRegex: null == useRegex
                ? _value.useRegex
                : useRegex // ignore: cast_nullable_to_non_nullable
                      as bool,
            recursive: null == recursive
                ? _value.recursive
                : recursive // ignore: cast_nullable_to_non_nullable
                      as bool,
            characterId: freezed == characterId
                ? _value.characterId
                : characterId // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$LoreEntryImplCopyWith<$Res>
    implements $LoreEntryCopyWith<$Res> {
  factory _$$LoreEntryImplCopyWith(
    _$LoreEntryImpl value,
    $Res Function(_$LoreEntryImpl) then,
  ) = __$$LoreEntryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String bookId,
    String title,
    String content,
    List<String> keywords,
    List<String> secondaryKeywords,
    int priority,
    int insertionOrder,
    int tokenCount,
    bool enabled,
    bool isConstant,
    bool caseSensitive,
    bool wholeWord,
    bool useRegex,
    bool recursive,
    String? characterId,
  });
}

/// @nodoc
class __$$LoreEntryImplCopyWithImpl<$Res>
    extends _$LoreEntryCopyWithImpl<$Res, _$LoreEntryImpl>
    implements _$$LoreEntryImplCopyWith<$Res> {
  __$$LoreEntryImplCopyWithImpl(
    _$LoreEntryImpl _value,
    $Res Function(_$LoreEntryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of LoreEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? bookId = null,
    Object? title = null,
    Object? content = null,
    Object? keywords = null,
    Object? secondaryKeywords = null,
    Object? priority = null,
    Object? insertionOrder = null,
    Object? tokenCount = null,
    Object? enabled = null,
    Object? isConstant = null,
    Object? caseSensitive = null,
    Object? wholeWord = null,
    Object? useRegex = null,
    Object? recursive = null,
    Object? characterId = freezed,
  }) {
    return _then(
      _$LoreEntryImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        bookId: null == bookId
            ? _value.bookId
            : bookId // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        content: null == content
            ? _value.content
            : content // ignore: cast_nullable_to_non_nullable
                  as String,
        keywords: null == keywords
            ? _value._keywords
            : keywords // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        secondaryKeywords: null == secondaryKeywords
            ? _value._secondaryKeywords
            : secondaryKeywords // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as int,
        insertionOrder: null == insertionOrder
            ? _value.insertionOrder
            : insertionOrder // ignore: cast_nullable_to_non_nullable
                  as int,
        tokenCount: null == tokenCount
            ? _value.tokenCount
            : tokenCount // ignore: cast_nullable_to_non_nullable
                  as int,
        enabled: null == enabled
            ? _value.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        isConstant: null == isConstant
            ? _value.isConstant
            : isConstant // ignore: cast_nullable_to_non_nullable
                  as bool,
        caseSensitive: null == caseSensitive
            ? _value.caseSensitive
            : caseSensitive // ignore: cast_nullable_to_non_nullable
                  as bool,
        wholeWord: null == wholeWord
            ? _value.wholeWord
            : wholeWord // ignore: cast_nullable_to_non_nullable
                  as bool,
        useRegex: null == useRegex
            ? _value.useRegex
            : useRegex // ignore: cast_nullable_to_non_nullable
                  as bool,
        recursive: null == recursive
            ? _value.recursive
            : recursive // ignore: cast_nullable_to_non_nullable
                  as bool,
        characterId: freezed == characterId
            ? _value.characterId
            : characterId // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$LoreEntryImpl implements _LoreEntry {
  const _$LoreEntryImpl({
    required this.id,
    required this.bookId,
    required this.title,
    required this.content,
    required final List<String> keywords,
    required final List<String> secondaryKeywords,
    this.priority = 10,
    this.insertionOrder = 0,
    this.tokenCount = 0,
    this.enabled = true,
    this.isConstant = false,
    this.caseSensitive = false,
    this.wholeWord = false,
    this.useRegex = false,
    this.recursive = false,
    required this.characterId,
  }) : _keywords = keywords,
       _secondaryKeywords = secondaryKeywords;

  factory _$LoreEntryImpl.fromJson(Map<String, dynamic> json) =>
      _$$LoreEntryImplFromJson(json);

  @override
  final String id;
  @override
  final String bookId;
  @override
  final String title;
  @override
  final String content;
  final List<String> _keywords;
  @override
  List<String> get keywords {
    if (_keywords is EqualUnmodifiableListView) return _keywords;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_keywords);
  }

  final List<String> _secondaryKeywords;
  @override
  List<String> get secondaryKeywords {
    if (_secondaryKeywords is EqualUnmodifiableListView)
      return _secondaryKeywords;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_secondaryKeywords);
  }

  @override
  @JsonKey()
  final int priority;
  @override
  @JsonKey()
  final int insertionOrder;
  @override
  @JsonKey()
  final int tokenCount;
  @override
  @JsonKey()
  final bool enabled;
  @override
  @JsonKey()
  final bool isConstant;
  @override
  @JsonKey()
  final bool caseSensitive;
  @override
  @JsonKey()
  final bool wholeWord;
  @override
  @JsonKey()
  final bool useRegex;
  @override
  @JsonKey()
  final bool recursive;
  @override
  final String? characterId;

  @override
  String toString() {
    return 'LoreEntry(id: $id, bookId: $bookId, title: $title, content: $content, keywords: $keywords, secondaryKeywords: $secondaryKeywords, priority: $priority, insertionOrder: $insertionOrder, tokenCount: $tokenCount, enabled: $enabled, isConstant: $isConstant, caseSensitive: $caseSensitive, wholeWord: $wholeWord, useRegex: $useRegex, recursive: $recursive, characterId: $characterId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoreEntryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.bookId, bookId) || other.bookId == bookId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.content, content) || other.content == content) &&
            const DeepCollectionEquality().equals(other._keywords, _keywords) &&
            const DeepCollectionEquality().equals(
              other._secondaryKeywords,
              _secondaryKeywords,
            ) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.insertionOrder, insertionOrder) ||
                other.insertionOrder == insertionOrder) &&
            (identical(other.tokenCount, tokenCount) ||
                other.tokenCount == tokenCount) &&
            (identical(other.enabled, enabled) || other.enabled == enabled) &&
            (identical(other.isConstant, isConstant) ||
                other.isConstant == isConstant) &&
            (identical(other.caseSensitive, caseSensitive) ||
                other.caseSensitive == caseSensitive) &&
            (identical(other.wholeWord, wholeWord) ||
                other.wholeWord == wholeWord) &&
            (identical(other.useRegex, useRegex) ||
                other.useRegex == useRegex) &&
            (identical(other.recursive, recursive) ||
                other.recursive == recursive) &&
            (identical(other.characterId, characterId) ||
                other.characterId == characterId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    bookId,
    title,
    content,
    const DeepCollectionEquality().hash(_keywords),
    const DeepCollectionEquality().hash(_secondaryKeywords),
    priority,
    insertionOrder,
    tokenCount,
    enabled,
    isConstant,
    caseSensitive,
    wholeWord,
    useRegex,
    recursive,
    characterId,
  );

  /// Create a copy of LoreEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoreEntryImplCopyWith<_$LoreEntryImpl> get copyWith =>
      __$$LoreEntryImplCopyWithImpl<_$LoreEntryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LoreEntryImplToJson(this);
  }
}

abstract class _LoreEntry implements LoreEntry {
  const factory _LoreEntry({
    required final String id,
    required final String bookId,
    required final String title,
    required final String content,
    required final List<String> keywords,
    required final List<String> secondaryKeywords,
    final int priority,
    final int insertionOrder,
    final int tokenCount,
    final bool enabled,
    final bool isConstant,
    final bool caseSensitive,
    final bool wholeWord,
    final bool useRegex,
    final bool recursive,
    required final String? characterId,
  }) = _$LoreEntryImpl;

  factory _LoreEntry.fromJson(Map<String, dynamic> json) =
      _$LoreEntryImpl.fromJson;

  @override
  String get id;
  @override
  String get bookId;
  @override
  String get title;
  @override
  String get content;
  @override
  List<String> get keywords;
  @override
  List<String> get secondaryKeywords;
  @override
  int get priority;
  @override
  int get insertionOrder;
  @override
  int get tokenCount;
  @override
  bool get enabled;
  @override
  bool get isConstant;
  @override
  bool get caseSensitive;
  @override
  bool get wholeWord;
  @override
  bool get useRegex;
  @override
  bool get recursive;
  @override
  String? get characterId;

  /// Create a copy of LoreEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoreEntryImplCopyWith<_$LoreEntryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
