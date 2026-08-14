import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../data/datasources/lorebook_local_datasource.dart';
import '../../data/repositories/lorebook_repository_impl.dart';
import '../../domain/entities/lorebook.dart';
import '../../domain/entities/lore_entry.dart';
import '../../domain/entities/lore_activation.dart';
import '../../domain/repositories/lorebook_repository.dart';
import '../../domain/usecases/scan_prompt_for_lore.dart';
import '../../domain/usecases/inspect_lore.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../settings/presentation/providers/chat_defaults_provider.dart';

final lorebookLocalDatasourceProvider = Provider<LorebookLocalDatasource>((ref) {
  final db = ref.watch(databaseProvider);
  return LorebookLocalDatasource(db);
});

final lorebookRepositoryProvider = Provider<LorebookRepository>((ref) {
  final local = ref.watch(lorebookLocalDatasourceProvider);
  return LorebookRepositoryImpl(local);
});

final scanPromptForLoreProvider = Provider<ScanPromptForLore>((ref) {
  final repository = ref.watch(lorebookRepositoryProvider);
  return ScanPromptForLore(repository);
});

final inspectLoreProvider = Provider<InspectLore>((ref) {
  final repository = ref.watch(lorebookRepositoryProvider);
  return InspectLore(repository);
});

/// List of lorebooks for a specific character ID (null means global lorebooks)
final lorebooksListProvider = FutureProvider.family<List<Lorebook>, String?>((ref, characterId) async {
  final repository = ref.watch(lorebookRepositoryProvider);
  return repository.getLorebooks(characterId: characterId);
});

/// List of entries for a specific lorebook ID
final loreEntriesListProvider = FutureProvider.family<List<LoreEntry>, String>((ref, bookId) async {
  final repository = ref.watch(lorebookRepositoryProvider);
  return repository.getLoreEntries(bookId);
});

/// Fetches activated & excluded lore reports for the inspector
final loreActivationsProvider = FutureProvider.family<List<LoreActivation>, String>((ref, chatId) async {
  final inspectLore = ref.watch(inspectLoreProvider);
  final chatDefaults = ref.watch(chatDefaultsProvider);
  final messages = ref.watch(chatMessagesProvider(chatId));
  
  final chatRepo = ref.watch(chatRepositoryProvider);
  final chat = await chatRepo.getChatById(chatId);
  if (chat == null) return [];
  
  final List<ChatMessage> chatTurns = messages.where((m) => m.role != 'system' && !m.isSummary).toList();
  
  final String scanText = chatTurns.isEmpty
      ? ''
      : chatTurns.reversed.take(3).map((m) => m.content).join("\n");
      
  return inspectLore(
    characterId: chat.characterId,
    recentContextText: scanText,
    loreBudget: chatDefaults.loreBudget,
  );
});

class LorebookOpsNotifier extends StateNotifier<AsyncValue<void>> {
  final LorebookRepository _repository;
  final Ref _ref;

  LorebookOpsNotifier(this._repository, this._ref) : super(const AsyncValue.data(null));

  Future<Lorebook> createBook(String name, String? characterId) async {
    state = const AsyncValue.loading();
    try {
      final book = await _repository.createLorebook(name: name, characterId: characterId);
      state = const AsyncValue.data(null);
      _ref.invalidate(lorebooksListProvider(characterId));
      return book;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> saveBook(Lorebook book) async {
    state = const AsyncValue.loading();
    try {
      await _repository.saveLorebook(book);
      state = const AsyncValue.data(null);
      _ref.invalidate(lorebooksListProvider(book.characterId));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> deleteBook(String id, String? characterId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteLorebook(id);
      state = const AsyncValue.data(null);
      _ref.invalidate(lorebooksListProvider(characterId));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> saveEntry(LoreEntry entry) async {
    state = const AsyncValue.loading();
    try {
      await _repository.saveLoreEntry(entry);
      state = const AsyncValue.data(null);
      _ref.invalidate(loreEntriesListProvider(entry.bookId));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> deleteEntry(String id, String bookId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteLoreEntry(id);
      state = const AsyncValue.data(null);
      _ref.invalidate(loreEntriesListProvider(bookId));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

final lorebookOpsProvider = StateNotifierProvider<LorebookOpsNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(lorebookRepositoryProvider);
  return LorebookOpsNotifier(repository, ref);
});
