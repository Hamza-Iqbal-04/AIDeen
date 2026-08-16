import '../models/islamic_model_preset.dart';
import 'islamic_prompt_formatter.dart';

class PrunedPromptContext {
  final String systemPrompt;
  final String? evidenceBlock;
  final List<ChatMessageTurn> retainedHistory;
  final String currentUserMessage;
  final int totalEstimatedTokens;
  final int prunedTurnsCount;

  const PrunedPromptContext({
    required this.systemPrompt,
    this.evidenceBlock,
    required this.retainedHistory,
    required this.currentUserMessage,
    required this.totalEstimatedTokens,
    required this.prunedTurnsCount,
  });
}

class IslamicContextPruner {
  /// Estimates tokens from character count using standard ~3.8 chars per token ratio for multilingual/Arabic text.
  static int estimateTokens(String text) {
    if (text.isEmpty) return 0;
    return (text.length / 3.8).ceil();
  }

  /// Prunes conversation history to strictly fit within the target model context window,
  /// while permanently preserving the Canonical Evidence Block and System Policy.
  static PrunedPromptContext prune({
    required String systemPrompt,
    String? evidenceBlock,
    List<ChatMessageTurn> conversationHistory = const [],
    required String currentUserMessage,
    int maxContextTokens = 8192,
    int reserveTokensForGeneration = 1024,
  }) {
    final availableBudget = maxContextTokens - reserveTokensForGeneration;

    // 1. Mandatory Core Tokens (System Policy + Evidence Block + Current Query)
    final systemTokens = estimateTokens(systemPrompt);
    final evidenceTokens = evidenceBlock != null ? estimateTokens(evidenceBlock) : 0;
    final queryTokens = estimateTokens(currentUserMessage);
    final mandatoryCoreTokens = systemTokens + evidenceTokens + queryTokens;

    if (mandatoryCoreTokens >= availableBudget) {
      // Return bare mandatory core if budget is extremely tight
      return PrunedPromptContext(
        systemPrompt: systemPrompt,
        evidenceBlock: evidenceBlock,
        retainedHistory: const [],
        currentUserMessage: currentUserMessage,
        totalEstimatedTokens: mandatoryCoreTokens,
        prunedTurnsCount: conversationHistory.length,
      );
    }

    final historyBudget = availableBudget - mandatoryCoreTokens;
    final List<ChatMessageTurn> retainedTurns = [];
    int currentHistoryTokens = 0;
    int prunedCount = 0;

    // 2. Iterate backwards from latest turns to oldest
    for (int i = conversationHistory.length - 1; i >= 0; i--) {
      final turn = conversationHistory[i];
      final turnTokens = estimateTokens(turn.content) + 4; // +4 for special tokens

      if (currentHistoryTokens + turnTokens <= historyBudget) {
        retainedTurns.insert(0, turn);
        currentHistoryTokens += turnTokens;
      } else {
        prunedCount++;
      }
    }

    return PrunedPromptContext(
      systemPrompt: systemPrompt,
      evidenceBlock: evidenceBlock,
      retainedHistory: retainedTurns,
      currentUserMessage: currentUserMessage,
      totalEstimatedTokens: mandatoryCoreTokens + currentHistoryTokens,
      prunedTurnsCount: prunedCount,
    );
  }
}
