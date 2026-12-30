import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../database/app_database.dart';
import '../../data/repositories/deen_persistence_repository.dart';
import '../../data/services/prayer_notification_service.dart';
import '../../domain/models/prayer_times.dart';
import '../../domain/services/adhkar_catalog.dart';
import '../../domain/services/hijri_date_calculator.dart';
import '../../domain/services/prayer_times_calculator.dart';

final deenRepositoryProvider = Provider<DeenPersistenceRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DeenPersistenceRepository(db);
});

/// Emits the current DateTime periodically so prayer countdowns and Hijri date stay fresh.
final deenClockProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  await for (final _ in Stream<void>.periodic(const Duration(seconds: 30))) {
    yield DateTime.now();
  }
});

@immutable
class DeenSettingsState {
  final CityCoordinates city;
  final PrayerCalculationMethod method;
  final bool isHanafiAsr;
  final DeenAlertMode alertMode;
  final Set<String> enabledPrayerAlerts;
  final bool isLocatingGps;
  final String? locationError;
  final bool isLoaded;

  const DeenSettingsState({
    required this.city,
    required this.method,
    required this.isHanafiAsr,
    required this.alertMode,
    required this.enabledPrayerAlerts,
    this.isLocatingGps = false,
    this.locationError,
    this.isLoaded = false,
  });

  factory DeenSettingsState.initial() => DeenSettingsState(
        city: PrayerTimesCalculator.popularCities.first,
        method: PrayerCalculationMethod.ummAlQura,
        isHanafiAsr: false,
        alertMode: DeenAlertMode.off,
        enabledPrayerAlerts: const {'Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'},
      );

