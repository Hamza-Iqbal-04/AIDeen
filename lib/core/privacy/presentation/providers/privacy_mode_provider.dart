import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';
import '../../domain/entities/privacy_settings.dart';

final privacySettingsProvider = StateNotifierProvider<PrivacySettingsNotifier, AsyncValue<PrivacySettings>>((ref) {
  final db = ref.watch(databaseProvider);
  return PrivacySettingsNotifier(db);
});

class PrivacySettingsNotifier extends StateNotifier<AsyncValue<PrivacySettings>> {
  final AppDatabase _db;
  static const _settingsId = 'default_privacy';

  PrivacySettingsNotifier(this._db) : super(const AsyncValue.loading()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final query = _db.select(_db.privacySettingsTable)..where((t) => t.id.equals(_settingsId));
      final result = await query.getSingleOrNull();

      if (result != null) {
        final mode = PrivacyMode.values[result.modeIndex];
        state = AsyncValue.data(PrivacySettings(
          id: result.id,
          mode: mode,
          userAcknowledgedWebDisclosure: result.userAcknowledgedWebDisclosure,
          lastModeChangeAt: result.lastModeChangeAt,
          configuredSearchProvider: result.configuredSearchProvider,
          updatedAt: result.updatedAt,
        ));
      } else {
        // Default settings
        final defaultSettings = PrivacySettings(
          id: _settingsId,
          updatedAt: DateTime.now(),
        );
        
        await _db.into(_db.privacySettingsTable).insert(
          PrivacySettingsTableCompanion.insert(
            id: defaultSettings.id,
            modeIndex: Value(defaultSettings.mode.index),
            updatedAt: defaultSettings.updatedAt,
          )
        );
        state = AsyncValue.data(defaultSettings);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateMode(PrivacyMode newMode) async {
    final current = state.value;
    if (current == null) return;
    if (current.mode == newMode) return;

    final updated = current.copyWith(
      mode: newMode,
      lastModeChangeAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _save(updated);
  }

  Future<void> acknowledgeDisclosure() async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(
      userAcknowledgedWebDisclosure: true,
      updatedAt: DateTime.now(),
    );

    await _save(updated);
  }

  Future<void> _save(PrivacySettings settings) async {
    state = AsyncValue.data(settings);
    await _db.into(_db.privacySettingsTable).insertOnConflictUpdate(
      PrivacySettingsTableCompanion.insert(
        id: settings.id,
        modeIndex: Value(settings.mode.index),
        userAcknowledgedWebDisclosure: Value(settings.userAcknowledgedWebDisclosure),
        lastModeChangeAt: Value(settings.lastModeChangeAt),
        configuredSearchProvider: Value(settings.configuredSearchProvider),
        updatedAt: settings.updatedAt,
      )
    );
  }

  bool get isNetworkAllowed => state.value?.mode != PrivacyMode.privateOnly;
}
