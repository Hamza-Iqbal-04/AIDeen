// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_statistics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SessionStatistics _$SessionStatisticsFromJson(Map<String, dynamic> json) {
  return _SessionStatistics.fromJson(json);
}

/// @nodoc
mixin _$SessionStatistics {
  // Token breakdown
  int get promptTokens => throw _privateConstructorUsedError;
  int get systemTokens => throw _privateConstructorUsedError;
  int get historyTokens => throw _privateConstructorUsedError;
  int get knowledgeTokens => throw _privateConstructorUsedError;
  int get memoryTokens => throw _privateConstructorUsedError; // Performance
  Duration get timeToFirstToken => throw _privateConstructorUsedError;
  double get tokensPerSecond => throw _privateConstructorUsedError; // Context
  double get contextUsagePercent => throw _privateConstructorUsedError;
  int get contextLimit => throw _privateConstructorUsedError; // Model info
  String get modelName => throw _privateConstructorUsedError;
  String get quantization => throw _privateConstructorUsedError; // Lore
  int get activeLoreEntries =>
      throw _privateConstructorUsedError; // Message stats
  int get totalMessages => throw _privateConstructorUsedError;
  int get liveMessages => throw _privateConstructorUsedError;
  int get truncatedMessages => throw _privateConstructorUsedError;

  /// Serializes this SessionStatistics to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SessionStatistics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SessionStatisticsCopyWith<SessionStatistics> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SessionStatisticsCopyWith<$Res> {
  factory $SessionStatisticsCopyWith(
    SessionStatistics value,
    $Res Function(SessionStatistics) then,
  ) = _$SessionStatisticsCopyWithImpl<$Res, SessionStatistics>;
  @useResult
  $Res call({
    int promptTokens,
    int systemTokens,
    int historyTokens,
    int knowledgeTokens,
    int memoryTokens,
    Duration timeToFirstToken,
    double tokensPerSecond,
    double contextUsagePercent,
    int contextLimit,
    String modelName,
    String quantization,
    int activeLoreEntries,
    int totalMessages,
    int liveMessages,
    int truncatedMessages,
  });
}

