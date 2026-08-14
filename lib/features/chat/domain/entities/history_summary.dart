import 'package:freezed_annotation/freezed_annotation.dart';

part 'history_summary.freezed.dart';
part 'history_summary.g.dart';

@freezed
class HistorySummary with _$HistorySummary {
  const factory HistorySummary({
    required String id,
    required String chatId,
    required String content,
    required int tokenCount,
    required int messagesCompressed,
    @Default(false) bool isManuallyEdited,
    required DateTime generatedAt,
  }) = _HistorySummary;

  factory HistorySummary.fromJson(Map<String, dynamic> json) => _$HistorySummaryFromJson(json);
}
