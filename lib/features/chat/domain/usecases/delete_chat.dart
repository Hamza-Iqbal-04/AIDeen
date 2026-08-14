import '../repositories/chat_repository.dart';

class DeleteChat {
  final ChatRepository _repository;

  DeleteChat(this._repository);

  Future<void> call(String id) async {
    return _repository.deleteChat(id);
  }
}
