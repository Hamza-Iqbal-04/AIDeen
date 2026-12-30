import 'dart:math' as math;
import '../models/prayer_times.dart';

class PrayerTimesCalculator {
  PrayerTimesCalculator._();

  static const List<CityCoordinates> popularCities = [
    CityCoordinates(name: 'Makkah', country: 'SA', latitude: 21.4225, longitude: 39.8262, timezoneOffset: 3.0),
    CityCoordinates(name: 'Madinah', country: 'SA', latitude: 24.4672, longitude: 39.6111, timezoneOffset: 3.0),
    CityCoordinates(name: 'Doha', country: 'QA', latitude: 25.2854, longitude: 51.5310, timezoneOffset: 3.0),
    CityCoordinates(name: 'Riyadh', country: 'SA', latitude: 24.7136, longitude: 46.6753, timezoneOffset: 3.0),
    CityCoordinates(name: 'Jeddah', country: 'SA', latitude: 21.4858, longitude: 39.1925, timezoneOffset: 3.0),
    CityCoordinates(name: 'Dubai', country: 'UAE', latitude: 25.2048, longitude: 55.2708, timezoneOffset: 4.0),
    CityCoordinates(name: 'Abu Dhabi', country: 'UAE', latitude: 24.4539, longitude: 54.3773, timezoneOffset: 4.0),
    CityCoordinates(name: 'Kuwait City', country: 'KW', latitude: 29.3759, longitude: 47.9774, timezoneOffset: 3.0),
    CityCoordinates(name: 'Manama', country: 'BH', latitude: 26.2285, longitude: 50.5860, timezoneOffset: 3.0),
    CityCoordinates(name: 'Muscat', country: 'OM', latitude: 23.5880, longitude: 58.3829, timezoneOffset: 4.0),
    CityCoordinates(name: 'Amman', country: 'JO', latitude: 31.9454, longitude: 35.9284, timezoneOffset: 3.0),
    CityCoordinates(name: 'Jerusalem', country: 'PS', latitude: 31.7683, longitude: 35.2137, timezoneOffset: 2.0),
    CityCoordinates(name: 'Istanbul', country: 'TR', latitude: 41.0082, longitude: 28.9784, timezoneOffset: 3.0),
    CityCoordinates(name: 'Cairo', country: 'EG', latitude: 30.0444, longitude: 31.2357, timezoneOffset: 2.0),
    CityCoordinates(name: 'Karachi', country: 'PK', latitude: 24.8607, longitude: 67.0011, timezoneOffset: 5.0),
    CityCoordinates(name: 'Lahore', country: 'PK', latitude: 31.5204, longitude: 74.3587, timezoneOffset: 5.0),
    CityCoordinates(name: 'Islamabad', country: 'PK', latitude: 33.6844, longitude: 73.0479, timezoneOffset: 5.0),
    CityCoordinates(name: 'Delhi', country: 'IN', latitude: 28.6139, longitude: 77.2090, timezoneOffset: 5.5),
    CityCoordinates(name: 'Mumbai', country: 'IN', latitude: 19.0760, longitude: 72.8777, timezoneOffset: 5.5),
    CityCoordinates(name: 'Hyderabad', country: 'IN', latitude: 17.3850, longitude: 78.4867, timezoneOffset: 5.5),
    CityCoordinates(name: 'Dhaka', country: 'BD', latitude: 23.8103, longitude: 90.4125, timezoneOffset: 6.0),
    CityCoordinates(name: 'Jakarta', country: 'ID', latitude: -6.2088, longitude: 106.8456, timezoneOffset: 7.0),
    CityCoordinates(name: 'Kuala Lumpur', country: 'MY', latitude: 3.1390, longitude: 101.6869, timezoneOffset: 8.0),
    CityCoordinates(name: 'Singapore', country: 'SG', latitude: 1.3521, longitude: 103.8198, timezoneOffset: 8.0),
    CityCoordinates(name: 'London', country: 'UK', latitude: 51.5074, longitude: -0.1278, timezoneOffset: 0.0),
    CityCoordinates(name: 'Paris', country: 'FR', latitude: 48.8566, longitude: 2.3522, timezoneOffset: 1.0),
    CityCoordinates(name: 'Berlin', country: 'DE', latitude: 52.5200, longitude: 13.4050, timezoneOffset: 1.0),
    CityCoordinates(name: 'Toronto', country: 'CA', latitude: 43.6532, longitude: -79.3832, timezoneOffset: -5.0),
    CityCoordinates(name: 'New York', country: 'USA', latitude: 40.7128, longitude: -74.0060, timezoneOffset: -5.0),
    CityCoordinates(name: 'Chicago', country: 'USA', latitude: 41.8781, longitude: -87.6298, timezoneOffset: -6.0),
    CityCoordinates(name: 'Los Angeles', country: 'USA', latitude: 34.0522, longitude: -118.2437, timezoneOffset: -8.0),
    CityCoordinates(name: 'Sydney', country: 'AU', latitude: -33.8688, longitude: 151.2093, timezoneOffset: 10.0),
  ];

