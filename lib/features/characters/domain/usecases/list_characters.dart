import '../entities/character.dart';
import '../repositories/character_repository.dart';

class ListCharacters {
  final CharacterRepository _repository;

  ListCharacters(this._repository);

  Future<List<Character>> call({String? query, List<String>? tags}) async {
    return _repository.getCharacters(query: query, tags: tags);
  }
}
