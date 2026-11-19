import 'package:flutter/foundation.dart';

@immutable
class PrayerTimeItem {
  final String name;
  final String arabicName;
  final DateTime time;
  final String description;
  final bool isNext;

  const PrayerTimeItem({
    required this.name,
    required this.arabicName,
    required this.time,
    required this.description,
    this.isNext = false,
  });

  String get formattedTime {
    final hour = time.hour == 0 ? 12 : (time.hour > 12 ? time.hour - 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

@immutable
class DailyPrayerSchedule {
  final DateTime date;
  final String cityName;
  final PrayerTimeItem fajr;
  final PrayerTimeItem sunrise;
  final PrayerTimeItem dhuhr;
  final PrayerTimeItem asr;
  final PrayerTimeItem maghrib;
  final PrayerTimeItem isha;
  final PrayerTimeItem nextPrayer;
  final Duration timeUntilNext;
  final double progressToNext; // 0.0 to 1.0

  const DailyPrayerSchedule({
    required this.date,
    required this.cityName,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.nextPrayer,
    required this.timeUntilNext,
    required this.progressToNext,
  });

  List<PrayerTimeItem> get allPrayers => [fajr, sunrise, dhuhr, asr, maghrib, isha];
}

@immutable
class CityCoordinates {
  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final double timezoneOffset;

  const CityCoordinates({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.timezoneOffset,
  });

  String get displayName => '$name, $country';
}
