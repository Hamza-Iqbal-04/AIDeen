import 'dart:math' as math;
import '../models/prayer_times.dart';

class PrayerTimesCalculator {
  PrayerTimesCalculator._();

  static const List<CityCoordinates> popularCities = [
    CityCoordinates(name: 'Makkah', country: 'SA', latitude: 21.4225, longitude: 39.8262, timezoneOffset: 3.0),
    CityCoordinates(name: 'Madinah', country: 'SA', latitude: 24.4672, longitude: 39.6111, timezoneOffset: 3.0),
    CityCoordinates(name: 'London', country: 'UK', latitude: 51.5074, longitude: -0.1278, timezoneOffset: 0.0),
    CityCoordinates(name: 'New York', country: 'USA', latitude: 40.7128, longitude: -74.0060, timezoneOffset: -5.0),
    CityCoordinates(name: 'Istanbul', country: 'TR', latitude: 41.0082, longitude: 28.9784, timezoneOffset: 3.0),
    CityCoordinates(name: 'Cairo', country: 'EG', latitude: 30.0444, longitude: 31.2357, timezoneOffset: 2.0),
    CityCoordinates(name: 'Karachi', country: 'PK', latitude: 24.8607, longitude: 67.0011, timezoneOffset: 5.0),
    CityCoordinates(name: 'Dubai', country: 'UAE', latitude: 25.2048, longitude: 55.2708, timezoneOffset: 4.0),
    CityCoordinates(name: 'Jakarta', country: 'ID', latitude: -6.2088, longitude: 106.8456, timezoneOffset: 7.0),
    CityCoordinates(name: 'Kuala Lumpur', country: 'MY', latitude: 3.1390, longitude: 101.6869, timezoneOffset: 8.0),
    CityCoordinates(name: 'Paris', country: 'FR', latitude: 48.8566, longitude: 2.3522, timezoneOffset: 1.0),
    CityCoordinates(name: 'Toronto', country: 'CA', latitude: 43.6532, longitude: -79.3832, timezoneOffset: -5.0),
  ];

  static const double kaabaLat = 21.422487;
  static const double kaabaLng = 39.826206;

  /// Calculate forward azimuth in degrees from current position to Kaaba in Makkah
  static double calculateQiblaBearing(double lat, double lng) {
    final lat1 = _toRadians(lat);
    final lat2 = _toRadians(kaabaLat);
    final deltaLng = _toRadians(kaabaLng - lng);

    final y = math.sin(deltaLng);
    final x = math.cos(lat1) * math.tan(lat2) - math.sin(lat1) * math.cos(deltaLng);
    final qibla = math.atan2(y, x);
    final degrees = (_toDegrees(qibla) + 360.0) % 360.0;
    return degrees;
  }

  static String getCompassCardinal(double degrees) {
    const directions = ['N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE', 'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW'];
    final index = ((degrees + 11.25) % 360 / 22.5).floor();
    return directions[index % directions.length];
  }