  static const double kaabaLat = 21.422487;
  static const double kaabaLng = 39.826206;

  /// Finds the nearest catalog city name when resolving raw GPS coordinates offline.
  static CityCoordinates resolveNearestCityForGps(
    double latitude,
    double longitude, {
    double? timezoneOffsetHours,
  }) {
    CityCoordinates nearest = popularCities.first;
    var bestDistance = double.infinity;

    for (final city in popularCities) {
      final dLat = _toRadians(city.latitude - latitude);
      final dLng = _toRadians(city.longitude - longitude);
      final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
          math.cos(_toRadians(latitude)) *
              math.cos(_toRadians(city.latitude)) *
              math.sin(dLng / 2) *
              math.sin(dLng / 2);
      final distKm = 6371.0 * 2.0 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
      if (distKm < bestDistance) {
        bestDistance = distKm;
        nearest = city;
      }
    }

    final tzOffset =
        timezoneOffsetHours ?? (DateTime.now().timeZoneOffset.inMinutes / 60.0);

    if (bestDistance <= 80.0) {
      return CityCoordinates(
        name: nearest.name,
        country: nearest.country,
        latitude: latitude,
        longitude: longitude,
        timezoneOffset: tzOffset,
        isGps: true,
      );
    }

    return CityCoordinates(
      name: '${latitude.toStringAsFixed(2)}°, ${longitude.toStringAsFixed(2)}°',
      country: 'GPS',
      latitude: latitude,
      longitude: longitude,
      timezoneOffset: tzOffset,
      isGps: true,
    );
  }

