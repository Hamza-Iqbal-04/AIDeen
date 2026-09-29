import '../entities/chat_session.dart';
import '../entities/chat_message.dart';
import '../entities/history_summary.dart';
import '../../../prompt_engine/domain/models/citation_record.dart';

abstract class ChatRepository {
  Future<List<ChatSession>> getChats({String? characterId});
  
  Future<ChatSession?> getChatById(String id);
  
  Future<ChatSession> createChat(String characterId, String title, {String userName = 'User'});
  
  Future<void> updateChat(ChatSession session);
  
  Future<void> deleteChat(String id);
  
  Future<List<ChatMessage>> getMessages(String chatId);
  
  Future<void> saveMessage(ChatMessage message);
  
  Future<void> updateMessage(ChatMessage message);
  
  Future<void> deleteMessage(String id);

  Future<List<CitationRecord>> getCitations(String chatId);

  Future<void> saveCitations(List<CitationRecord> citations);

  Future<void> deleteCitationsForMessage(String messageId);

  Future<void> deleteCitationsForChat(String chatId);

  Future<List<HistorySummary>> getHistorySummaries(String chatId);

  Future<void> saveHistorySummary(HistorySummary summary);

  Future<void> deleteHistorySummary(String id);
}
