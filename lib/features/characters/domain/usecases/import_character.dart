import '../entities/character.dart';
import '../repositories/character_repository.dart';

class ImportCharacter {
  final CharacterRepository _repository;

  ImportCharacter(this._repository);

  Future<Character> call(String filePath) async {
    return _repository.importCharacterFromPath(filePath);
  }
}
