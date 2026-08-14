import '../../../chat/domain/entities/chat_message.dart';
import '../../../assistant/domain/entities/islamic_assistant_profile.dart';
import '../models/retrieval_context.dart';
import 'entity_resolver.dart';

class RetrievalContextBuilder {
  static RetrievalContext build({
    required String currentUserMessage,
    required List<ChatMessage> recentTurns,
    required String chatId,
    required String? characterId,
    required int availableBudget,
    required EntityResolver entityResolver,
    required IslamicAssistantProfile profile,
  }) {
    // 1. Extract explicit entities detected in current user message
    final extractedEntities = entityResolver.extractEntities(currentUserMessage);

    // 2. Character seeds (character.name ONLY, no tags or descriptions as per requirement 1)
    final List<String> characterSeeds = [];
    if (profile.displayName.trim().isNotEmpty) {
      characterSeeds.add(profile.displayName.trim());
    }

    // 3. Assemble enriched RetrievalContext
    return RetrievalContext(
      currentUserMessage: currentUserMessage,
      recentTurns: recentTurns,
      chatId: chatId,
      characterId: characterId,
      availableBudget: availableBudget,
      extractedEntities: extractedEntities,
      activeConversationalEntity: entityResolver.state.primaryEntity,
      recentlyRetrievedEntities: entityResolver.state.recentlyRetrieved,
      recentlyMentionedEntities: entityResolver.state.recentlyMentioned,
      characterSeeds: characterSeeds,
      keywordDf: entityResolver.keywordDf,
      totalActiveLoreEntries: entityResolver.totalActiveLoreEntries,
    );
  }
}
