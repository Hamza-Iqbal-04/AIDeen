import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../data/services/prayer_notification_service.dart';
import '../../domain/models/prayer_times.dart';
import '../../domain/services/prayer_times_calculator.dart';
import '../providers/deen_providers.dart';
import '../widgets/adhkar_tasbih_sheet.dart';

class DeenDashboardScreen extends ConsumerWidget {
  const DeenDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(deenSettingsProvider);
    final schedule = ref.watch(prayerScheduleProvider);
    final hijri = ref.watch(hijriDateProvider);
    final qiblaBearing = ref.watch(qiblaBearingProvider);
    final qiblaCardinal = ref.watch(qiblaCardinalProvider);
    final compassHeading = ref.watch(deviceCompassHeadingProvider).valueOrNull;
    final sunnahState = ref.watch(dailySunnahsProvider);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      body: SafeArea(
        bottom: false,
        child: ResponsiveContainer(
          maxWidth: 640,
          child: ListView(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 8,
              bottom: 96 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              // Top Action Bar (matches Consultations & Settings)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: () => _showLocationPickerSheet(context, ref),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (settings.isLocatingGps)
                              const SizedBox(
                                width: 13,
                                height: 13,
                                child: CircularProgressIndicator.adaptive(
                                  strokeWidth: 1.8,
                                ),
                              )
                            else
                              Icon(
                                settings.city.isGps
                                    ? CupertinoIcons.location_fill
                                    : CupertinoIcons.location_solid,
                                size: 14,
                                color: AppColors.primary,
                              ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                settings.city.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              CupertinoIcons.chevron_down,
                              size: 12,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => _showCalculationAndAlertSheet(context, ref),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Calculation & Alerts',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Apple Large Title + Quiet Date Subtitle
              Text(
                'Deen',
                style: TextStyle(
                  color: AppColors.textPrimaryOf(context),
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${hijri.formattedTitle} · ${settings.method.label}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),

              if (settings.locationError != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.35),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    settings.locationError!,
                    style: const TextStyle(color: AppColors.error, fontSize: 12),
                  ),
                ),
              ],

              const SizedBox(height: 14),

              // 1. Next Prayer Hero Card (24px squircle)
              _buildNextPrayerHeroCard(context, schedule, settings, isDark),

              const SizedBox(height: 20),

              // 2. Prayer Times & Daily Prayer Checkboxes (22px Inset Grouped)
              _buildPrayerTimesSection(
                context,
                ref,
                schedule,
                settings,
                sunnahState,
                isDark,
              ),

              const SizedBox(height: 20),

              // 3. Qibla Compass (22px squircle)
              _buildQiblaSection(
                context,
                bearing: qiblaBearing,
                cardinal: qiblaCardinal,
                compassHeading: compassHeading,
                isDark: isDark,
              ),

              const SizedBox(height: 20),

              // 4. Daily Sunnahs & Adhkar (22px Inset Grouped matching Settings)
              _buildSunnahsSection(context, ref, sunnahState, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextPrayerHeroCard(
    BuildContext context,
    DailyPrayerSchedule schedule,
    DeenSettingsState settings,
    bool isDark,
  ) {
    final next = schedule.nextPrayer;
    final prev = schedule.previousPrayer;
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
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXT PRAYER',
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      next.name,
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(context),
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Scheduled at ${next.formattedTime}',
                      style: TextStyle(
                        color: AppColors.textSecondaryOf(context),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      countdownText,
                      style: const TextStyle(
                        color: AppColors.emerald,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    settings.isHanafiAsr ? 'Hanafi Asr (2x)' : 'Standard Asr (1x)',
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: schedule.progressToNext.clamp(0.04, 1.0),
              minHeight: 6,
              backgroundColor:
                  isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.emerald),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${prev.name} ${prev.formattedTime}',
                style: TextStyle(color: AppColors.textMutedOf(context), fontSize: 11),
              ),
              Text(
                '${next.name} ${next.formattedTime}',
                style: TextStyle(color: AppColors.textMutedOf(context), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesSection(
    BuildContext context,
    WidgetRef ref,
    DailyPrayerSchedule schedule,
    DeenSettingsState settings,
    DailySunnahsState sunnahState,
    bool isDark,
  ) {
    final prayers = schedule.allPrayers;
    final prayedCount = sunnahState.prayedCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
          child: Row(
            children: [
              Text(
                'PRAYER TIMES',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$prayedCount of 5 Prayed',
                style: TextStyle(
                  color: prayedCount > 0
                      ? AppColors.emerald
                      : AppColors.textMutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _showCalculationAndAlertSheet(context, ref),
                child: Text(
                  'Alerts: ${settings.alertMode.label}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderOf(context), width: 0.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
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
                    height: 0.5,
                    thickness: 0.5,
                  ),
                _buildPrayerRow(
                  context,
                  ref,
                  prayers[i],
                  isObligatory: DailySunnahsState.obligatoryPrayers
                      .contains(prayers[i].name),
                  isPrayed:
                      sunnahState.completedPrayers.contains(prayers[i].name),
                  isDark: isDark,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrayerRow(
    BuildContext context,
    WidgetRef ref,
    PrayerTimeItem prayer, {
    required bool isObligatory,
    required bool isPrayed,
    required bool isDark,
  }) {
    final isNext = prayer.isNext;

    return InkWell(
      onTap: isObligatory
          ? () async {
              await HapticFeedback.selectionClick();
              await ref
                  .read(dailySunnahsProvider.notifier)
                  .togglePrayer(prayer.name);
            }
          : null,
      child: Container(
        color: isNext
            ? AppColors.emerald.withValues(alpha: isDark ? 0.12 : 0.08)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (isObligatory)
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isPrayed ? AppColors.emerald : Colors.transparent,
                  border: isPrayed
                      ? null
                      : Border.all(
                          color: isNext
                              ? AppColors.emerald
                              : AppColors.borderOf(context),
                          width: 1.5,
                        ),
                ),
                child: isPrayed
                    ? const Icon(
                        CupertinoIcons.checkmark,
                        size: 13,
                        color: Colors.white,
                      )
                    : null,
              )
            else
              SizedBox(
                width: 22,
                height: 22,
                child: Center(
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.textMutedOf(context).withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prayer.name,
                    style: TextStyle(
                      color: isNext
                          ? AppColors.emerald
                          : (!isObligatory
                              ? AppColors.textMutedOf(context)
                              : AppColors.textPrimaryOf(context)),
                      fontSize: 15,
                      fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  Text(
                    isNext ? '${prayer.description} · Next' : prayer.description,
                    style: TextStyle(
                      color: isNext
                          ? AppColors.emerald.withValues(alpha: 0.85)
                          : AppColors.textMutedOf(context),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              prayer.formattedTime,
              style: TextStyle(
                color: isNext
                    ? AppColors.emerald
                    : (!isObligatory
                        ? AppColors.textMutedOf(context)
                        : AppColors.textPrimaryOf(context)),
                fontSize: 15,
                fontWeight: isNext ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              prayer.arabicName,
              style: GoogleFonts.amiri(
                color: isNext ? AppColors.emerald : AppColors.textMutedOf(context),
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQiblaSection(
    BuildContext context, {
    required double bearing,
    required String cardinal,
    required double? compassHeading,
    required bool isDark,
  }) {
    final hasLiveCompass = compassHeading != null;
    final relativeAngle = hasLiveCompass
        ? ((bearing - compassHeading + 540) % 360) - 180
        : bearing;
    final isAligned = hasLiveCompass && relativeAngle.abs() <= 6.0;
    final needleAngleDeg = hasLiveCompass ? (bearing - compassHeading) : bearing;
    final ringAngleDeg = hasLiveCompass ? -compassHeading : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QIBLA DIRECTION',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                hasLiveCompass
                    ? (isAligned
                        ? 'Aligned · ${bearing.toStringAsFixed(0)}° $cardinal'
                        : '${bearing.toStringAsFixed(0)}° $cardinal · Live')
                    : '${bearing.toStringAsFixed(0)}° $cardinal · Azimuth',
                style: TextStyle(
                  color: isAligned
                      ? AppColors.emerald
                      : AppColors.textMutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isAligned
                  ? AppColors.emerald.withValues(alpha: 0.5)
                  : AppColors.borderOf(context),
              width: isAligned ? 1.0 : 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceInsetOf(context),
                  border: Border.all(
                    color: isAligned
                        ? AppColors.emerald
                        : AppColors.borderOf(context),
                    width: isAligned ? 1.8 : 1.0,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.rotate(
                      angle: ringAngleDeg * (math.pi / 180.0),
                      child: SizedBox(
                        width: 70,
                        height: 70,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              top: 4,
                              child: Text(
                                'N',
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 5,
                              child: Text(
                                'E',
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMutedOf(context),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 4,
                              child: Text(
                                'S',
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMutedOf(context),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 5,
                              child: Text(
                                'W',
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMutedOf(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: needleAngleDeg * (math.pi / 180.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 3.5,
                            height: 22,
                            decoration: BoxDecoration(
                              color: AppColors.emerald,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Container(
                            width: 2.5,
                            height: 16,
                            decoration: BoxDecoration(
                              color: AppColors.textMutedOf(context)
                                  .withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 9,
                      height: 9,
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
                      isAligned
                          ? 'Facing the Holy Kaaba'
                          : (hasLiveCompass
                              ? 'Rotate toward emerald needle'
                              : 'Kaaba Forward Azimuth'),
                      style: TextStyle(
                        color: isAligned
                            ? AppColors.emerald
                            : AppColors.textPrimaryOf(context),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hasLiveCompass
                          ? 'Device heading ${compassHeading.toStringAsFixed(0)}°. Target bearing ${bearing.toStringAsFixed(0)}° $cardinal.'
                          : 'Compass sensor unavailable on this device. ${bearing.toStringAsFixed(0)}° $cardinal from True North.',
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static const List<String> _weekdayShortNames = [
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];

  Widget _buildSunnahsSection(
    BuildContext context,
    WidgetRef ref,
    DailySunnahsState sunnahState,
    bool isDark,
  ) {
    final sunnahs = sunnahState.items;
    final completedCount = sunnahState.completedCount;
    final weekdayLabel = _weekdayShortNames[(DateTime.now().weekday - 1).clamp(0, 6)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DAILY SUNNAHS & ADHKAR · $weekdayLabel',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                '$completedCount of ${sunnahs.length} Completed',
                style: TextStyle(
                  color: completedCount > 0
                      ? AppColors.emerald
                      : AppColors.textMutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderOf(context), width: 0.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (int i = 0; i < sunnahs.length; i++) ...[
                if (i > 0)
                  Divider(
                    color: AppColors.borderOf(context),
                    height: 0.5,
                    thickness: 0.5,
                  ),
                Builder(
                  builder: (_) {
                    final item = sunnahs[i];
                    return InkWell(
                      onTap: () {
                        if (item.hasAdhkarSheet) {
                          AdhkarTasbihSheet.show(context, item);
                        } else {
                          HapticFeedback.selectionClick();
                          ref
                              .read(dailySunnahsProvider.notifier)
                              .toggle(item.id);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                ref
                                    .read(dailySunnahsProvider.notifier)
                                    .toggle(item.id);
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: item.isCompleted
                                        ? AppColors.emerald
                                        : Colors.transparent,
                                    border: item.isCompleted
                                        ? null
                                        : Border.all(
                                            color: AppColors.borderOf(context),
                                            width: 1.5,
                                          ),
                                  ),
                                  child: item.isCompleted
                                      ? const Icon(
                                          CupertinoIcons.checkmark,
                                          size: 13,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      color: item.isCompleted
                                          ? AppColors.textMutedOf(context)
                                          : AppColors.textPrimaryOf(context),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      decoration: item.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  Text(
                                    item.subtitle,
                                    style: TextStyle(
                                      color: AppColors.textMutedOf(context),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (item.hasAdhkarSheet)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text(
                                    'Read',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 2),
                                  Icon(
                                    CupertinoIcons.chevron_right,
                                    size: 13,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showLocationPickerSheet(BuildContext context, WidgetRef ref) {
    final searchController = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final currentSettings = ref.watch(deenSettingsProvider);
          final query = searchController.text.trim().toLowerCase();
          final filteredCities = PrayerTimesCalculator.popularCities.where((c) {
            if (query.isEmpty) return true;
            return c.name.toLowerCase().contains(query) ||
                c.country.toLowerCase().contains(query);
          }).toList();

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.78,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(ctx),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(color: AppColors.borderOf(ctx), width: 0.5),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderOf(ctx),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Prayer Location',
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(ctx),
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: const Text(
                            'Done',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: currentSettings.isLocatingGps
                          ? null
                          : () async {
                              await ref
                                  .read(deenSettingsProvider.notifier)
                                  .detectGpsLocation();
                              if (ctx.mounted &&
                                  ref.read(deenSettingsProvider).locationError ==
                                      null) {
                                Navigator.pop(ctx);
                              }
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceInsetOf(ctx),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.borderOf(ctx),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            if (currentSettings.isLocatingGps)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator.adaptive(
                                  strokeWidth: 2,
                                ),
                              )
                            else
                              const Icon(
                                CupertinoIcons.location_fill,
                                size: 17,
                                color: AppColors.primary,
                              ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                currentSettings.isLocatingGps
                                    ? 'Detecting device GPS coordinates...'
                                    : 'Use Current Device GPS Location',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: TextField(
                      controller: searchController,
                      onChanged: (_) => setModalState(() {}),
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(ctx),
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          CupertinoIcons.search,
                          size: 16,
                          color: AppColors.textMutedOf(ctx),
                        ),
                        hintText: 'Search city or country...',
                        hintStyle: TextStyle(
                          color: AppColors.textMutedOf(ctx),
                          fontSize: 13.5,
                        ),
                        filled: true,
                        fillColor: AppColors.surfaceInsetOf(ctx),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.borderOf(ctx),
                            width: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: ListView.separated(
                      itemCount: filteredCities.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 0.5,
                        thickness: 0.5,
                        color: AppColors.borderOf(ctx),
                      ),
                      itemBuilder: (ctx, i) {
                        final city = filteredCities[i];
                        final isSelected = !currentSettings.city.isGps &&
                            currentSettings.city.name == city.name &&
                            currentSettings.city.country == city.country;

                        return ListTile(
                          title: Text(
                            city.displayName,
                            style: TextStyle(
                              color: AppColors.textPrimaryOf(ctx),
                              fontWeight:
                                  isSelected ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                          subtitle: Text(
                            'Lat ${city.latitude.toStringAsFixed(2)}, Lng ${city.longitude.toStringAsFixed(2)} · UTC${city.timezoneOffset >= 0 ? '+' : ''}${city.timezoneOffset}',
                            style: TextStyle(
                              color: AppColors.textMutedOf(ctx),
                              fontSize: 11.5,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  CupertinoIcons.checkmark_alt,
                                  color: AppColors.emerald,
                                  size: 18,
                                )
                              : null,
                          onTap: () {
                            ref
                                .read(deenSettingsProvider.notifier)
                                .selectCity(city);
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
        },
      ),
    );
  }

  void _showCalculationAndAlertSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final settings = ref.watch(deenSettingsProvider);
          final notifier = ref.read(deenSettingsProvider.notifier);
          final isDark = AppColors.isDark(ctx);

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(ctx),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(color: AppColors.borderOf(ctx), width: 0.5),
              ),
            ),
            child: SafeArea(
              top: false,
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderOf(ctx),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Calculation & Alerts',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(ctx),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'REGIONAL CALCULATION METHOD',
                    style: TextStyle(
                      color: AppColors.textMutedOf(ctx),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceInsetOf(ctx),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.borderOf(ctx),
                        width: 0.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (int i = 0;
                            i < PrayerCalculationMethod.values.length;
                            i++) ...[
                          if (i > 0)
                            Divider(
                              height: 0.5,
                              thickness: 0.5,
                              color: AppColors.borderOf(ctx),
                            ),
                          Builder(
                            builder: (_) {
                              final method = PrayerCalculationMethod.values[i];
                              final selected = settings.method == method;
                              return ListTile(
                                dense: true,
                                title: Text(
                                  method.label,
                                  style: TextStyle(
                                    color: AppColors.textPrimaryOf(ctx),
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                                subtitle: Text(
                                  method.region,
                                  style: TextStyle(
                                    color: AppColors.textMutedOf(ctx),
                                    fontSize: 11.5,
                                  ),
                                ),
                                trailing: selected
                                    ? const Icon(
                                        CupertinoIcons.checkmark_alt,
                                        color: AppColors.emerald,
                                        size: 18,
                                      )
                                    : null,
                                onTap: () => notifier.setCalculationMethod(method),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceInsetOf(ctx),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.borderOf(ctx),
                        width: 0.5,
                      ),
                    ),
                    child: SwitchListTile.adaptive(
                      title: Text(
                        'Hanafi Asr Calculation',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(ctx),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '2x shadow ratio instead of standard 1x',
                        style: TextStyle(
                          color: AppColors.textMutedOf(ctx),
                          fontSize: 12,
                        ),
                      ),
                      value: settings.isHanafiAsr,
                      activeTrackColor: AppColors.emerald,
                      onChanged: (val) => notifier.setHanafiAsr(val),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'PRAYER NOTIFICATIONS',
                    style: TextStyle(
                      color: AppColors.textMutedOf(ctx),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: DeenAlertMode.values.map((mode) {
                      final isSelected = settings.alertMode == mode;
                      return ChoiceChip(
                        label: Text(mode.label),
                        selected: isSelected,
                        selectedColor:
                            isDark ? Colors.white : const Color(0xFF1C1C1E),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? (isDark ? Colors.black : Colors.white)
                              : AppColors.textPrimaryOf(ctx),
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                        onSelected: (_) async {
                          final ok = await notifier.setAlertMode(mode);
                          if (!ok && ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Notification permission was not granted.',
                                ),
                              ),
                            );
                          }
                        },
                      );
                    }).toList(),
                  ),
                  if (settings.alertMode != DeenAlertMode.off) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: PrayerNotificationService.schedulablePrayers
                          .map((name) {
                        final enabled =
                            settings.enabledPrayerAlerts.contains(name);
                        return FilterChip(
                          label: Text(name),
                          selected: enabled,
                          selectedColor:
                              AppColors.emerald.withValues(alpha: 0.14),
                          checkmarkColor: AppColors.emerald,
                          labelStyle: TextStyle(
                            color: enabled
                                ? AppColors.emerald
                                : AppColors.textPrimaryOf(ctx),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => notifier.togglePrayerAlert(name),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
