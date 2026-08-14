import '../entities/chat_session.dart';
import '../repositories/chat_repository.dart';

class CreateChat {
  final ChatRepository _repository;

  CreateChat(this._repository);

  Future<ChatSession> call(String characterId, String title, {String userName = 'User'}) async {
    return _repository.createChat(characterId, title, userName: userName);
  }
}
