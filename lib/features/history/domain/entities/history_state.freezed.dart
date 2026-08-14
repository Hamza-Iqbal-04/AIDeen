// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

HistoryState _$HistoryStateFromJson(Map<String, dynamic> json) {
  return _HistoryState.fromJson(json);
}

/// @nodoc
mixin _$HistoryState {
  List<ChatMessage> get liveMessages =>
      throw _privateConstructorUsedError; // Currently in context
  List<ChatMessage> get removedMessages =>
      throw _privateConstructorUsedError; // Truncated from context
  HistorySummary? get compressedSummary => throw _privateConstructorUsedError;
  int get liveTokenCount => throw _privateConstructorUsedError;
  int get compressedTokenCount => throw _privateConstructorUsedError;
  int get totalHistoryMessages => throw _privateConstructorUsedError;
  int get liveMessageCount => throw _privateConstructorUsedError;
  int get removedMessageCount => throw _privateConstructorUsedError;

  /// Serializes this HistoryState to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of HistoryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HistoryStateCopyWith<HistoryState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HistoryStateCopyWith<$Res> {
  factory $HistoryStateCopyWith(
    HistoryState value,
    $Res Function(HistoryState) then,
  ) = _$HistoryStateCopyWithImpl<$Res, HistoryState>;
  @useResult
  $Res call({
    List<ChatMessage> liveMessages,
    List<ChatMessage> removedMessages,
    HistorySummary? compressedSummary,
    int liveTokenCount,
    int compressedTokenCount,
    int totalHistoryMessages,
    int liveMessageCount,
    int removedMessageCount,
  });

  $HistorySummaryCopyWith<$Res>? get compressedSummary;
}