  DeenSettingsState copyWith({
    CityCoordinates? city,
    PrayerCalculationMethod? method,
    bool? isHanafiAsr,
    DeenAlertMode? alertMode,
    Set<String>? enabledPrayerAlerts,
    bool? isLocatingGps,
    String? locationError,
    bool clearLocationError = false,
    bool? isLoaded,
  }) {
    return DeenSettingsState(
      city: city ?? this.city,
      method: method ?? this.method,
      isHanafiAsr: isHanafiAsr ?? this.isHanafiAsr,
      alertMode: alertMode ?? this.alertMode,
      enabledPrayerAlerts: enabledPrayerAlerts ?? this.enabledPrayerAlerts,
      isLocatingGps: isLocatingGps ?? this.isLocatingGps,
      locationError: clearLocationError ? null : (locationError ?? this.locationError),
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

class DeenSettingsNotifier extends StateNotifier<DeenSettingsState> {
  final DeenPersistenceRepository _repo;

  DeenSettingsNotifier(this._repo) : super(DeenSettingsState.initial()) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final stored = await _repo.loadSettings();
    if (!mounted) return;
    state = state.copyWith(
      city: stored.city,
      method: stored.method,
      isHanafiAsr: stored.isHanafiAsr,
      alertMode: stored.alertMode,
      enabledPrayerAlerts: stored.enabledPrayerAlerts,
      isLoaded: true,
    );
    await _syncAlerts();
  }

  Future<void> _persistAndSync() async {
    await _repo.saveSettings(
      StoredDeenSettings(
        city: state.city,
        method: state.method,
        isHanafiAsr: state.isHanafiAsr,
        alertMode: state.alertMode,
        enabledPrayerAlerts: state.enabledPrayerAlerts,
      ),
    );
    await _syncAlerts();
  }

  Future<void> _syncAlerts() async {
    final schedule = PrayerTimesCalculator.calculateDailySchedule(
      city: state.city,
      isHanafiAsr: state.isHanafiAsr,
      method: state.method,
    );
    await PrayerNotificationService.instance.syncDailyScheduleAlerts(
      schedule: schedule,
      mode: state.alertMode,
      enabledPrayers: state.enabledPrayerAlerts,
    );
  }

  Future<void> selectCity(CityCoordinates city) async {
    state = state.copyWith(city: city, clearLocationError: true);
    await _persistAndSync();
  }

  Future<void> setCalculationMethod(PrayerCalculationMethod method) async {
    state = state.copyWith(method: method);
    await _persistAndSync();
  }

  Future<void> setHanafiAsr(bool isHanafi) async {
    state = state.copyWith(isHanafiAsr: isHanafi);
    await _persistAndSync();
  }

  Future<bool> setAlertMode(DeenAlertMode mode) async {
    if (mode != DeenAlertMode.off) {
      final granted = await PrayerNotificationService.instance.requestPermission();
      if (!granted) {
        return false;
      }
    }
    state = state.copyWith(alertMode: mode);
    await _persistAndSync();
    return true;
  }

  Future<void> togglePrayerAlert(String prayerName) async {
    final updated = Set<String>.from(state.enabledPrayerAlerts);
    if (updated.contains(prayerName)) {
      updated.remove(prayerName);
    } else {
      updated.add(prayerName);
    }
    state = state.copyWith(enabledPrayerAlerts: updated);
    await _persistAndSync();
  }

  Future<void> detectGpsLocation() async {
    state = state.copyWith(isLocatingGps: true, clearLocationError: true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(
          isLocatingGps: false,
          locationError: 'Location services are turned off on this device.',
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          isLocatingGps: false,
          locationError: permission == LocationPermission.deniedForever
              ? 'Location permission permanently denied. Enable in OS Settings or choose a city.'
              : 'Location permission denied. You can choose a city manually.',
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final resolvedCity = PrayerTimesCalculator.resolveNearestCityForGps(
        pos.latitude,
        pos.longitude,
      );
      state = state.copyWith(
        city: resolvedCity,
        isLocatingGps: false,
        clearLocationError: true,
      );
      await _persistAndSync();
    } catch (_) {
      state = state.copyWith(
        isLocatingGps: false,
        locationError: 'Could not get GPS fix right now. Select a city manually.',
      );
    }
  }
}

final deenSettingsProvider =
    StateNotifierProvider<DeenSettingsNotifier, DeenSettingsState>((ref) {
  final repo = ref.watch(deenRepositoryProvider);
  return DeenSettingsNotifier(repo);
});

final selectedCityProvider = Provider<CityCoordinates>((ref) {
  return ref.watch(deenSettingsProvider.select((s) => s.city));
});

final isHanafiAsrProvider = Provider<bool>((ref) {
  return ref.watch(deenSettingsProvider.select((s) => s.isHanafiAsr));
});

final hijriDateProvider = Provider<HijriDate>((ref) {
  final now = ref.watch(deenClockProvider).valueOrNull ?? DateTime.now();
  return HijriDateCalculator.fromGregorian(now);
});

final prayerScheduleProvider = Provider<DailyPrayerSchedule>((ref) {
  final settings = ref.watch(deenSettingsProvider);
  final now = ref.watch(deenClockProvider).valueOrNull ?? DateTime.now();
  return PrayerTimesCalculator.calculateDailySchedule(
    city: settings.city,
    date: now,
    isHanafiAsr: settings.isHanafiAsr,
    method: settings.method,
  );
});

final qiblaBearingProvider = Provider<double>((ref) {
  final city = ref.watch(selectedCityProvider);
  return PrayerTimesCalculator.calculateQiblaBearing(city.latitude, city.longitude);
});

final qiblaCardinalProvider = Provider<String>((ref) {
  final bearing = ref.watch(qiblaBearingProvider);
  return PrayerTimesCalculator.getCompassCardinal(bearing);
});

/// Emits live magnetic compass heading (degrees 0-360) when sensor is available, or null.
final deviceCompassHeadingProvider = StreamProvider<double?>((ref) {
  try {
    final events = FlutterCompass.events;
    if (events == null) {
      return Stream<double?>.value(null);
    }
    return events.map((event) => event.heading).handleError((_) => null);
  } catch (_) {
    return Stream<double?>.value(null);
  }
});

@immutable
class DailySunnahItem {
  final String id;
  final String title;
  final String subtitle;
  final bool hasAdhkarSheet;
  final bool isCompleted;

  const DailySunnahItem({
    required this.id,
    required this.title,
    required this.subtitle,
    this.hasAdhkarSheet = false,
    this.isCompleted = false,
  });

  DailySunnahItem copyWith({bool? isCompleted}) {
    return DailySunnahItem(
      id: id,
      title: title,
      subtitle: subtitle,
      hasAdhkarSheet: hasAdhkarSheet,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

@immutable
class DailySunnahsState {
  static const Set<String> obligatoryPrayers = {
    'Fajr',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
  };

  final String dateKey;
  final List<DailySunnahItem> items;
  final Map<String, int> phraseCounts;
  final Set<String> completedPrayers;

  const DailySunnahsState({
    required this.dateKey,
    required this.items,
    required this.phraseCounts,
    this.completedPrayers = const {},
  });

  int get completedCount => items.where((i) => i.isCompleted).length;
  int get prayedCount =>
      completedPrayers.where(obligatoryPrayers.contains).length;
}

class DailySunnahsNotifier extends StateNotifier<DailySunnahsState> {
  final DeenPersistenceRepository _repo;

  static List<DailySunnahItem> _itemsForDate(
    DateTime date, [
    Set<String> completedIds = const {},
  ]) {
    return AdhkarCatalog.dailySunnahTemplatesForDate(date)
        .map(
          (tpl) => DailySunnahItem(
            id: tpl.id,
            title: tpl.title,
            subtitle: tpl.subtitle,
            hasAdhkarSheet: tpl.hasAdhkarSheet,
            isCompleted: completedIds.contains(tpl.id),
          ),
        )
        .toList();
  }

  DailySunnahsNotifier(this._repo)
      : super(
          DailySunnahsState(
            dateKey: DeenPersistenceRepository.todayDateKey(),
            items: _itemsForDate(DateTime.now()),
            phraseCounts: const {},
          ),
        ) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final progress = await _repo.loadTodaySunnahProgress();
    if (!mounted) return;
    state = DailySunnahsState(
      dateKey: progress.dateKey,
      items: _itemsForDate(DateTime.now(), progress.completedIds),
      phraseCounts: progress.phraseCounts,
      completedPrayers: progress.completedPrayers,
    );
  }

  Future<void> _persist() async {
    final today = DeenPersistenceRepository.todayDateKey();
    final completedIds = state.items.where((i) => i.isCompleted).map((i) => i.id).toSet();
    await _repo.saveSunnahProgress(
      StoredSunnahProgress(
        dateKey: today,
        completedIds: completedIds,
        phraseCounts: state.phraseCounts,
        completedPrayers: state.completedPrayers,
      ),
    );
  }

  Future<void> togglePrayer(String prayerName) async {
    if (!DailySunnahsState.obligatoryPrayers.contains(prayerName)) return;
    final now = DateTime.now();
    final today = DeenPersistenceRepository.todayDateKey(now);
    final baseItems =
        state.dateKey == today ? state.items : _itemsForDate(now);
    final baseCounts =
        state.dateKey == today ? state.phraseCounts : const <String, int>{};
    final updatedPrayers = Set<String>.from(
      state.dateKey == today ? state.completedPrayers : const <String>{},
    );
    if (updatedPrayers.contains(prayerName)) {
      updatedPrayers.remove(prayerName);
    } else {
      updatedPrayers.add(prayerName);
    }

    state = DailySunnahsState(
      dateKey: today,
      items: baseItems,
      phraseCounts: baseCounts,
      completedPrayers: updatedPrayers,
    );
    await _persist();
  }

  Future<void> toggle(String id) async {
    final now = DateTime.now();
    final today = DeenPersistenceRepository.todayDateKey(now);
    final baseItems =
        state.dateKey == today ? state.items : _itemsForDate(now);
    final baseCounts = state.dateKey == today ? state.phraseCounts : const <String, int>{};
    final basePrayers =
        state.dateKey == today ? state.completedPrayers : const <String>{};

    state = DailySunnahsState(
      dateKey: today,
      items: baseItems
          .map((item) => item.id == id ? item.copyWith(isCompleted: !item.isCompleted) : item)
          .toList(),
      phraseCounts: baseCounts,
      completedPrayers: basePrayers,
    );
    await _persist();
  }

  Future<void> setCompleted(String id, bool completed) async {
    final now = DateTime.now();
    final today = DeenPersistenceRepository.todayDateKey(now);
    final baseItems =
        state.dateKey == today ? state.items : _itemsForDate(now);
    state = DailySunnahsState(
      dateKey: today,
      items: baseItems
          .map((item) => item.id == id ? item.copyWith(isCompleted: completed) : item)
          .toList(),
      phraseCounts: state.dateKey == today ? state.phraseCounts : const {},
      completedPrayers: state.dateKey == today ? state.completedPrayers : const {},
    );
    await _persist();
  }

  Future<void> incrementPhrase(String phraseId, int targetCount) async {
    final now = DateTime.now();
    final today = DeenPersistenceRepository.todayDateKey(now);
    final baseCounts = Map<String, int>.from(
      state.dateKey == today ? state.phraseCounts : const <String, int>{},
    );
    final current = baseCounts[phraseId] ?? 0;
    baseCounts[phraseId] = current < targetCount ? current + 1 : 0;

    state = DailySunnahsState(
      dateKey: today,
      items: state.dateKey == today ? state.items : _itemsForDate(now),
      phraseCounts: baseCounts,
      completedPrayers: state.dateKey == today ? state.completedPrayers : const {},
    );
    await _persist();
  }

  Future<void> resetPhrase(String phraseId) async {
    final now = DateTime.now();
    final today = DeenPersistenceRepository.todayDateKey(now);
    final baseCounts = Map<String, int>.from(
      state.dateKey == today ? state.phraseCounts : const <String, int>{},
    );
    baseCounts[phraseId] = 0;
    state = DailySunnahsState(
      dateKey: today,
      items: state.dateKey == today ? state.items : _itemsForDate(now),
      phraseCounts: baseCounts,
      completedPrayers: state.dateKey == today ? state.completedPrayers : const {},
    );
    await _persist();
  }
}

final dailySunnahsProvider =
    StateNotifierProvider<DailySunnahsNotifier, DailySunnahsState>((ref) {
  final repo = ref.watch(deenRepositoryProvider);
  return DailySunnahsNotifier(repo);
});
