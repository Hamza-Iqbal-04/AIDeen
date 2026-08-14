import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

class GetMessages {
  final ChatRepository _repository;

  GetMessages(this._repository);

  Future<List<ChatMessage>> call(String chatId) async {
    return _repository.getMessages(chatId);
  }
}