  /// Calculates forward azimuth in degrees from current position to Kaaba in Makkah.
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
    const directions = [
      'N',
      'NNE',
      'NE',
      'ENE',
      'E',
      'ESE',
      'SE',
      'SSE',
      'S',
      'SSW',
      'SW',
      'WSW',
      'W',
      'WNW',
      'NW',
      'NNW',
    ];
    final index = ((degrees + 11.25) % 360 / 22.5).floor();
    return directions[index % directions.length];
  }

  /// Calculates astronomical prayer times offline for a given city, date, and method.
  static DailyPrayerSchedule calculateDailySchedule({
    required CityCoordinates city,
    DateTime? date,
    bool isHanafiAsr = false,
    PrayerCalculationMethod method = PrayerCalculationMethod.ummAlQura,
  }) {
    final now = date ?? DateTime.now();
    final year = now.year;
    final month = now.month;
    final day = now.day;

    final n = now.difference(DateTime(year, 1, 1)).inDays + 1;
    final gamma = (2 * math.pi / 365) * (n - 1 + ((now.hour - 12) / 24));

    final eqtime = 229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));

    final decl = 0.006918 -
        0.399912 * math.cos(gamma) +
        0.070257 * math.sin(gamma) -
        0.006758 * math.cos(2 * gamma) +
        0.000907 * math.sin(2 * gamma) -
        0.002697 * math.cos(3 * gamma) +
        0.00148 * math.sin(3 * gamma);

    final latRad = _toRadians(city.latitude);
    final timeOffset = eqtime + 4 * city.longitude - 60 * city.timezoneOffset;
    final solarNoon = (720 - timeOffset) / 60.0;

    double? hourAngleForAngle(double angleDeg) {
      final angleRad = _toRadians(angleDeg);
      final cosHa = (math.sin(angleRad) - math.sin(latRad) * math.sin(decl)) /
          (math.cos(latRad) * math.cos(decl));
      if (cosHa < -1.0 || cosHa > 1.0) return null;
      final haRad = math.acos(cosHa);
      return _toDegrees(haRad) / 15.0;
    }

    final sunriseHa = hourAngleForAngle(-0.8333) ?? 6.0;
    final sunriseHour = solarNoon - sunriseHa;
    final sunsetHour = solarNoon + sunriseHa;

    final fajrHa = hourAngleForAngle(-method.fajrAngle) ?? 7.0;
    final fajrHour = solarNoon - fajrHa;

    final shadowFactor = isHanafiAsr ? 2.0 : 1.0;
    final diff = (latRad - decl).abs();
    final asrElevRad = math.atan(1.0 / (shadowFactor + math.tan(diff)));
    final asrElevDeg = _toDegrees(asrElevRad);
    final asrHa = hourAngleForAngle(asrElevDeg) ?? 3.5;
    final asrHour = solarNoon + asrHa;

    final double ishaHour;
    if (method.ishaMinutesAfterMaghrib != null) {
      ishaHour = sunsetHour + (method.ishaMinutesAfterMaghrib! / 60.0);
    } else {
      final ishaHa = hourAngleForAngle(-(method.ishaAngle ?? 17.5)) ?? 7.0;
      ishaHour = solarNoon + ishaHa;
    }

    DateTime hourToDateTime(double hourVal) {
      final totalMinutes = (hourVal * 60).round();
      final baseMidnight = DateTime(year, month, day);
      return baseMidnight.add(Duration(minutes: totalMinutes));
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

    PrayerTimeItem next = rawList.first;
    PrayerTimeItem previous = rawList.last;
    bool foundNext = false;

    for (int i = 0; i < rawList.length; i++) {
      if (rawList[i].time.isAfter(now)) {
        next = rawList[i];
        previous = i > 0
            ? rawList[i - 1]
            : PrayerTimeItem(
                name: rawList.last.name,
                arabicName: rawList.last.arabicName,
                time: rawList.last.time.subtract(const Duration(days: 1)),
                description: rawList.last.description,
              );
        foundNext = true;
        break;
      }
    }

    if (!foundNext) {
      next = PrayerTimeItem(
        name: 'Fajr',
        arabicName: 'الفجر',
        time: fajrTime.add(const Duration(days: 1)),
        description: 'Dawn',
      );
      previous = rawList.last;
    }

    final diffToNext = next.time.difference(now);
    final totalSpan = next.time.difference(previous.time);
    final elapsed = now.difference(previous.time);
    double progress = 0.5;
    if (totalSpan.inSeconds > 0) {
      progress = (elapsed.inSeconds / totalSpan.inSeconds).clamp(0.0, 1.0);
    }

    final mappedList = rawList.map((item) {
      return PrayerTimeItem(
        name: item.name,
        arabicName: item.arabicName,
        time: item.time,
        description: item.description,
        isNext: item.name == next.name && foundNext,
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
      previousPrayer: previous,
      nextPrayer: next,
      timeUntilNext: diffToNext,
      progressToNext: progress,
    );
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
  static double _toDegrees(double radians) => radians * 180.0 / math.pi;
}
