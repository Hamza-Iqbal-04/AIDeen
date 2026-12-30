import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../../domain/models/prayer_times.dart';

class PrayerNotificationService {
  PrayerNotificationService._();

  static final PrayerNotificationService instance = PrayerNotificationService._();

  static const int _basePrayerNotificationId = 4100;
  static const List<String> schedulablePrayers = [
    'Fajr',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
  ];

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<bool> _ensureInitialized() async {
    if (_initialized) return true;
    try {
      tzdata.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestPermission() async {
    final ok = await _ensureInitialized();
    if (!ok) return false;

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await androidPlugin?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    } catch (_) {}
    return true;
  }

  Future<void> cancelAllPrayerAlerts() async {
    final ok = await _ensureInitialized();
    if (!ok) return;
    try {
      for (int i = 0; i < schedulablePrayers.length; i++) {
        await _plugin.cancel(id: _basePrayerNotificationId + i);
      }
    } catch (_) {}
  }

  Future<void> syncDailyScheduleAlerts({
    required DailyPrayerSchedule schedule,
    required DeenAlertMode mode,
    required Set<String> enabledPrayers,
  }) async {
    await cancelAllPrayerAlerts();
    if (mode == DeenAlertMode.off || enabledPrayers.isEmpty) return;

    final ok = await _ensureInitialized();
    if (!ok) return;

    final now = DateTime.now();
    final items = [
      schedule.fajr,
      schedule.dhuhr,
      schedule.asr,
      schedule.maghrib,
      schedule.isha,
    ];

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (!enabledPrayers.contains(item.name)) continue;

      final targetTime = item.time.isAfter(now)
          ? item.time
          : item.time.add(const Duration(days: 1));
      final scheduledTz = tz.TZDateTime.from(targetTime, tz.UTC);

      final channelId = 'aideen_prayer_${mode.id}';
      final channelName = 'Prayer Alerts (${mode.label})';
      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'Daily prayer schedule reminders',
        importance: Importance.high,
        priority: Priority.high,
        playSound: mode == DeenAlertMode.chime,
        enableVibration: mode != DeenAlertMode.silent,
      );
      final darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentSound: mode == DeenAlertMode.chime,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );

      try {
        await _plugin.zonedSchedule(
          id: _basePrayerNotificationId + i,
          scheduledDate: scheduledTz,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: '${item.name} Prayer (${item.formattedTime})',
          body: '${schedule.cityName} · ${item.description}',
          payload: 'deen_prayer:${item.name}',
        );
      } catch (_) {}
    }
  }
}