  /// Calculate astronomical prayer times offline for a given city and date
  static DailyPrayerSchedule calculateDailySchedule({
    required CityCoordinates city,
    DateTime? date,
    bool isHanafiAsr = false,
  }) {
    final now = date ?? DateTime.now();
    final year = now.year;
    final month = now.month;
    final day = now.day;

    // Day of year
    final n = now.difference(DateTime(year, 1, 1)).inDays + 1;

    // Fractional year in radians
    final gamma = (2 * math.pi / 365) * (n - 1 + ((now.hour - 12) / 24));

    // Equation of Time in minutes
    final eqtime = 229.18 * (0.000075 + 0.001868 * math.cos(gamma) - 0.032077 * math.sin(gamma) - 0.014615 * math.cos(2 * gamma) - 0.040849 * math.sin(2 * gamma));

    // Solar declination in radians
    final decl = 0.006918 - 0.399912 * math.cos(gamma) + 0.070257 * math.sin(gamma) - 0.006758 * math.cos(2 * gamma) + 0.000907 * math.sin(2 * gamma) - 0.002697 * math.cos(3 * gamma) + 0.00148 * math.sin(3 * gamma);

    final latRad = _toRadians(city.latitude);

    // Solar Noon (Dhuhr) in fractional hours
    final timeOffset = eqtime + 4 * city.longitude - 60 * city.timezoneOffset;
    final solarNoon = (720 - timeOffset) / 60.0;

    // Helper to calculate hour angle in hours for given solar elevation angle (degrees)
    double? hourAngleForAngle(double angleDeg) {
      final angleRad = _toRadians(angleDeg);
      final cosHa = (math.sin(angleRad) - math.sin(latRad) * math.sin(decl)) / (math.cos(latRad) * math.cos(decl));
      if (cosHa < -1.0 || cosHa > 1.0) return null; // Extreme latitudes
      final haRad = math.acos(cosHa);
      return _toDegrees(haRad) / 15.0; // 15 degrees per hour
    }

    // Sunrise & Sunset: solar zenith 90.8333 degrees (elevation -0.8333)
    final sunriseHa = hourAngleForAngle(-0.8333) ?? 6.0;
    final sunriseHour = solarNoon - sunriseHa;
    final sunsetHour = solarNoon + sunriseHa;

    // Fajr angle: 18.5 degrees below horizon (elevation -18.5)
    final fajrHa = hourAngleForAngle(-18.5) ?? 7.0;
    final fajrHour = solarNoon - fajrHa;

    // Asr angle calculation:
    // arccot(t + tan|lat - decl|)
    final shadowFactor = isHanafiAsr ? 2.0 : 1.0;
    final diff = (latRad - decl).abs();
    final asrElevRad = math.atan(1.0 / (shadowFactor + math.tan(diff)));
    final asrElevDeg = _toDegrees(asrElevRad);
    final asrHa = hourAngleForAngle(asrElevDeg) ?? 3.5;
    final asrHour = solarNoon + asrHa;

    // Isha angle: 17.5 degrees below horizon (elevation -17.5)
    final ishaHa = hourAngleForAngle(-17.5) ?? 7.0;
    final ishaHour = solarNoon + ishaHa;

    DateTime hourToDateTime(double hourVal) {
      final h = hourVal.floor();
      final m = ((hourVal - h) * 60).round();
      return DateTime(year, month, day, h.clamp(0, 23), m.clamp(0, 59));
    }

    final fajrTime = hourToDateTime(fajrHour);
    final sunriseTime = hourToDateTime(sunriseHour);
    final dhuhrTime = hourToDateTime(solarNoon);
    final asrTime = hourToDateTime(asrHour);
    final maghribTime = hourToDateTime(sunsetHour);
    final ishaTime = hourToDateTime(ishaHour);

    final rawList = [
      PrayerTimeItem(name: 'Fajr', arabicName: 'الفجر', time: fajrTime, description: 'Dawn'),
      PrayerTimeItem(name: 'Sunrise', arabicName: 'الشروق', time: sunriseTime, description: 'Sunrise (Shuruq)'),
      PrayerTimeItem(name: 'Dhuhr', arabicName: 'الظهر', time: dhuhrTime, description: 'Midday'),
      PrayerTimeItem(name: 'Asr', arabicName: 'العصر', time: asrTime, description: 'Afternoon'),
      PrayerTimeItem(name: 'Maghrib', arabicName: 'المغرب', time: maghribTime, description: 'Sunset'),
      PrayerTimeItem(name: 'Isha', arabicName: 'العشاء', time: ishaTime, description: 'Night'),
    ];

    // Find next prayer relative to now
    PrayerTimeItem next = rawList.first;
    PrayerTimeItem previous = rawList.last;
    bool foundNext = false;

    for (int i = 0; i < rawList.length; i++) {
      if (rawList[i].time.isAfter(now)) {
        next = rawList[i];
        previous = i > 0 ? rawList[i - 1] : rawList.last;
        foundNext = true;
        break;
      }
    }

    if (!foundNext) {
      // After Isha: next is tomorrow's Fajr
      final tomorrowFajr = fajrTime.add(const Duration(days: 1));
      next = PrayerTimeItem(name: 'Fajr', arabicName: 'الفجر', time: tomorrowFajr, description: 'Dawn');
      previous = rawList.last;
    }

    final diffToNext = next.time.difference(now);
    final totalSpan = next.time.difference(previous.time);
    final elapsed = now.difference(previous.time);
    double progress = 0.5;
    if (totalSpan.inSeconds > 0) {
      progress = (elapsed.inSeconds / totalSpan.inSeconds).clamp(0.0, 1.0);
    }

    // Mark isNext on the matching prayer
    final mappedList = rawList.map((item) {
      final isNextMatch = item.name == next.name;
      return PrayerTimeItem(
        name: item.name,
        arabicName: item.arabicName,
        time: item.time,
        description: item.description,
        isNext: isNextMatch,
      );
    }).toList();

    return DailyPrayerSchedule(
      date: now,
      cityName: city.displayName,
      fajr: mappedList[0],
      sunrise: mappedList[1],
      dhuhr: mappedList[2],
      asr: mappedList[3],
      maghrib: mappedList[4],
      isha: mappedList[5],
      nextPrayer: next,
      timeUntilNext: diffToNext,
      progressToNext: progress,
    );
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
  static double _toDegrees(double radians) => radians * 180.0 / math.pi;
}
