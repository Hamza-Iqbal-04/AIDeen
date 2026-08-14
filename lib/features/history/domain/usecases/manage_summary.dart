import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/domain/entities/history_summary.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import 'compress_history.dart';

class ManageSummary {
  final ChatRepository _chatRepository;
  final CompressHistory _compressHistory;

  ManageSummary({
    required ChatRepository chatRepository,
    required CompressHistory compressHistory,
  })  : _chatRepository = chatRepository,
        _compressHistory = compressHistory;

  Future<List<HistorySummary>> getSummaries(String chatId) {
    return _chatRepository.getHistorySummaries(chatId);
  }

  Future<void> saveSummary(HistorySummary summary) {
    return _chatRepository.saveHistorySummary(summary);
  }

  Future<void> deleteSummary(String id) {
    return _chatRepository.deleteHistorySummary(id);
  }

  /// Regenerates a fresh consolidated summary from all removed messages.
  /// Replaces any existing summaries for the chat session.
  Future<HistorySummary> regenerateConsolidatedSummary({
    required String chatId,
    required List<ChatMessage> removedMessages,
  }) async {
    // Generate new summary
    final newSummary = await _compressHistory(
      chatId: chatId,
      removedMessages: removedMessages,
    );

    // Remove existing ones
    final existing = await _chatRepository.getHistorySummaries(chatId);
    for (final s in existing) {
      await _chatRepository.deleteHistorySummary(s.id);
    }

    // Save the new consolidated summary
    await _chatRepository.saveHistorySummary(newSummary);

    return newSummary;
  }
}
