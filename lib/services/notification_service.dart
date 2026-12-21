import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/user_profile.dart';

class NotificationService {
  static const int waterReminderId = 101;
  static const int mealReminderId = 102;
  static const int weighInReminderId = 103;

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();
      _setLocalTimezoneFromOffset();

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
      );

      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Safe no-op in unsupported/headless environments (e.g. unit tests)
    }
  }

  static void _setLocalTimezoneFromOffset() {
    try {
      final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
      for (final entry in tz.timeZoneDatabase.locations.entries) {
        if (entry.value.currentTimeZone.offset == offsetMs) {
          tz.setLocalLocation(entry.value);
          return;
        }
      }
      tz.setLocalLocation(tz.UTC);
    } catch (_) {}
  }

  static Future<bool> requestPermissions() async {
    await init();
    if (kIsWeb) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await androidImpl?.requestNotificationsPermission() ?? true;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosImpl = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        return await iosImpl?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            true;
      }
    } catch (_) {}
    return true;
  }

  static tz.TZDateTime _nextInstanceOfHour(int hour) {
    final now = tz.TZDateTime.now(tz.local);
    final safeHour = hour.clamp(0, 23);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, safeHour, 0);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  static NotificationDetails _details({
    required String channelId,
    required String channelName,
    required String description,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: description,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  static Future<void> syncReminders(UserProfile profile) async {
    await init();
    if (!_initialized || kIsWeb) return;

    final anyEnabled = profile.waterReminderEnabled ||
        profile.mealReminderEnabled ||
        profile.weighInReminderEnabled;
    if (anyEnabled) {
      await requestPermissions();
    }

    await _syncDaily(
      id: waterReminderId,
      enabled: profile.waterReminderEnabled,
      hour: profile.waterReminderHour,
      title: '💧 Hydration Check-In',
      body: 'Time for a glass of water to hit your daily hydration target!',
      channelId: 'caltrack_water',
      channelName: 'Hydration Reminders',
    );

    await _syncDaily(
      id: mealReminderId,
      enabled: profile.mealReminderEnabled,
      hour: profile.mealReminderHour,
      title: '🍽️ Log Today\'s Meals',
      body: 'Take 30 seconds to log dinner and review your macro balance.',
      channelId: 'caltrack_meals',
      channelName: 'Meal Reminders',
    );

    await _syncDaily(
      id: weighInReminderId,
      enabled: profile.weighInReminderEnabled,
      hour: profile.weighInReminderHour,
      title: '⚖️ Morning Weigh-In',
      body: 'Log your weight to keep your adaptive TDEE & goal trend accurate.',
      channelId: 'caltrack_weight',
      channelName: 'Weigh-In Reminders',
    );
  }

  static Future<void> _syncDaily({
    required int id,
    required bool enabled,
    required int hour,
    required String title,
    required String body,
    required String channelId,
    required String channelName,
  }) async {
    try {
      await _plugin.cancel(id: id);
      if (!enabled) return;

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: _nextInstanceOfHour(hour),
        notificationDetails: _details(
          channelId: channelId,
          channelName: channelName,
          description: 'Daily $channelName from CaLtrack AI',
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }
}
