import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/domain/entities/history_summary.dart';

part 'history_state.freezed.dart';
part 'history_state.g.dart';

@freezed
class HistoryState with _$HistoryState {
  const factory HistoryState({
    required List<ChatMessage> liveMessages,     // Currently in context
    required List<ChatMessage> removedMessages,  // Truncated from context
    required HistorySummary? compressedSummary,
    required int liveTokenCount,
    required int compressedTokenCount,
    required int totalHistoryMessages,
    required int liveMessageCount,
    required int removedMessageCount,
  }) = _HistoryState;

  factory HistoryState.fromJson(Map<String, dynamic> json) => _$HistoryStateFromJson(json);
}
