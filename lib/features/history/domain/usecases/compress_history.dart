import 'package:uuid/uuid.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/domain/entities/history_summary.dart';
import '../../data/services/compression_service.dart';

class CompressHistory {
  final CompressionService _compressionService;

  CompressHistory(this._compressionService);

  /// Generates a fresh summary from the given removed messages.
  /// Always summarizes the entire set of removed messages to prevent drift.
  Future<HistorySummary> call({
    required String chatId,
    required List<ChatMessage> removedMessages,
  }) async {
    if (removedMessages.isEmpty) {
      throw ArgumentError('Cannot compress empty history.');
    }

    final content = await _compressionService.generateSummary(
      removedMessages: removedMessages,
    );

    final tokenCount = await _compressionService.countSummaryTokens(content);

    return HistorySummary(
      id: const Uuid().v4(),
      chatId: chatId,
      content: content,
      tokenCount: tokenCount,
      messagesCompressed: removedMessages.length,
      isManuallyEdited: false,
      generatedAt: DateTime.now(),
    );
  }
}
