import 'package:flutter/foundation.dart';

enum PrayerCalculationMethod {
  ummAlQura(
    id: 'umm_al_qura',
    label: 'Umm al-Qura',
    region: 'Makkah / Saudi Arabia',
    fajrAngle: 18.5,
    ishaAngle: null,
    ishaMinutesAfterMaghrib: 90,
  ),
  gulfQatar(
    id: 'gulf_qatar',
    label: 'Qatar / Gulf',
    region: 'Doha & Arabian Gulf',
    fajrAngle: 18.0,
    ishaAngle: null,
    ishaMinutesAfterMaghrib: 90,
  ),
  mwl(
    id: 'mwl',
    label: 'Muslim World League',
    region: 'Europe & Global Standard',
    fajrAngle: 18.0,
    ishaAngle: 17.0,
    ishaMinutesAfterMaghrib: null,
  ),
  isna(
    id: 'isna',
    label: 'ISNA',
    region: 'North America',
    fajrAngle: 15.0,
    ishaAngle: 15.0,
    ishaMinutesAfterMaghrib: null,
  ),
  egyptian(
    id: 'egyptian',
    label: 'Egyptian Authority',
    region: 'Egypt, Africa & Syria',
    fajrAngle: 19.5,
    ishaAngle: 17.5,
    ishaMinutesAfterMaghrib: null,
  ),
  karachi(
    id: 'karachi',
    label: 'Karachi',
    region: 'Pakistan & South Asia',
    fajrAngle: 18.0,
    ishaAngle: 18.0,
    ishaMinutesAfterMaghrib: null,
  );

  final String id;
  final String label;
  final String region;
  final double fajrAngle;
  final double? ishaAngle;
  final int? ishaMinutesAfterMaghrib;

  const PrayerCalculationMethod({
    required this.id,
    required this.label,
    required this.region,
    required this.fajrAngle,
    required this.ishaAngle,
    required this.ishaMinutesAfterMaghrib,
  });

  static PrayerCalculationMethod fromId(String? id) {
    return PrayerCalculationMethod.values.firstWhere(
      (m) => m.id == id,
      orElse: () => PrayerCalculationMethod.ummAlQura,
    );
  }
}

enum DeenAlertMode {
  off(id: 'off', label: 'Off'),
  silent(id: 'silent', label: 'Silent Banner'),
  vibrate(id: 'vibrate', label: 'Vibration'),
  chime(id: 'chime', label: 'Chime');

  final String id;
  final String label;

  const DeenAlertMode({required this.id, required this.label});

  static DeenAlertMode fromId(String? id) {
    return DeenAlertMode.values.firstWhere(
      (m) => m.id == id,
      orElse: () => DeenAlertMode.off,
    );
  }
}

@immutable
class HijriDate {
  final int year;
  final int month;
  final int day;
  final String monthName;

  const HijriDate({
    required this.year,
    required this.month,
    required this.day,
    required this.monthName,
  });

  String get formattedUpper => '$day ${monthName.toUpperCase()} $year AH';
  String get formattedTitle => '$day $monthName $year AH';
}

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
  final PrayerTimeItem previousPrayer;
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
    required this.previousPrayer,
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
  final bool isGps;

  const CityCoordinates({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.timezoneOffset,
    this.isGps = false,
  });

  String get displayName => country.isEmpty ? name : '$name, $country';

  Map<String, dynamic> toJson() => {
        'name': name,
        'country': country,
        'latitude': latitude,
        'longitude': longitude,
        'timezoneOffset': timezoneOffset,
        'isGps': isGps,
      };

  factory CityCoordinates.fromJson(Map<String, dynamic> json) => CityCoordinates(
        name: json['name'] as String? ?? 'Makkah',
        country: json['country'] as String? ?? 'SA',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 21.4225,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 39.8262,
        timezoneOffset: (json['timezoneOffset'] as num?)?.toDouble() ?? 3.0,
        isGps: json['isGps'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CityCoordinates &&
        other.name == name &&
        other.country == country &&
        (other.latitude - latitude).abs() < 0.001 &&
        (other.longitude - longitude).abs() < 0.001 &&
        other.isGps == isGps;
  }

  @override
  int get hashCode => Object.hash(name, country, latitude.toStringAsFixed(3), longitude.toStringAsFixed(3), isGps);
}

@immutable
class AdhkarPhrase {
  final String id;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final String reference;
  final int targetCount;

  const AdhkarPhrase({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.reference,
    this.targetCount = 1,
  });
}