/// @nodoc
class _$HistoryStateCopyWithImpl<$Res, $Val extends HistoryState>
    implements $HistoryStateCopyWith<$Res> {
  _$HistoryStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HistoryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? liveMessages = null,
    Object? removedMessages = null,
    Object? compressedSummary = freezed,
    Object? liveTokenCount = null,
    Object? compressedTokenCount = null,
    Object? totalHistoryMessages = null,
    Object? liveMessageCount = null,
    Object? removedMessageCount = null,
  }) {
    return _then(
      _value.copyWith(
            liveMessages: null == liveMessages
                ? _value.liveMessages
                : liveMessages // ignore: cast_nullable_to_non_nullable
                      as List<ChatMessage>,
            removedMessages: null == removedMessages
                ? _value.removedMessages
                : removedMessages // ignore: cast_nullable_to_non_nullable
                      as List<ChatMessage>,
            compressedSummary: freezed == compressedSummary
                ? _value.compressedSummary
                : compressedSummary // ignore: cast_nullable_to_non_nullable
                      as HistorySummary?,
            liveTokenCount: null == liveTokenCount
                ? _value.liveTokenCount
                : liveTokenCount // ignore: cast_nullable_to_non_nullable
                      as int,
            compressedTokenCount: null == compressedTokenCount
                ? _value.compressedTokenCount
                : compressedTokenCount // ignore: cast_nullable_to_non_nullable
                      as int,
            totalHistoryMessages: null == totalHistoryMessages
                ? _value.totalHistoryMessages
                : totalHistoryMessages // ignore: cast_nullable_to_non_nullable
                      as int,
            liveMessageCount: null == liveMessageCount
                ? _value.liveMessageCount
                : liveMessageCount // ignore: cast_nullable_to_non_nullable
                      as int,
            removedMessageCount: null == removedMessageCount
                ? _value.removedMessageCount
                : removedMessageCount // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }

  /// Create a copy of HistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HistorySummaryCopyWith<$Res>? get compressedSummary {
    if (_value.compressedSummary == null) {
      return null;
    }

    return $HistorySummaryCopyWith<$Res>(_value.compressedSummary!, (value) {
      return _then(_value.copyWith(compressedSummary: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$HistoryStateImplCopyWith<$Res>
    implements $HistoryStateCopyWith<$Res> {
  factory _$$HistoryStateImplCopyWith(
    _$HistoryStateImpl value,
    $Res Function(_$HistoryStateImpl) then,
  ) = __$$HistoryStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<ChatMessage> liveMessages,
    List<ChatMessage> removedMessages,
    HistorySummary? compressedSummary,
    int liveTokenCount,
    int compressedTokenCount,
    int totalHistoryMessages,
    int liveMessageCount,
    int removedMessageCount,
  });

  @override
  $HistorySummaryCopyWith<$Res>? get compressedSummary;
}

/// @nodoc
class __$$HistoryStateImplCopyWithImpl<$Res>
    extends _$HistoryStateCopyWithImpl<$Res, _$HistoryStateImpl>
    implements _$$HistoryStateImplCopyWith<$Res> {
  __$$HistoryStateImplCopyWithImpl(
    _$HistoryStateImpl _value,
    $Res Function(_$HistoryStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of HistoryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? liveMessages = null,
    Object? removedMessages = null,
    Object? compressedSummary = freezed,
    Object? liveTokenCount = null,
    Object? compressedTokenCount = null,
    Object? totalHistoryMessages = null,
    Object? liveMessageCount = null,
    Object? removedMessageCount = null,
  }) {
    return _then(
      _$HistoryStateImpl(
        liveMessages: null == liveMessages
            ? _value._liveMessages
            : liveMessages // ignore: cast_nullable_to_non_nullable
                  as List<ChatMessage>,
        removedMessages: null == removedMessages
            ? _value._removedMessages
            : removedMessages // ignore: cast_nullable_to_non_nullable
                  as List<ChatMessage>,
        compressedSummary: freezed == compressedSummary
            ? _value.compressedSummary
            : compressedSummary // ignore: cast_nullable_to_non_nullable
                  as HistorySummary?,
        liveTokenCount: null == liveTokenCount
            ? _value.liveTokenCount
            : liveTokenCount // ignore: cast_nullable_to_non_nullable
                  as int,
        compressedTokenCount: null == compressedTokenCount
            ? _value.compressedTokenCount
            : compressedTokenCount // ignore: cast_nullable_to_non_nullable
                  as int,
        totalHistoryMessages: null == totalHistoryMessages
            ? _value.totalHistoryMessages
            : totalHistoryMessages // ignore: cast_nullable_to_non_nullable
                  as int,
        liveMessageCount: null == liveMessageCount
            ? _value.liveMessageCount
            : liveMessageCount // ignore: cast_nullable_to_non_nullable
                  as int,
        removedMessageCount: null == removedMessageCount
            ? _value.removedMessageCount
            : removedMessageCount // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$HistoryStateImpl implements _HistoryState {
  const _$HistoryStateImpl({
    required final List<ChatMessage> liveMessages,
    required final List<ChatMessage> removedMessages,
    required this.compressedSummary,
    required this.liveTokenCount,
    required this.compressedTokenCount,
    required this.totalHistoryMessages,
    required this.liveMessageCount,
    required this.removedMessageCount,
  }) : _liveMessages = liveMessages,
       _removedMessages = removedMessages;

  factory _$HistoryStateImpl.fromJson(Map<String, dynamic> json) =>
      _$$HistoryStateImplFromJson(json);

  final List<ChatMessage> _liveMessages;
  @override
  List<ChatMessage> get liveMessages {
    if (_liveMessages is EqualUnmodifiableListView) return _liveMessages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_liveMessages);
  }

  // Currently in context
  final List<ChatMessage> _removedMessages;
  // Currently in context
  @override
  List<ChatMessage> get removedMessages {
    if (_removedMessages is EqualUnmodifiableListView) return _removedMessages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_removedMessages);
  }

  // Truncated from context
  @override
  final HistorySummary? compressedSummary;
  @override
  final int liveTokenCount;
  @override
  final int compressedTokenCount;
  @override
  final int totalHistoryMessages;
  @override
  final int liveMessageCount;
  @override
  final int removedMessageCount;

  @override
  String toString() {
    return 'HistoryState(liveMessages: $liveMessages, removedMessages: $removedMessages, compressedSummary: $compressedSummary, liveTokenCount: $liveTokenCount, compressedTokenCount: $compressedTokenCount, totalHistoryMessages: $totalHistoryMessages, liveMessageCount: $liveMessageCount, removedMessageCount: $removedMessageCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HistoryStateImpl &&
            const DeepCollectionEquality().equals(
              other._liveMessages,
              _liveMessages,
            ) &&
            const DeepCollectionEquality().equals(
              other._removedMessages,
              _removedMessages,
            ) &&
            (identical(other.compressedSummary, compressedSummary) ||
                other.compressedSummary == compressedSummary) &&
            (identical(other.liveTokenCount, liveTokenCount) ||
                other.liveTokenCount == liveTokenCount) &&
            (identical(other.compressedTokenCount, compressedTokenCount) ||
                other.compressedTokenCount == compressedTokenCount) &&
            (identical(other.totalHistoryMessages, totalHistoryMessages) ||
                other.totalHistoryMessages == totalHistoryMessages) &&
            (identical(other.liveMessageCount, liveMessageCount) ||
                other.liveMessageCount == liveMessageCount) &&
            (identical(other.removedMessageCount, removedMessageCount) ||
                other.removedMessageCount == removedMessageCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_liveMessages),
    const DeepCollectionEquality().hash(_removedMessages),
    compressedSummary,
    liveTokenCount,
    compressedTokenCount,
    totalHistoryMessages,
    liveMessageCount,
    removedMessageCount,
  );

  /// Create a copy of HistoryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HistoryStateImplCopyWith<_$HistoryStateImpl> get copyWith =>
      __$$HistoryStateImplCopyWithImpl<_$HistoryStateImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HistoryStateImplToJson(this);
  }
}

abstract class _HistoryState implements HistoryState {
  const factory _HistoryState({
    required final List<ChatMessage> liveMessages,
    required final List<ChatMessage> removedMessages,
    required final HistorySummary? compressedSummary,
    required final int liveTokenCount,
    required final int compressedTokenCount,
    required final int totalHistoryMessages,
    required final int liveMessageCount,
    required final int removedMessageCount,
  }) = _$HistoryStateImpl;

  factory _HistoryState.fromJson(Map<String, dynamic> json) =
      _$HistoryStateImpl.fromJson;

  @override
  List<ChatMessage> get liveMessages; // Currently in context
  @override
  List<ChatMessage> get removedMessages; // Truncated from context
  @override
  HistorySummary? get compressedSummary;
  @override
  int get liveTokenCount;
  @override
  int get compressedTokenCount;
  @override
  int get totalHistoryMessages;
  @override
  int get liveMessageCount;
  @override
  int get removedMessageCount;

  /// Create a copy of HistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HistoryStateImplCopyWith<_$HistoryStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
