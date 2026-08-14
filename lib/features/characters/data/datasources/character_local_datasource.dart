import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../../database/app_database.dart';
import '../../domain/entities/character.dart';
import '../../../voice/domain/entities/voice_playback_settings.dart';

class CharacterLocalDatasource {
  final AppDatabase _db;

  CharacterLocalDatasource(this._db);

  Character _mapToDomain(CharactersTableData row) {
    List<String> greetings = [];
    try {
      final list = json.decode(row.greetingsJson);
      if (list is List) {
        greetings = list.map((e) => e.toString()).toList();
      }
    } catch (_) {}
    if (greetings.isEmpty) greetings.add('Hello!');

    List<String> tags = [];
    try {
      final list = json.decode(row.tagsJson);
      if (list is List) {
        tags = list.map((e) => e.toString()).toList();
      }
    } catch (_) {}

    return Character(
      id: row.id,
      name: row.name,
      description: row.description,
      personality: row.personality,
      scenario: row.scenario,
      greetings: greetings,
      exampleMessages: row.exampleMessages,
      creatorNotes: row.creatorNotes,
      systemPrompt: row.systemPrompt,
      tags: tags,
      avatarBytes: row.avatar,
      enableOnlineImages: row.enableOnlineImages,
      universe: row.universe,
      mediaType: row.mediaType,
      fandomWiki: row.fandomWiki,
      voiceId: row.voiceId,
      voicePlaybackSettings: row.voicePlaybackSettingsJson != null 
          ? () {
              try {
                return VoicePlaybackSettings.fromJson(json.decode(row.voicePlaybackSettingsJson!));
              } catch (_) {
                return null;
              }
            }()
          : null,
      postHistoryInstructions: row.postHistoryInstructions,
      depthPrompt: row.depthPrompt,
      depthPromptDepth: row.depthPromptDepth ?? 0,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  CharactersTableCompanion _mapToCompanion(Character character) {
    return CharactersTableCompanion(
      id: Value(character.id),
      name: Value(character.name),
      description: Value(character.description),
      personality: Value(character.personality),
      scenario: Value(character.scenario),
      greetingsJson: Value(json.encode(character.greetings)),
      exampleMessages: Value(character.exampleMessages),
      creatorNotes: Value(character.creatorNotes),
      systemPrompt: Value(character.systemPrompt),
      tagsJson: Value(json.encode(character.tags)),
      avatar: Value(character.avatarBytes),
      enableOnlineImages: Value(character.enableOnlineImages),
      universe: Value(character.universe),
      mediaType: Value(character.mediaType),
      fandomWiki: Value(character.fandomWiki),
      voiceId: Value(character.voiceId),
      voicePlaybackSettingsJson: Value(character.voicePlaybackSettings != null 
          ? json.encode(character.voicePlaybackSettings!.toJson()) 
          : null),
      postHistoryInstructions: Value(character.postHistoryInstructions),
      depthPrompt: Value(character.depthPrompt),
      depthPromptDepth: Value(character.depthPromptDepth),
      createdAt: Value(character.createdAt),
      updatedAt: Value(character.updatedAt),
    );
  }

  Future<List<Character>> getCharacters({String? query, List<String>? tags}) async {
    final selectQuery = _db.select(_db.charactersTable);

    if (query != null && query.isNotEmpty) {
      final lowerQuery = '%${query.toLowerCase()}%';
      selectQuery.where((tbl) =>
          tbl.name.lower().like(lowerQuery) |
          tbl.description.lower().like(lowerQuery) |
          tbl.personality.lower().like(lowerQuery));
    }

    final rows = await selectQuery.get();
    var domainList = rows.map(_mapToDomain).toList();

    if (tags != null && tags.isNotEmpty) {
      domainList = domainList.where((c) {
        return tags.every((tag) => c.tags.contains(tag));
      }).toList();
    }

    domainList.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return domainList;
  }

  Future<Character?> getCharacterById(String id) async {
    final row = await (_db.select(_db.charactersTable)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    return row != null ? _mapToDomain(row) : null;
  }

  Future<void> saveCharacter(Character character) async {
    await _db.into(_db.charactersTable).insertOnConflictUpdate(_mapToCompanion(character));
  }

  Future<void> deleteCharacter(String id) async {
    await (_db.delete(_db.charactersTable)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<void> importCharacterBook(String characterId, Map<String, dynamic> characterBookJson) async {
    final name = characterBookJson['name']?.toString() ?? 'Character Lorebook';
    final description = characterBookJson['description']?.toString() ?? '';
    final bookId = const Uuid().v4();
    
    await _db.into(_db.loreBooksTable).insert(
      LoreBooksTableCompanion.insert(
        id: bookId,
        name: name,
        description: description,
        characterId: Value(characterId),
        createdAt: DateTime.now(),
      ),
    );

    final rawEntries = characterBookJson['entries'];
    Iterable<dynamic> entriesIterable = [];
    if (rawEntries is Map) {
      entriesIterable = rawEntries.values;
    } else if (rawEntries is List) {
      entriesIterable = rawEntries;
    }

    for (final value in entriesIterable) {
      if (value is Map<String, dynamic>) {
        final keysRaw = value['keys'] ?? value['key'];
        List<String> keys = [];
        if (keysRaw is List) {
          for (final item in keysRaw) {
            final str = item.toString().trim();
            if (str.contains(',')) {
              keys.addAll(str.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
            } else if (str.isNotEmpty) {
              keys.add(str);
            }
          }
        } else if (keysRaw is String) {
          keys = keysRaw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        }

        final secondaryKeysRaw = value['secondary_keys'] ?? value['keysecondary'];
        List<String> secondaryKeys = [];
        if (secondaryKeysRaw is List) {
          for (final item in secondaryKeysRaw) {
            final str = item.toString().trim();
            if (str.contains(',')) {
              secondaryKeys.addAll(str.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
            } else if (str.isNotEmpty) {
              secondaryKeys.add(str);
            }
          }
        } else if (secondaryKeysRaw is String) {
          secondaryKeys = secondaryKeysRaw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        }

        final content = value['content']?.toString() ?? '';
        final priority = (value['priority'] as num?)?.toInt() ?? 10;
        final enabled = (value['enabled'] ?? !(value['disable'] == true)) as bool? ?? true;
        final isConstant = value['constant'] as bool? ?? false;
        final caseSensitive = value['case_sensitive'] as bool? ?? false;

        if (keys.isEmpty && secondaryKeys.isEmpty && content.isEmpty) continue;

        String title = value['name']?.toString() ?? '';
        if (title.isEmpty) title = value['comment']?.toString() ?? '';
        if (title.isEmpty) title = 'Imported Entry';

        final entryId = const Uuid().v4();
        await _db.into(_db.loreEntriesTable).insert(
          LoreEntriesTableCompanion.insert(
            id: entryId,
            bookId: bookId,
            title: title,
            content: content,
            keywordsJson: json.encode(keys),
            secondaryKeywordsJson: json.encode(secondaryKeys),
            priority: Value(priority),
            tokenCount: (content.length / 4).ceil(),
            enabled: Value(enabled),
            isConstant: Value(isConstant),
            caseSensitive: Value(caseSensitive),
            wholeWord: const Value(false),
            useRegex: const Value(false),
            characterId: Value(characterId),
          ),
        );
      }
    }
  }
}
