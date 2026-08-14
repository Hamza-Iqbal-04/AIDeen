import '../../domain/entities/character.dart';

abstract class CharacterRepository {
  Future<List<Character>> getCharacters({String? query, List<String>? tags});
  
  Future<Character?> getCharacterById(String id);
  
  Future<void> saveCharacter(Character character);
  
  Future<void> deleteCharacter(String id);
  
  Future<Character> importCharacterFromPath(String filePath);
  
  Future<void> exportCharacterToPath(Character character, String exportPath, {bool asPng = true});
}
