import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import '../../domain/entities/character.dart';
import '../../domain/repositories/character_repository.dart';
import '../datasources/character_local_datasource.dart';
import '../models/character_card_mapper.dart';
import '../models/png_card_parser.dart';

class CharacterRepositoryImpl implements CharacterRepository {
  final CharacterLocalDatasource _localDatasource;

  CharacterRepositoryImpl(this._localDatasource);

  /// 1x1 transparent pixel PNG to use as a fallback when exporting without a profile picture
  static final Uint8List transparentPng = Uint8List.fromList([
    137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 
    0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 
    0, 0, 0, 11, 73, 68, 65, 84, 120, 156, 99, 96, 0, 0, 0, 
    2, 0, 1, 226, 33, 188, 51, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130
  ]);

  @override
  Future<List<Character>> getCharacters({String? query, List<String>? tags}) async {
    return _localDatasource.getCharacters(query: query, tags: tags);
  }

  @override
  Future<Character?> getCharacterById(String id) async {
    return _localDatasource.getCharacterById(id);
  }

  @override
  Future<void> saveCharacter(Character character) async {
    final updated = character.copyWith(updatedAt: DateTime.now());
    return _localDatasource.saveCharacter(updated);
  }

  @override
  Future<void> deleteCharacter(String id) async {
    return _localDatasource.deleteCharacter(id);
  }

  @override
  Future<Character> importCharacterFromPath(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Import file does not exist: $filePath');
    }

    final bytes = await file.readAsBytes();
    final isPng = _isPngFile(bytes);

    Character character;
    Map<String, dynamic> jsonMap;

    if (isPng) {
      final jsonMetadata = PngCardParser.extractMetadata(bytes);
      if (jsonMetadata == null) {
        throw Exception('Selected PNG does not contain character card metadata (chara/ccv3 text chunks).');
      }

      jsonMap = json.decode(jsonMetadata);
      character = CharacterCardMapper.fromJson(jsonMap, avatarBytes: bytes);
    } else {
      // Treat as JSON file
      final jsonString = utf8.decode(bytes);
      jsonMap = json.decode(jsonString);
      character = CharacterCardMapper.fromJson(jsonMap);
    }

    // Persist imported character
    await saveCharacter(character);

    // Auto-import character book (lorebook) if present in card metadata
    final Map<String, dynamic> data = (jsonMap['data'] is Map<String, dynamic>)
        ? jsonMap['data'] as Map<String, dynamic>
        : jsonMap;

    if (data.containsKey('character_book') && data['character_book'] is Map<String, dynamic>) {
      final characterBook = data['character_book'] as Map<String, dynamic>;
      try {
        await _localDatasource.importCharacterBook(character.id, characterBook);
      } catch (_) {
        // Soft fail so the character card is still loaded successfully if lorebook format is corrupt
      }
    }

    return character;
  }

  @override
  Future<void> exportCharacterToPath(Character character, String exportPath, {bool asPng = true}) async {
    final file = File(exportPath);
    
    // Ensure parent directories exist
    await file.parent.create(recursive: true);

    if (asPng) {
      final sourcePngBytes = character.avatarBytes ?? transparentPng;
      final jsonV2 = CharacterCardMapper.toJsonV2(character);
      final jsonString = json.encode(jsonV2);
      
      final modifiedPngBytes = PngCardParser.insertMetadata(sourcePngBytes, 'chara', jsonString);
      await file.writeAsBytes(modifiedPngBytes);
    } else {
      final jsonV2 = CharacterCardMapper.toJsonV2(character);
      final encoder = const JsonEncoder.withIndent('  ');
      final jsonString = encoder.convert(jsonV2);
      await file.writeAsString(jsonString);
    }
  }

  bool _isPngFile(Uint8List bytes) {
    if (bytes.length < 4) return false;
    return bytes[0] == 0x89 && 
           bytes[1] == 0x50 && 
           bytes[2] == 0x4E && 
           bytes[3] == 0x47;
  }
}
