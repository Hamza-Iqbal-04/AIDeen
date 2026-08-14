import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../data/datasources/character_local_datasource.dart';
import '../../data/repositories/character_repository_impl.dart';
import '../../domain/entities/character.dart';
import '../../domain/repositories/character_repository.dart';

final characterLocalDatasourceProvider = Provider<CharacterLocalDatasource>((ref) {
  final db = ref.watch(databaseProvider);
  return CharacterLocalDatasource(db);
});

final characterRepositoryProvider = Provider<CharacterRepository>((ref) {
  final localDatasource = ref.watch(characterLocalDatasourceProvider);
  return CharacterRepositoryImpl(localDatasource);
});

final characterSearchQueryProvider = StateProvider<String>((ref) => '');

final characterSelectedTagsProvider = StateProvider<List<String>>((ref) => <String>[]);

/// Reactive list of characters based on current search query and selected tags
final characterListProvider = FutureProvider<List<Character>>((ref) async {
  final repository = ref.watch(characterRepositoryProvider);
  final query = ref.watch(characterSearchQueryProvider);
  final tags = ref.watch(characterSelectedTagsProvider);
  return repository.getCharacters(query: query, tags: tags);
});

/// Notifier to perform CRUD mutations and trigger reactive list updates
class CharacterOpsNotifier extends StateNotifier<AsyncValue<void>> {
  final CharacterRepository _repository;
  final Ref _ref;

  CharacterOpsNotifier(this._repository, this._ref) : super(const AsyncValue.data(null));

  Future<void> save(Character character) async {
    state = const AsyncValue.loading();
    try {
      await _repository.saveCharacter(character);
      state = const AsyncValue.data(null);
      // Invalidate list to trigger reload
      _ref.invalidate(characterListProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteCharacter(id);
      state = const AsyncValue.data(null);
      _ref.invalidate(characterListProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<Character> import(String filePath) async {
    state = const AsyncValue.loading();
    try {
      final character = await _repository.importCharacterFromPath(filePath);
      state = const AsyncValue.data(null);
      _ref.invalidate(characterListProvider);
      return character;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> export(Character character, String path, {bool asPng = true}) async {
    state = const AsyncValue.loading();
    try {
      await _repository.exportCharacterToPath(character, path, asPng: asPng);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

final characterOpsProvider = StateNotifierProvider<CharacterOpsNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(characterRepositoryProvider);
  return CharacterOpsNotifier(repository, ref);
});
