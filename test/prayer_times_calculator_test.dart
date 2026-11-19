import 'package:flutter_test/flutter_test.dart';
import 'package:aideen/features/deen/domain/services/prayer_times_calculator.dart';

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
  });
}
