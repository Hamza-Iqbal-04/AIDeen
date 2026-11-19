import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/prayer_times.dart';
import '../../domain/services/prayer_times_calculator.dart';

final selectedCityProvider = StateProvider<CityCoordinates>((ref) {
  return PrayerTimesCalculator.popularCities.first; // Makkah, SA
});

final isHanafiAsrProvider = StateProvider<bool>((ref) => false);

final prayerScheduleProvider = Provider<DailyPrayerSchedule>((ref) {
  final city = ref.watch(selectedCityProvider);
  final isHanafi = ref.watch(isHanafiAsrProvider);
  return PrayerTimesCalculator.calculateDailySchedule(
    city: city,
    isHanafiAsr: isHanafi,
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

class DailySunnahItem {
  final String id;
  final String title;
  final String subtitle;
  final bool isCompleted;

  const DailySunnahItem({
    required this.id,
    required this.title,
    required this.subtitle,
    this.isCompleted = false,
  });

  DailySunnahItem copyWith({bool? isCompleted}) {
    return DailySunnahItem(
      id: id,
      title: title,
      subtitle: subtitle,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class DailySunnahsNotifier extends StateNotifier<List<DailySunnahItem>> {
  DailySunnahsNotifier()
      : super(const [
          DailySunnahItem(id: 'adhkar_morning', title: 'Morning Adhkar', subtitle: 'Prophetic remembrance after Fajr', isCompleted: true),
          DailySunnahItem(id: 'duha', title: 'Salat ad-Duha (Forenoon)', subtitle: '2 to 8 rak\'ahs after sunrise', isCompleted: true),
          DailySunnahItem(id: 'adhkar_evening', title: 'Evening Adhkar', subtitle: 'Remembrance before Maghrib', isCompleted: false),
          DailySunnahItem(id: 'witr', title: 'Salat al-Witr', subtitle: 'Odd-numbered night prayer before sleep', isCompleted: false),
        ]);

  void toggle(String id) {
    state = state.map((item) {
      if (item.id == id) {
        return item.copyWith(isCompleted: !item.isCompleted);
      }
      return item;
    }).toList();
  }
}

final dailySunnahsProvider = StateNotifierProvider<DailySunnahsNotifier, List<DailySunnahItem>>((ref) {
  return DailySunnahsNotifier();
});
