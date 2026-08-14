import '../../../chat/domain/entities/chat_message.dart';

/// Result of the truncation service containing the live/removed message split.
class TruncationResult {
  /// Messages that fit within the token budget (will be in context).
  final List<ChatMessage> liveMessages;

  /// Messages removed from context (candidates for compression).
  final List<ChatMessage> removedMessages;

  /// Total tokens consumed by live messages.
  final int liveTokenCount;

  /// Total tokens consumed by removed messages.
  final int removedTokenCount;

  const TruncationResult({
    required this.liveMessages,
    required this.removedMessages,
    required this.liveTokenCount,
    required this.removedTokenCount,
  });
}

/// Implements truncate-middle strategy for history management.
///
/// Given a list of messages and a token budget, keeps the N oldest messages
/// for grounding and fills the remaining budget from most recent backward.
/// Everything in between is removed.
class TruncationService {
  /// Number of oldest messages to always preserve (provides grounding context).
  final int keepOldestCount;

  /// Minimum number of tokens to always reserve for generation.
  final int minFreeContext;

  const TruncationService({
    this.keepOldestCount = 4,
    this.minFreeContext = 512,
  });

  /// Applies truncate-middle strategy.
  ///
  /// [messages] should be all chat messages (excluding system), in chronological order.
  /// [availableTokenBudget] is the total token budget available for history
  /// (context_size - system_tokens - lore_tokens - memory_tokens - free_context).
  ///
  /// Returns a [TruncationResult] with the live/removed split.
  TruncationResult truncate({
    required List<ChatMessage> messages,
    required int availableTokenBudget,
  }) {
    if (messages.isEmpty) {
      return const TruncationResult(
        liveMessages: [],
        removedMessages: [],
        liveTokenCount: 0,
        removedTokenCount: 0,
      );
    }

    // If all messages fit, no truncation needed
    final totalTokens = messages.fold<int>(0, (sum, m) => sum + m.tokenCount);
    if (totalTokens <= availableTokenBudget) {
      return TruncationResult(
        liveMessages: List.from(messages),
        removedMessages: const [],
        liveTokenCount: totalTokens,
        removedTokenCount: 0,
      );
    }

    final List<ChatMessage> liveMessagesList = [];
    int budgetUsed = 0;

    // 1. Always keep the latest message (the active prompt/turn)
    final latestMessage = messages.last;
    liveMessagesList.add(latestMessage);
    budgetUsed += latestMessage.tokenCount;

    // Remove latest from candidates we will split
    final otherMessages = messages.sublist(0, messages.length - 1);

    // 2. Reserve oldest grounding messages from the remaining otherMessages
    final int oldestTargetCount = otherMessages.length < keepOldestCount
        ? otherMessages.length
        : keepOldestCount;
    final oldestMessages = otherMessages.sublist(0, oldestTargetCount);
    
    final List<ChatMessage> oldestKept = [];
    for (final msg in oldestMessages) {
      if (budgetUsed + msg.tokenCount <= availableTokenBudget) {
        oldestKept.add(msg);
        budgetUsed += msg.tokenCount;
      } else {
        break;
      }
    }

    // 3. Fill the remaining budget from the newest of the otherMessages backward
    final newestCandidates = otherMessages.sublist(oldestKept.length);
    final List<ChatMessage> newestKept = [];
    
    for (int i = newestCandidates.length - 1; i >= 0; i--) {
      final msg = newestCandidates[i];
      if (budgetUsed + msg.tokenCount <= availableTokenBudget) {
        newestKept.insert(0, msg);
        budgetUsed += msg.tokenCount;
      } else {
        break;
      }
    }

    // 4. Combine in chronological order: oldestKept + newestKept + latestMessage
    final liveMessages = [...oldestKept, ...newestKept, latestMessage];
    final liveSet = liveMessages.map((m) => m.id).toSet();
    final removedMessages = messages.where((m) => !liveSet.contains(m.id)).toList();

    return TruncationResult(
      liveMessages: liveMessages,
      removedMessages: removedMessages,
      liveTokenCount: budgetUsed,
      removedTokenCount: totalTokens - budgetUsed,
    );
  }
}
