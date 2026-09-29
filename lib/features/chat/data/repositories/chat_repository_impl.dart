import 'package:uuid/uuid.dart';

import '../../domain/entities/chat_session.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/history_summary.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../../prompt_engine/domain/models/citation_record.dart';
import '../datasources/chat_local_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatLocalDatasource _chatLocalDatasource;
  

  ChatRepositoryImpl({
    required ChatLocalDatasource chatLocalDatasource,
  }) : _chatLocalDatasource = chatLocalDatasource;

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

    // Default Greeting pre-load
    final greetingMsg = ChatMessage(
      id: const Uuid().v4(),
      chatId: chatSession.id,
      role: 'assistant',
      content: 'As-salamu alaykum! I am AIDeen, your private Islamic AI assistant. How can I help you today?',
      tokenCount: 0, 
      isSummary: false,
      createdAt: now,
    );
    await _chatLocalDatasource.saveMessage(greetingMsg);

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
  Future<List<CitationRecord>> getCitations(String chatId) async {
    return _chatLocalDatasource.getCitations(chatId);
  }

  @override
  Future<void> saveCitations(List<CitationRecord> citations) async {
    return _chatLocalDatasource.saveCitations(citations);
  }

  @override
  Future<void> deleteCitationsForMessage(String messageId) async {
    return _chatLocalDatasource.deleteCitationsForMessage(messageId);
  }

  @override
  Future<void> deleteCitationsForChat(String chatId) async {
    return _chatLocalDatasource.deleteCitationsForChat(chatId);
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
