import 'dart:convert';
import '../../../../database/app_database.dart';
import '../../domain/models/prayer_times.dart';
import '../../domain/services/prayer_times_calculator.dart';

class StoredDeenSettings {
  final CityCoordinates city;
  final PrayerCalculationMethod method;
  final bool isHanafiAsr;
  final DeenAlertMode alertMode;
  final Set<String> enabledPrayerAlerts;

  const StoredDeenSettings({
    required this.city,
    required this.method,
    required this.isHanafiAsr,
    required this.alertMode,
    required this.enabledPrayerAlerts,
  });

  factory StoredDeenSettings.defaults() => StoredDeenSettings(
        city: PrayerTimesCalculator.popularCities.first,
        method: PrayerCalculationMethod.ummAlQura,
        isHanafiAsr: false,
        alertMode: DeenAlertMode.off,
        enabledPrayerAlerts: const {'Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'},
      );
}

class StoredSunnahProgress {
  final String dateKey;
  final Set<String> completedIds;
  final Map<String, int> phraseCounts;
  final Set<String> completedPrayers;

  const StoredSunnahProgress({
    required this.dateKey,
    required this.completedIds,
    required this.phraseCounts,
    this.completedPrayers = const {},
  });
}

class DeenPersistenceRepository {
  static const String _settingsKey = 'deen_preferences_v1';
  static const String _sunnahProgressKey = 'deen_sunnah_progress_v1';

  final AppDatabase _db;

  DeenPersistenceRepository(this._db);

  static String todayDateKey([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  Future<StoredDeenSettings> loadSettings() async {
    try {
      final row = await (_db.select(_db.appSettingsTable)
            ..where((t) => t.key.equals(_settingsKey)))
          .getSingleOrNull();
      if (row == null) return StoredDeenSettings.defaults();

      final json = jsonDecode(row.value) as Map<String, dynamic>;
      final cityJson = json['city'] as Map<String, dynamic>?;
      final alertsRaw = json['enabledPrayerAlerts'] as List<dynamic>?;

      return StoredDeenSettings(
        city: cityJson != null
            ? CityCoordinates.fromJson(cityJson)
            : PrayerTimesCalculator.popularCities.first,
        method: PrayerCalculationMethod.fromId(json['method'] as String?),
        isHanafiAsr: json['isHanafiAsr'] as bool? ?? false,
        alertMode: DeenAlertMode.fromId(json['alertMode'] as String?),
        enabledPrayerAlerts: alertsRaw != null
            ? alertsRaw.map((e) => e.toString()).toSet()
            : const {'Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'},
      );
    } catch (_) {
      return StoredDeenSettings.defaults();
    }
  }

  Future<void> saveSettings(StoredDeenSettings settings) async {
    try {
      final payload = jsonEncode({
        'city': settings.city.toJson(),
        'method': settings.method.id,
        'isHanafiAsr': settings.isHanafiAsr,
        'alertMode': settings.alertMode.id,
        'enabledPrayerAlerts': settings.enabledPrayerAlerts.toList(),
      });

      await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
            AppSettingsTableCompanion.insert(
              key: _settingsKey,
              value: payload,
            ),
          );
    } catch (_) {}
  }

  Future<StoredSunnahProgress> loadTodaySunnahProgress() async {
    final today = todayDateKey();
    try {
      final row = await (_db.select(_db.appSettingsTable)
            ..where((t) => t.key.equals(_sunnahProgressKey)))
          .getSingleOrNull();
      if (row == null) {
        return StoredSunnahProgress(
          dateKey: today,
          completedIds: const {},
          phraseCounts: const {},
        );
      }

      final json = jsonDecode(row.value) as Map<String, dynamic>;
      if (json['dateKey'] != today) {
        return StoredSunnahProgress(
          dateKey: today,
          completedIds: const {},
          phraseCounts: const {},
        );
      }

      final completedRaw = json['completedIds'] as List<dynamic>? ?? const [];
      final countsRaw = json['phraseCounts'] as Map<String, dynamic>? ?? const {};
      final prayersRaw = json['completedPrayers'] as List<dynamic>? ?? const [];

      return StoredSunnahProgress(
        dateKey: today,
        completedIds: completedRaw.map((e) => e.toString()).toSet(),
        phraseCounts: countsRaw.map(
          (k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0),
        ),
        completedPrayers: prayersRaw.map((e) => e.toString()).toSet(),
      );
    } catch (_) {
      return StoredSunnahProgress(
        dateKey: today,
        completedIds: const {},
        phraseCounts: const {},
      );
    }
  }

  Future<void> saveSunnahProgress(StoredSunnahProgress progress) async {
    try {
      final payload = jsonEncode({
        'dateKey': progress.dateKey,
        'completedIds': progress.completedIds.toList(),
        'phraseCounts': progress.phraseCounts,
        'completedPrayers': progress.completedPrayers.toList(),
      });
      await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
            AppSettingsTableCompanion.insert(
              key: _sunnahProgressKey,
              value: payload,
            ),
          );
    } catch (_) {}
  }
}