/// @nodoc
class _$SessionStatisticsCopyWithImpl<$Res, $Val extends SessionStatistics>
    implements $SessionStatisticsCopyWith<$Res> {
  _$SessionStatisticsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SessionStatistics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? promptTokens = null,
    Object? systemTokens = null,
    Object? historyTokens = null,
    Object? knowledgeTokens = null,
    Object? memoryTokens = null,
    Object? timeToFirstToken = null,
    Object? tokensPerSecond = null,
    Object? contextUsagePercent = null,
    Object? contextLimit = null,
    Object? modelName = null,
    Object? quantization = null,
    Object? activeLoreEntries = null,
    Object? totalMessages = null,
    Object? liveMessages = null,
    Object? truncatedMessages = null,
  }) {
    return _then(
      _value.copyWith(
            promptTokens: null == promptTokens
                ? _value.promptTokens
                : promptTokens // ignore: cast_nullable_to_non_nullable
                      as int,
            systemTokens: null == systemTokens
                ? _value.systemTokens
                : systemTokens // ignore: cast_nullable_to_non_nullable
                      as int,
            historyTokens: null == historyTokens
                ? _value.historyTokens
                : historyTokens // ignore: cast_nullable_to_non_nullable
                      as int,
            knowledgeTokens: null == knowledgeTokens
                ? _value.knowledgeTokens
                : knowledgeTokens // ignore: cast_nullable_to_non_nullable
                      as int,
            memoryTokens: null == memoryTokens
                ? _value.memoryTokens
                : memoryTokens // ignore: cast_nullable_to_non_nullable
                      as int,
            timeToFirstToken: null == timeToFirstToken
                ? _value.timeToFirstToken
                : timeToFirstToken // ignore: cast_nullable_to_non_nullable
                      as Duration,
            tokensPerSecond: null == tokensPerSecond
                ? _value.tokensPerSecond
                : tokensPerSecond // ignore: cast_nullable_to_non_nullable
                      as double,
            contextUsagePercent: null == contextUsagePercent
                ? _value.contextUsagePercent
                : contextUsagePercent // ignore: cast_nullable_to_non_nullable
                      as double,
            contextLimit: null == contextLimit
                ? _value.contextLimit
                : contextLimit // ignore: cast_nullable_to_non_nullable
                      as int,
            modelName: null == modelName
                ? _value.modelName
                : modelName // ignore: cast_nullable_to_non_nullable
                      as String,
            quantization: null == quantization
                ? _value.quantization
                : quantization // ignore: cast_nullable_to_non_nullable
                      as String,
            activeLoreEntries: null == activeLoreEntries
                ? _value.activeLoreEntries
                : activeLoreEntries // ignore: cast_nullable_to_non_nullable
                      as int,
            totalMessages: null == totalMessages
                ? _value.totalMessages
                : totalMessages // ignore: cast_nullable_to_non_nullable
                      as int,
            liveMessages: null == liveMessages
                ? _value.liveMessages
                : liveMessages // ignore: cast_nullable_to_non_nullable
                      as int,
            truncatedMessages: null == truncatedMessages
                ? _value.truncatedMessages
                : truncatedMessages // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SessionStatisticsImplCopyWith<$Res>
    implements $SessionStatisticsCopyWith<$Res> {
  factory _$$SessionStatisticsImplCopyWith(
    _$SessionStatisticsImpl value,
    $Res Function(_$SessionStatisticsImpl) then,
  ) = __$$SessionStatisticsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int promptTokens,
    int systemTokens,
    int historyTokens,
    int knowledgeTokens,
    int memoryTokens,
    Duration timeToFirstToken,
    double tokensPerSecond,
    double contextUsagePercent,
    int contextLimit,
    String modelName,
    String quantization,
    int activeLoreEntries,
    int totalMessages,
    int liveMessages,
    int truncatedMessages,
  });
}

/// @nodoc
class __$$SessionStatisticsImplCopyWithImpl<$Res>
    extends _$SessionStatisticsCopyWithImpl<$Res, _$SessionStatisticsImpl>
    implements _$$SessionStatisticsImplCopyWith<$Res> {
  __$$SessionStatisticsImplCopyWithImpl(
    _$SessionStatisticsImpl _value,
    $Res Function(_$SessionStatisticsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SessionStatistics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? promptTokens = null,
    Object? systemTokens = null,
    Object? historyTokens = null,
    Object? knowledgeTokens = null,
    Object? memoryTokens = null,
    Object? timeToFirstToken = null,
    Object? tokensPerSecond = null,
    Object? contextUsagePercent = null,
    Object? contextLimit = null,
    Object? modelName = null,
    Object? quantization = null,
    Object? activeLoreEntries = null,
    Object? totalMessages = null,
    Object? liveMessages = null,
    Object? truncatedMessages = null,
  }) {
    return _then(
      _$SessionStatisticsImpl(
        promptTokens: null == promptTokens
            ? _value.promptTokens
            : promptTokens // ignore: cast_nullable_to_non_nullable
                  as int,
        systemTokens: null == systemTokens
            ? _value.systemTokens
            : systemTokens // ignore: cast_nullable_to_non_nullable
                  as int,
        historyTokens: null == historyTokens
            ? _value.historyTokens
            : historyTokens // ignore: cast_nullable_to_non_nullable
                  as int,
        knowledgeTokens: null == knowledgeTokens
            ? _value.knowledgeTokens
            : knowledgeTokens // ignore: cast_nullable_to_non_nullable
                  as int,
        memoryTokens: null == memoryTokens
            ? _value.memoryTokens
            : memoryTokens // ignore: cast_nullable_to_non_nullable
                  as int,
        timeToFirstToken: null == timeToFirstToken
            ? _value.timeToFirstToken
            : timeToFirstToken // ignore: cast_nullable_to_non_nullable
                  as Duration,
        tokensPerSecond: null == tokensPerSecond
            ? _value.tokensPerSecond
            : tokensPerSecond // ignore: cast_nullable_to_non_nullable
                  as double,
        contextUsagePercent: null == contextUsagePercent
            ? _value.contextUsagePercent
            : contextUsagePercent // ignore: cast_nullable_to_non_nullable
                  as double,
        contextLimit: null == contextLimit
            ? _value.contextLimit
            : contextLimit // ignore: cast_nullable_to_non_nullable
                  as int,
        modelName: null == modelName
            ? _value.modelName
            : modelName // ignore: cast_nullable_to_non_nullable
                  as String,
        quantization: null == quantization
            ? _value.quantization
            : quantization // ignore: cast_nullable_to_non_nullable
                  as String,
        activeLoreEntries: null == activeLoreEntries
            ? _value.activeLoreEntries
            : activeLoreEntries // ignore: cast_nullable_to_non_nullable
                  as int,
        totalMessages: null == totalMessages
            ? _value.totalMessages
            : totalMessages // ignore: cast_nullable_to_non_nullable
                  as int,
        liveMessages: null == liveMessages
            ? _value.liveMessages
            : liveMessages // ignore: cast_nullable_to_non_nullable
                  as int,
        truncatedMessages: null == truncatedMessages
            ? _value.truncatedMessages
            : truncatedMessages // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SessionStatisticsImpl implements _SessionStatistics {
  const _$SessionStatisticsImpl({
    this.promptTokens = 0,
    this.systemTokens = 0,
    this.historyTokens = 0,
    this.knowledgeTokens = 0,
    this.memoryTokens = 0,
    this.timeToFirstToken = Duration.zero,
    this.tokensPerSecond = 0.0,
    this.contextUsagePercent = 0.0,
    this.contextLimit = 4096,
    this.modelName = 'None',
    this.quantization = 'N/A',
    this.activeLoreEntries = 0,
    this.totalMessages = 0,
    this.liveMessages = 0,
    this.truncatedMessages = 0,
  });

  factory _$SessionStatisticsImpl.fromJson(Map<String, dynamic> json) =>
      _$$SessionStatisticsImplFromJson(json);

  // Token breakdown
  @override
  @JsonKey()
  final int promptTokens;
  @override
  @JsonKey()
  final int systemTokens;
  @override
  @JsonKey()
  final int historyTokens;
  @override
  @JsonKey()
  final int knowledgeTokens;
  @override
  @JsonKey()
  final int memoryTokens;
  // Performance
  @override
  @JsonKey()
  final Duration timeToFirstToken;
  @override
  @JsonKey()
  final double tokensPerSecond;
  // Context
  @override
  @JsonKey()
  final double contextUsagePercent;
  @override
  @JsonKey()
  final int contextLimit;
  // Model info
  @override
  @JsonKey()
  final String modelName;
  @override
  @JsonKey()
  final String quantization;
  // Lore
  @override
  @JsonKey()
  final int activeLoreEntries;
  // Message stats
  @override
  @JsonKey()
  final int totalMessages;
  @override
  @JsonKey()
  final int liveMessages;
  @override
  @JsonKey()
  final int truncatedMessages;

  @override
  String toString() {
    return 'SessionStatistics(promptTokens: $promptTokens, systemTokens: $systemTokens, historyTokens: $historyTokens, knowledgeTokens: $knowledgeTokens, memoryTokens: $memoryTokens, timeToFirstToken: $timeToFirstToken, tokensPerSecond: $tokensPerSecond, contextUsagePercent: $contextUsagePercent, contextLimit: $contextLimit, modelName: $modelName, quantization: $quantization, activeLoreEntries: $activeLoreEntries, totalMessages: $totalMessages, liveMessages: $liveMessages, truncatedMessages: $truncatedMessages)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SessionStatisticsImpl &&
            (identical(other.promptTokens, promptTokens) ||
                other.promptTokens == promptTokens) &&
            (identical(other.systemTokens, systemTokens) ||
                other.systemTokens == systemTokens) &&
            (identical(other.historyTokens, historyTokens) ||
                other.historyTokens == historyTokens) &&
            (identical(other.knowledgeTokens, knowledgeTokens) ||
                other.knowledgeTokens == knowledgeTokens) &&
            (identical(other.memoryTokens, memoryTokens) ||
                other.memoryTokens == memoryTokens) &&
            (identical(other.timeToFirstToken, timeToFirstToken) ||
                other.timeToFirstToken == timeToFirstToken) &&
            (identical(other.tokensPerSecond, tokensPerSecond) ||
                other.tokensPerSecond == tokensPerSecond) &&
            (identical(other.contextUsagePercent, contextUsagePercent) ||
                other.contextUsagePercent == contextUsagePercent) &&
            (identical(other.contextLimit, contextLimit) ||
                other.contextLimit == contextLimit) &&
            (identical(other.modelName, modelName) ||
                other.modelName == modelName) &&
            (identical(other.quantization, quantization) ||
                other.quantization == quantization) &&
            (identical(other.activeLoreEntries, activeLoreEntries) ||
                other.activeLoreEntries == activeLoreEntries) &&
            (identical(other.totalMessages, totalMessages) ||
                other.totalMessages == totalMessages) &&
            (identical(other.liveMessages, liveMessages) ||
                other.liveMessages == liveMessages) &&
            (identical(other.truncatedMessages, truncatedMessages) ||
                other.truncatedMessages == truncatedMessages));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    promptTokens,
    systemTokens,
    historyTokens,
    knowledgeTokens,
    memoryTokens,
    timeToFirstToken,
    tokensPerSecond,
    contextUsagePercent,
    contextLimit,
    modelName,
    quantization,
    activeLoreEntries,
    totalMessages,
    liveMessages,
    truncatedMessages,
  );

  /// Create a copy of SessionStatistics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SessionStatisticsImplCopyWith<_$SessionStatisticsImpl> get copyWith =>
      __$$SessionStatisticsImplCopyWithImpl<_$SessionStatisticsImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SessionStatisticsImplToJson(this);
  }
}

abstract class _SessionStatistics implements SessionStatistics {
  const factory _SessionStatistics({
    final int promptTokens,
    final int systemTokens,
    final int historyTokens,
    final int knowledgeTokens,
    final int memoryTokens,
    final Duration timeToFirstToken,
    final double tokensPerSecond,
    final double contextUsagePercent,
    final int contextLimit,
    final String modelName,
    final String quantization,
    final int activeLoreEntries,
    final int totalMessages,
    final int liveMessages,
    final int truncatedMessages,
  }) = _$SessionStatisticsImpl;

  factory _SessionStatistics.fromJson(Map<String, dynamic> json) =
      _$SessionStatisticsImpl.fromJson;

  // Token breakdown
  @override
  int get promptTokens;
  @override
  int get systemTokens;
  @override
  int get historyTokens;
  @override
  int get knowledgeTokens;
  @override
  int get memoryTokens; // Performance
  @override
  Duration get timeToFirstToken;
  @override
  double get tokensPerSecond; // Context
  @override
  double get contextUsagePercent;
  @override
  int get contextLimit; // Model info
  @override
  String get modelName;
  @override
  String get quantization; // Lore
  @override
  int get activeLoreEntries; // Message stats
  @override
  int get totalMessages;
  @override
  int get liveMessages;
  @override
  int get truncatedMessages;

  /// Create a copy of SessionStatistics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SessionStatisticsImplCopyWith<_$SessionStatisticsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
