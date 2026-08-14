import '../entities/character.dart';
import '../repositories/character_repository.dart';

class CrudCharacter {
  final CharacterRepository _repository;

  CrudCharacter(this._repository);

  Future<Character?> get(String id) async {
    return _repository.getCharacterById(id);
  }

  Future<void> save(Character character) async {
    return _repository.saveCharacter(character);
  }

  Future<void> delete(String id) async {
    return _repository.deleteCharacter(id);
  }
}
