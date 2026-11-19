import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../domain/services/prayer_times_calculator.dart';
import '../../domain/models/prayer_times.dart';
import '../providers/deen_providers.dart';

class DeenDashboardScreen extends ConsumerWidget {
  const DeenDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(prayerScheduleProvider);
    final selectedCity = ref.watch(selectedCityProvider);
    final qiblaBearing = ref.watch(qiblaBearingProvider);
    final qiblaCardinal = ref.watch(qiblaCardinalProvider);
    final sunnahs = ref.watch(dailySunnahsProvider);
    final completedSunnahs = sunnahs.where((s) => s.isCompleted).length;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      body: SafeArea(
        bottom: false,
        child: ResponsiveContainer(
          maxWidth: 600,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              // 1. Header with Hijri Date & City Chip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '9 JUMADA AL-AWWAL 1448 AH',
                        style: TextStyle(
                          color: AppColors.emerald,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Daily Deen',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  _buildCityChip(context, ref, selectedCity),
                ],
              ),

              const SizedBox(height: 16),

              // 2. Next Prayer Hero Card (Apple Weather style, 24px squircle)
              _buildNextPrayerHeroCard(context, schedule, isDark),

              const SizedBox(height: 16),

              // 3. 5-Prayer Inset Strip (22px squircle)
              _buildPrayerTimesStrip(context, schedule, isDark),

              const SizedBox(height: 16),

              // 4. Qibla Precision Compass Card (22px squircle)
              _buildQiblaCard(context, qiblaBearing, qiblaCardinal, isDark),

              const SizedBox(height: 16),

              // 5. Daily Sunnah & Adhkar Tracker (22px squircle)
              _buildSunnahsTrackerCard(context, ref, sunnahs, completedSunnahs, isDark),

              const SizedBox(height: 90), // Bottom padding for navigation shell
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCityChip(BuildContext context, WidgetRef ref, CityCoordinates currentCity) {
    return GestureDetector(
      onTap: () => _showCityPicker(context, ref, currentCity),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderOf(context), width: 0.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(CupertinoIcons.location_solid, size: 14, color: AppColors.emerald),
            const SizedBox(width: 5),
            Text(
              currentCity.displayName,
              style: TextStyle(
                color: AppColors.textPrimaryOf(context),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 2),
            Icon(CupertinoIcons.chevron_down, size: 12, color: AppColors.textMutedOf(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildNextPrayerHeroCard(BuildContext context, DailyPrayerSchedule schedule, bool isDark) {
    final next = schedule.nextPrayer;
    final hours = schedule.timeUntilNext.inHours;
    final minutes = schedule.timeUntilNext.inMinutes % 60;
    final countdownText = hours > 0 ? 'In ${hours}h ${minutes}m' : 'In ${minutes}m';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NEXT PRAYER',
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    next.name,
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(context),
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Scheduled at ${next.formattedTime}',
                    style: TextStyle(
                      color: AppColors.textSecondaryOf(context),
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.emerald.withOpacity(0.3), width: 0.8),
                    ),
                    child: Text(
                      countdownText,
                      style: const TextStyle(
                        color: AppColors.emerald,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Classical Astronomical Calc',
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: schedule.progressToNext.clamp(0.05, 1.0),
              minHeight: 7,
              backgroundColor: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.emerald),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${schedule.dhuhr.name} ${schedule.dhuhr.formattedTime}',
                style: TextStyle(color: AppColors.textMutedOf(context), fontSize: 11),
              ),
              Text(
                '${schedule.asr.name} ${schedule.asr.formattedTime}',
                style: TextStyle(color: AppColors.textMutedOf(context), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesStrip(BuildContext context, DailyPrayerSchedule schedule, bool isDark) {
    final prayers = schedule.allPrayers;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < prayers.length; i++) ...[
            if (i > 0)
              Divider(
                color: AppColors.borderOf(context),
                height: 1,
                thickness: 0.5,
              ),
            _buildPrayerRow(context, prayers[i], isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildPrayerRow(BuildContext context, PrayerTimeItem prayer, bool isDark) {
    final isNext = prayer.isNext;

    return Container(
      color: isNext
          ? AppColors.emerald.withOpacity(isDark ? 0.12 : 0.08)
          : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isNext ? AppColors.emerald : Colors.transparent,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prayer.name,
                    style: TextStyle(
                      color: isNext ? AppColors.emerald : AppColors.textPrimaryOf(context),
                      fontSize: 15,
                      fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                  Text(
                    isNext ? '${prayer.description} · Next Prayer' : prayer.description,
                    style: TextStyle(
                      color: isNext ? AppColors.emerald.withOpacity(0.85) : AppColors.textMutedOf(context),
                      fontSize: 11,
                      fontWeight: isNext ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              Text(
                prayer.formattedTime,
                style: TextStyle(
                  color: isNext ? AppColors.emerald : AppColors.textPrimaryOf(context),
                  fontSize: 15,
                  fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                prayer.arabicName,
                style: TextStyle(
                  color: isNext ? AppColors.emerald : AppColors.textMutedOf(context),
                  fontSize: 15,
                  fontFamily: 'Amiri',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQiblaCard(BuildContext context, double bearing, String cardinal, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(CupertinoIcons.compass, size: 16, color: AppColors.emerald),
                  const SizedBox(width: 7),
                  Text(
                    'QIBLA DIRECTION',
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${bearing.toStringAsFixed(0)}° $cardinal',
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // Visual rotating compass dial
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? const Color(0xFF141416) : const Color(0xFFF7F7F9),
                  border: Border.all(color: AppColors.borderOf(context), width: 1.5),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned(top: 4, child: Text('N', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.textMuted))),
                    const Positioned(right: 4, child: Text('E', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.textMuted))),
                    const Positioned(bottom: 4, child: Text('S', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.textMuted))),
                    const Positioned(left: 4, child: Text('W', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.textMuted))),
                    Transform.rotate(
                      angle: bearing * (3.141592653589793 / 180.0),
                      child: Container(
                        width: 3,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.emerald,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceOf(context),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.emerald, width: 2),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Facing the Holy Kaaba',
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(context),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Direct forward azimuth calculated 100% offline via spherical trigonometry to Makkah al-Mukarramah.',
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSunnahsTrackerCard(
    BuildContext context,
    WidgetRef ref,
    List<DailySunnahItem> sunnahs,
    int completedCount,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DAILY SUNNAHS & ADHKAR',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                '$completedCount of ${sunnahs.length} Completed',
                style: const TextStyle(
                  color: AppColors.emerald,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: [
              for (final item in sunnahs) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF141416) : const Color(0xFFF7F7F9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                    ),
                    child: CheckboxListTile(
                      value: item.isCompleted,
                      activeColor: AppColors.emerald,
                      dense: true,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Text(
                        item.subtitle,
                        style: TextStyle(
                          color: AppColors.textMutedOf(context),
                          fontSize: 11.5,
                        ),
                      ),
                      onChanged: (_) {
                        ref.read(dailySunnahsProvider.notifier).toggle(item.id);
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showCityPicker(BuildContext context, WidgetRef ref, CityCoordinates currentCity) {
    final cities = PrayerTimesCalculator.popularCities;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.55,
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: AppColors.borderOf(context), width: 0.5)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderOf(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Select City for Astronomical Times',
              style: TextStyle(
                color: AppColors.textPrimaryOf(context),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                itemCount: cities.length,
                separatorBuilder: (_, __) => Divider(color: AppColors.borderOf(context), height: 1, thickness: 0.5),
                itemBuilder: (context, idx) {
                  final city = cities[idx];
                  final isSelected = city.name == currentCity.name;
                  return ListTile(
                    leading: Icon(
                      CupertinoIcons.location_solid,
                      color: isSelected ? AppColors.emerald : AppColors.textMutedOf(context),
                      size: 18,
                    ),
                    title: Text(
                      city.displayName,
                      style: TextStyle(
                        color: isSelected ? AppColors.emerald : AppColors.textPrimaryOf(context),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 15,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(CupertinoIcons.checkmark_alt, color: AppColors.emerald, size: 20)
                        : null,
                    onTap: () {
                      ref.read(selectedCityProvider.notifier).state = city;
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
