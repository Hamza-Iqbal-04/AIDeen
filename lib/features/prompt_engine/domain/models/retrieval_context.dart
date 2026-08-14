import '../../../chat/domain/entities/chat_message.dart';

class RetrievalContext {
  /// Raw text of the current user message.
  final String currentUserMessage;

  /// Recent conversation turns, ordered newest-first.
  final List<ChatMessage> recentTurns;

  /// The chat this retrieval belongs to.
  final String chatId;

  /// The character associated with the chat.
  final String? characterId;

  /// Remaining token budget for dynamic knowledge injection.
  final int availableBudget;

  /// Pre-computed embedding vector for the current user message.
  final List<double>? currentMessageEmbedding;

  /// Named entities extracted from current message / recent turns.
  final List<String>? extractedEntities;

  /// The primary active conversational entity tracked by EntityResolver.
  final String? activeConversationalEntity;

  /// Entities whose lore was recently successfully retrieved and injected.
  final List<String> recentlyRetrievedEntities;

  /// Entities detected in recent conversation text.
  final List<String> recentlyMentionedEntities;

  /// Character identity seed (e.g. [character.name]).
  final List<String> characterSeeds;

  /// Keyword document frequency map built during lorebook loading.
  final Map<String, int> keywordDf;

  /// Total count of active lore entries in the loaded lorebooks.
  final int totalActiveLoreEntries;

  const RetrievalContext({
    required this.currentUserMessage,
    required this.recentTurns,
    required this.chatId,
    required this.characterId,
    required this.availableBudget,
    this.currentMessageEmbedding,
    this.extractedEntities,
    this.activeConversationalEntity,
    this.recentlyRetrievedEntities = const [],
    this.recentlyMentionedEntities = const [],
    this.characterSeeds = const [],
    this.keywordDf = const {},
    this.totalActiveLoreEntries = 0,
  });
}
