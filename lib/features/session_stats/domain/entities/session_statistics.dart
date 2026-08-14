import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_statistics.freezed.dart';
part 'session_statistics.g.dart';

@freezed
class SessionStatistics with _$SessionStatistics {
  const factory SessionStatistics({
    // Token breakdown
    @Default(0) int promptTokens,
    @Default(0) int systemTokens,
    @Default(0) int historyTokens,
    @Default(0) int knowledgeTokens,
    @Default(0) int memoryTokens,

    // Performance
    @Default(Duration.zero) Duration timeToFirstToken,
    @Default(0.0) double tokensPerSecond,

    // Context
    @Default(0.0) double contextUsagePercent,
    @Default(4096) int contextLimit,

    // Model info
    @Default('None') String modelName,
    @Default('N/A') String quantization,

    // Lore
    @Default(0) int activeLoreEntries,

    // Message stats
    @Default(0) int totalMessages,
    @Default(0) int liveMessages,
    @Default(0) int truncatedMessages,
  }) = _SessionStatistics;

  factory SessionStatistics.fromJson(Map<String, dynamic> json) =>
      _$SessionStatisticsFromJson(json);
}
