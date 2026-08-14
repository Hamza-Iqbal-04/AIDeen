import 'package:uuid/uuid.dart';
import '../../../characters/data/datasources/character_local_datasource.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/history_summary.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_local_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatLocalDatasource _chatLocalDatasource;
  final CharacterLocalDatasource _characterLocalDatasource;

  ChatRepositoryImpl({
    required ChatLocalDatasource chatLocalDatasource,
    required CharacterLocalDatasource characterLocalDatasource,
  })  : _chatLocalDatasource = chatLocalDatasource,
        _characterLocalDatasource = characterLocalDatasource;

  @override
  Future<List<ChatSession>> getChats({String? characterId}) async {
    return _chatLocalDatasource.getChats(characterId: characterId);
  }

  @override
  Future<ChatSession?> getChatById(String id) async {
    return _chatLocalDatasource.getChatById(id);
  }

  @override
  Future<ChatSession> createChat(String characterId, String title, {String userName = 'User'}) async {
    final now = DateTime.now();
    final chatSession = ChatSession(
      id: const Uuid().v4(),
      characterId: characterId,
      title: title,
      userName: userName,
      createdAt: now,
      updatedAt: now,
    );

    // 1. Save chat session
    await _chatLocalDatasource.saveChat(chatSession);

    // 2. Fetch character details to insert default greeting
    final character = await _characterLocalDatasource.getCharacterById(characterId);
    if (character != null) {
      // System message pre-load
      if (character.systemPrompt.isNotEmpty) {
        final systemMsg = ChatMessage(
          id: const Uuid().v4(),
          chatId: chatSession.id,
          role: 'system',
          content: character.systemPrompt,
          tokenCount: 0, // Calculated dynamically during execution
          isSummary: false,
          createdAt: now.subtract(const Duration(seconds: 1)),
        );
        await _chatLocalDatasource.saveMessage(systemMsg);
      }

      // First Greeting pre-load
      if (character.greetings.isNotEmpty) {
        final greetingMsg = ChatMessage(
          id: const Uuid().v4(),
          chatId: chatSession.id,
          role: 'assistant',
          content: character.greetings.first,
          tokenCount: 0, // Calculated dynamically during execution
          isSummary: false,
          createdAt: now,
        );
        await _chatLocalDatasource.saveMessage(greetingMsg);
      }
    }

    return chatSession;
  }

  @override
  Future<void> updateChat(ChatSession session) async {
    await _chatLocalDatasource.saveChat(session.copyWith(updatedAt: DateTime.now()));
  }

  @override
  Future<void> deleteChat(String id) async {
    return _chatLocalDatasource.deleteChat(id);
  }

  @override
  Future<List<ChatMessage>> getMessages(String chatId) async {
    return _chatLocalDatasource.getMessages(chatId);
  }

  @override
  Future<void> saveMessage(ChatMessage message) async {
    await _chatLocalDatasource.saveMessage(message);
    
    // Also update chat session updatedAt timestamp
    final session = await _chatLocalDatasource.getChatById(message.chatId);
    if (session != null) {
      await _chatLocalDatasource.saveChat(session.copyWith(updatedAt: DateTime.now()));
    }
  }

  @override
  Future<void> updateMessage(ChatMessage message) async {
    await _chatLocalDatasource.saveMessage(message);
  }

  @override
  Future<void> deleteMessage(String id) async {
    return _chatLocalDatasource.deleteMessage(id);
  }

  @override
  Future<List<HistorySummary>> getHistorySummaries(String chatId) async {
    return _chatLocalDatasource.getHistorySummaries(chatId);
  }

  @override
  Future<void> saveHistorySummary(HistorySummary summary) async {
    return _chatLocalDatasource.saveHistorySummary(summary);
  }

  @override
  Future<void> deleteHistorySummary(String id) async {
    return _chatLocalDatasource.deleteHistorySummary(id);
  }
}
