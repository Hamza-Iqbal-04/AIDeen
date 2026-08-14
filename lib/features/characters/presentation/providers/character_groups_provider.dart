import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../database/app_database.dart';
import '../../domain/entities/character_group.dart';

class CharacterGroupsNotifier extends StateNotifier<List<CharacterGroup>> {
  final AppDatabase _db;
  static const _settingsKey = 'character_groups';

  CharacterGroupsNotifier(this._db) : super([]) {
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    try {
      final row = await (_db.select(_db.appSettingsTable)
            ..where((tbl) => tbl.key.equals(_settingsKey)))
          .getSingleOrNull();
      if (row != null) {
        final List<dynamic> decoded = json.decode(row.value);
        state = decoded.map((item) => CharacterGroup.fromJson(item)).toList();
      }
    } catch (_) {}
  }

  Future<void> _saveGroups() async {
    try {
      final value = json.encode(state.map((g) => g.toJson()).toList());
      await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
            AppSettingsTableData(key: _settingsKey, value: value),
          );
    } catch (_) {}
  }

  Future<void> createGroup(String name, {List<String>? initialCharacterIds}) async {
    final newGroup = CharacterGroup(
      id: const Uuid().v4(),
      name: name,
      characterIds: initialCharacterIds ?? [],
    );
    state = [...state, newGroup];
    await _saveGroups();
  }

  Future<void> renameGroup(String id, String newName) async {
    state = state.map((g) {
      if (g.id == id) {
        return g.copyWith(name: newName);
      }
      return g;
    }).toList();
    await _saveGroups();
  }

  Future<void> deleteGroup(String id) async {
    state = state.where((g) => g.id != id).toList();
    await _saveGroups();
  }

  Future<void> updateGroupCharacters(String id, List<String> characterIds) async {
    state = state.map((g) {
      if (g.id == id) {
        return g.copyWith(characterIds: characterIds);
      }
      return g;
    }).toList();
    await _saveGroups();
  }

  Future<void> toggleCharacterInGroup(String groupId, String characterId) async {
    state = state.map((g) {
      if (g.id == groupId) {
        final contains = g.characterIds.contains(characterId);
        final list = List<String>.from(g.characterIds);
        if (contains) {
          list.remove(characterId);
        } else {
          list.add(characterId);
        }
        return g.copyWith(characterIds: list);
      }
      return g;
    }).toList();
    await _saveGroups();
  }
}

final characterGroupsProvider =
    StateNotifierProvider<CharacterGroupsNotifier, List<CharacterGroup>>((ref) {
  final db = ref.watch(databaseProvider);
  return CharacterGroupsNotifier(db);
});

// A provider to track the selected group ID ('all', or custom group ID)
final selectedGroupIdProvider = StateProvider<String>((ref) => 'all');
