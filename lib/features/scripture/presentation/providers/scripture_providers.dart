import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../database/app_database.dart';
import '../../../assistant/data/repositories/assistant_profile_repository.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../data/repositories/scripture_persistence_repository.dart';

final scriptureRepositoryProvider = Provider<ScripturePersistenceRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ScripturePersistenceRepository(db);
});

class LastReadNotifier extends StateNotifier<ScriptureReadingPosition?> {
  final ScripturePersistenceRepository _repo;

  LastReadNotifier(this._repo) : super(null) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final pos = await _repo.loadLastRead();
    if (!mounted) return;
    state = pos;
  }

  Future<void> updatePosition({
    required int surahId,
    required String surahName,
    required int ayahNumber,
  }) async {
    final pos = ScriptureReadingPosition(
      surahId: surahId,
      surahName: surahName,
      ayahNumber: ayahNumber,
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    state = pos;
    await _repo.saveLastRead(pos);
  }
}

final lastReadPositionProvider =
    StateNotifierProvider<LastReadNotifier, ScriptureReadingPosition?>((ref) {
  final repo = ref.watch(scriptureRepositoryProvider);
  return LastReadNotifier(repo);
});

class ScriptureBookmarksNotifier extends StateNotifier<List<ScriptureBookmark>> {
  final ScripturePersistenceRepository _repo;

  ScriptureBookmarksNotifier(this._repo) : super(const []) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final list = await _repo.loadBookmarks();
    if (!mounted) return;
    state = list;
  }

  bool isBookmarked(int surahId, int ayahNumber) {
    final key = '$surahId:$ayahNumber';
    return state.any((b) => b.referenceKey == key);
  }

  Future<void> toggleBookmark({
    required int surahId,
    required String surahName,
    required int ayahNumber,
    required String arabicText,
    required String englishText,
  }) async {
    final key = '$surahId:$ayahNumber';
    final exists = state.any((b) => b.referenceKey == key);
    if (exists) {
      state = state.where((b) => b.referenceKey != key).toList();
    } else {
      final created = ScriptureBookmark(
        surahId: surahId,
        surahName: surahName,
        ayahNumber: ayahNumber,
        arabicText: arabicText,
        englishText: englishText,
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      state = [created, ...state];
    }
    await _repo.saveBookmarks(state);
  }
}

final scriptureBookmarksProvider =
    StateNotifierProvider<ScriptureBookmarksNotifier, List<ScriptureBookmark>>(
        (ref) {
  final repo = ref.watch(scriptureRepositoryProvider);
  return ScriptureBookmarksNotifier(repo);
});

Future<void> launchScriptureConsultation(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String initialPrompt,
}) async {
  final profile = await ref.read(assistantProfileRepositoryProvider).getProfile();
  final chatRepo = ref.read(chatRepositoryProvider);
  final session = await chatRepo.createChat(
    profile.id,
    title,
    userName: 'User',
  );
  ref.invalidate(chatListProvider);

  if (context.mounted) {
    context.push(
      '/chats/${session.id}?prompt=${Uri.encodeComponent(initialPrompt)}',
    );
  }
}
