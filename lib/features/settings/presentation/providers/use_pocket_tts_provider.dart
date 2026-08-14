import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';

class UsePocketTtsNotifier extends StateNotifier<bool> {
  final AppDatabase _db;

  UsePocketTtsNotifier(this._db) : super(false) {
    _load();
  }

  Future<void> _load() async {
    try {
      final settings = await _db.select(_db.appSettingsTable).get();
      for (final row in settings) {
        if (row.key == 'use_pocket_tts') {
          state = row.value == 'true';
          break;
        }
      }
    } catch (_) {}
  }

  Future<void> setUsePocketTts(bool enabled) async {
    state = enabled;
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
      AppSettingsTableData(key: 'use_pocket_tts', value: enabled.toString()),
    );
  }
}

final usePocketTtsProvider = StateNotifierProvider<UsePocketTtsNotifier, bool>((ref) {
  final db = ref.watch(databaseProvider);
  return UsePocketTtsNotifier(db);
});
