import '../entities/chat_session.dart';
import '../repositories/chat_repository.dart';

class GetChats {
  final ChatRepository _repository;

  GetChats(this._repository);

  Future<List<ChatSession>> call({String? characterId}) async {
    return _repository.getChats(characterId: characterId);
  }

  Future<ChatSession?> byId(String id) async {
    return _repository.getChatById(id);
  }
}
