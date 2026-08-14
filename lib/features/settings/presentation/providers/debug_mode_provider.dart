import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';

class DebugModeNotifier extends StateNotifier<bool> {
  final AppDatabase _db;

  DebugModeNotifier(this._db) : super(false) {
    _load();
  }

  Future<void> _load() async {
    try {
      final settings = await _db.select(_db.appSettingsTable).get();
      for (final row in settings) {
        if (row.key == 'debug_mode') {
          state = row.value == 'true';
          break;
        }
      }
    } catch (_) {}
  }

  Future<void> setDebugMode(bool enabled) async {
    state = enabled;
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
      AppSettingsTableData(key: 'debug_mode', value: enabled.toString()),
    );
  }
}

final debugModeProvider = StateNotifierProvider<DebugModeNotifier, bool>((ref) {
  final db = ref.watch(databaseProvider);
  return DebugModeNotifier(db);
});
