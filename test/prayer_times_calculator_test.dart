import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aideen/database/app_database.dart';
import 'package:aideen/features/deen/data/repositories/deen_persistence_repository.dart';
import 'package:aideen/features/deen/domain/models/prayer_times.dart';
import 'package:aideen/features/deen/domain/services/adhkar_catalog.dart';
import 'package:aideen/features/deen/domain/services/hijri_date_calculator.dart';
import 'package:aideen/features/deen/domain/services/prayer_times_calculator.dart';
import 'package:aideen/features/deen/presentation/providers/deen_providers.dart';

void main() {
  group('PrayerTimesCalculator Tests', () {
    test('calculates Qibla forward azimuth to Makkah accurately', () {
      // From London (~51.5° N, ~0.12° W), Qibla bearing is approximately 119° ESE
      final londonQibla = PrayerTimesCalculator.calculateQiblaBearing(51.5074, -0.1278);
      expect(londonQibla, greaterThan(115.0));
      expect(londonQibla, lessThan(125.0));

      // From New York (~40.7° N, ~74.0° W), Qibla bearing is approximately 58° ENE
      final nyQibla = PrayerTimesCalculator.calculateQiblaBearing(40.7128, -74.0060);
      expect(nyQibla, greaterThan(54.0));
      expect(nyQibla, lessThan(62.0));
    });

    test('calculates daily prayer schedule for Makkah with valid sequential chronological times', () {
      final makkahCity = PrayerTimesCalculator.popularCities.first;
      final schedule = PrayerTimesCalculator.calculateDailySchedule(city: makkahCity);

      expect(schedule.cityName, contains('Makkah'));
      expect(schedule.fajr.time.isBefore(schedule.sunrise.time), isTrue);
      expect(schedule.sunrise.time.isBefore(schedule.dhuhr.time), isTrue);
      expect(schedule.dhuhr.time.isBefore(schedule.asr.time), isTrue);
      expect(schedule.asr.time.isBefore(schedule.maghrib.time), isTrue);
      expect(schedule.maghrib.time.isBefore(schedule.isha.time), isTrue);
    });

    test('calculates Hanafi Asr time as later than standard Shafi\'i Asr time', () {
      final londonCity = PrayerTimesCalculator.popularCities.firstWhere((c) => c.name == 'London');
      final date = DateTime(2026, 6, 15, 12, 0);

      final shafiiSchedule = PrayerTimesCalculator.calculateDailySchedule(city: londonCity, date: date, isHanafiAsr: false);
      final hanafiSchedule = PrayerTimesCalculator.calculateDailySchedule(city: londonCity, date: date, isHanafiAsr: true);

      expect(hanafiSchedule.asr.time.isAfter(shafiiSchedule.asr.time), isTrue);
    });

    test('applies calculation method differences accurately', () {
      final doha = PrayerTimesCalculator.popularCities.firstWhere((c) => c.name == 'Doha');
      final date = DateTime(2026, 5, 10, 12, 0);

      final ummAlQura = PrayerTimesCalculator.calculateDailySchedule(
        city: doha,
        date: date,
        method: PrayerCalculationMethod.ummAlQura,
      );
      final isna = PrayerTimesCalculator.calculateDailySchedule(
        city: doha,
        date: date,
        method: PrayerCalculationMethod.isna,
      );

      // Umm al-Qura sets Isha 90 minutes after Maghrib
      expect(
        ummAlQura.isha.time.difference(ummAlQura.maghrib.time).inMinutes,
        equals(90),
      );
      // 18.5° Fajr angle (Umm al-Qura) is earlier than 15° Fajr angle (ISNA)
      expect(ummAlQura.fajr.time.isBefore(isna.fajr.time), isTrue);
    });

    test('resolves GPS coordinates to nearest city or fallback coordinate label', () {
      final nearDoha = PrayerTimesCalculator.resolveNearestCityForGps(
        25.29,
        51.53,
        timezoneOffsetHours: 3.0,
      );
      expect(nearDoha.name, equals('Doha'));
      expect(nearDoha.isGps, isTrue);

      final ocean = PrayerTimesCalculator.resolveNearestCityForGps(
        0.0,
        -150.0,
        timezoneOffsetHours: -10.0,
      );
      expect(ocean.country, equals('GPS'));
      expect(ocean.isGps, isTrue);
    });
  });

  group('HijriDateCalculator Tests', () {
    test('converts Gregorian dates to valid civil Hijri dates', () {
      final date = HijriDateCalculator.fromGregorian(DateTime(2024, 3, 11));
      expect(date.year, equals(1445));
      expect(date.month, equals(9)); // Ramadan 1445
      expect(date.monthName, equals('Ramadan'));
      expect(date.day, inInclusiveRange(1, 2));
      expect(date.formattedUpper, contains('1445 AH'));
    });
  });

  group('AdhkarCatalog Tests', () {
    test('provides Morning, Evening, and Post-Salah collections with references', () {
      expect(AdhkarCatalog.morningAdhkar, isNotEmpty);
      expect(AdhkarCatalog.eveningAdhkar, isNotEmpty);
      expect(AdhkarCatalog.postPrayerTasbih.length, equals(3));
      for (final p in AdhkarCatalog.morningAdhkar) {
        expect(p.arabic, isNotEmpty);
        expect(p.reference, isNotEmpty);
        expect(p.targetCount, greaterThanOrEqualTo(1));
      }
    });

    test('rotates daily Sunnahs by weekday and rotates Adhkar phrases across dates', () {
      final monday = DateTime(2026, 11, 30); // Monday
      final tuesday = DateTime(2026, 12, 1); // Tuesday
      final friday = DateTime(2026, 12, 4); // Friday

      final monSunnahs = AdhkarCatalog.dailySunnahTemplatesForDate(monday);
      final tueSunnahs = AdhkarCatalog.dailySunnahTemplatesForDate(tuesday);
      final friSunnahs = AdhkarCatalog.dailySunnahTemplatesForDate(friday);

      expect(monSunnahs.any((s) => s.id == 'mon_thu_fast_dua'), isTrue);
      expect(friSunnahs.any((s) => s.id == 'friday_kahf'), isTrue);
      expect(friSunnahs.any((s) => s.id == 'friday_salawat'), isTrue);
      expect(tueSunnahs.any((s) => s.id == 'friday_kahf'), isFalse);

      final monMorning = AdhkarCatalog.phrasesForSunnah('adhkar_morning', date: monday)
          .map((p) => p.id)
          .toList();
      final tueMorning = AdhkarCatalog.phrasesForSunnah('adhkar_morning', date: tuesday)
          .map((p) => p.id)
          .toList();
      expect(monMorning, isNot(equals(tueMorning)));
    });
  });

  group('Deen Daily Prayer Progress Tests', () {
    test('persists today completed prayers and excludes Sunrise from count of 5', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DeenPersistenceRepository(db);

      final today = DeenPersistenceRepository.todayDateKey();
      await repo.saveSunnahProgress(
        StoredSunnahProgress(
          dateKey: today,
          completedIds: const {'adhkar_morning'},
          phraseCounts: const {'morning_tasbih': 14},
          completedPrayers: const {'Fajr', 'Dhuhr'},
        ),
      );

      final loaded = await repo.loadTodaySunnahProgress();
      expect(loaded.completedPrayers, containsAll(['Fajr', 'Dhuhr']));

      const stateWithSunrise = DailySunnahsState(
        dateKey: '2026-11-30',
        items: [],
        phraseCounts: {},
        completedPrayers: {'Fajr', 'Sunrise', 'Asr'},
      );
      expect(stateWithSunrise.prayedCount, equals(2));
    });
  });
}
