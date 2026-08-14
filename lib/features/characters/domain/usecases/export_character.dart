import '../entities/character.dart';
import '../repositories/character_repository.dart';

class ExportCharacter {
  final CharacterRepository _repository;

  ExportCharacter(this._repository);

  Future<void> call(Character character, String exportPath, {bool asPng = true}) async {
    return _repository.exportCharacterToPath(character, exportPath, asPng: asPng);
  }
}
