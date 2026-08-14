import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/domain/entities/history_summary.dart';
import '../../data/services/truncation_service.dart';
import '../entities/history_state.dart';

class TruncateHistory {
  final TruncationService _truncationService;

  TruncateHistory(this._truncationService);

  HistoryState call({
    required List<ChatMessage> messages,
    required HistorySummary? currentSummary,
    required int availableTokenBudget,
  }) {
    final result = _truncationService.truncate(
      messages: messages,
      availableTokenBudget: availableTokenBudget,
    );

    return HistoryState(
      liveMessages: result.liveMessages,
      removedMessages: result.removedMessages,
      compressedSummary: currentSummary,
      liveTokenCount: result.liveTokenCount,
      compressedTokenCount: currentSummary?.tokenCount ?? 0,
      totalHistoryMessages: messages.length,
      liveMessageCount: result.liveMessages.length,
      removedMessageCount: result.removedMessages.length,
    );
  }
}
