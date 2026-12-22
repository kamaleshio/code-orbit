import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

final notificationCircuitBreakerProvider =
    ChangeNotifierProvider<CircuitBreaker>((ref) {
  final notifService = ref.watch(notificationServiceProvider);
  return notifService.circuitBreaker;
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationService {
  NotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    CircuitBreaker? circuitBreaker,
  })  : _notificationsPlugin = plugin ?? FlutterLocalNotificationsPlugin(),
        circuitBreaker = circuitBreaker ??
            CircuitBreaker(
              serviceName: 'notifications',
              failureThreshold: 3,
              resetTimeout: const Duration(seconds: 30),
            );

  final FlutterLocalNotificationsPlugin _notificationsPlugin;
  final CircuitBreaker circuitBreaker;

  bool _isInitialized = false;
  bool _tzInitialized = false;
  static const MethodChannel _settingsChannel = MethodChannel(
    'com.codeorbit.app/system_settings',
  );

  bool get isInitialized => _isInitialized;

  String get currentTimezoneName {
    try {
      if (!_tzInitialized) {
        tz_data.initializeTimeZones();
        _tzInitialized = true;
      }
      return tz.local.name;
    } catch (_) {
      return 'UTC';
    }
  }

  Future<String> refreshLocalTimezone() async {
    if (!_tzInitialized) {
      tz_data.initializeTimeZones();
      _tzInitialized = true;
    }
    try {
      final timeZoneName = await AsyncTimeout.run(
        action: FlutterTimezone.getLocalTimezone,
        timeout: AsyncTimeout.notificationTimeout,
        operationName: 'getLocalTimezone',
        onTimeout: () => 'UTC',
      );
      tz.setLocalLocation(tz.getLocation(timeZoneName));
      return timeZoneName;
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
      return 'UTC';
    }
  }

  Future<void> initialize() async {
    if (_isInitialized) return;

    if (!_tzInitialized) {
      tz_data.initializeTimeZones();
      _tzInitialized = true;
    }
    await refreshLocalTimezone();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await AsyncTimeout.run(
        action: () => _notificationsPlugin.initialize(initSettings),
        timeout: AsyncTimeout.notificationTimeout,
        operationName: 'initializeNotifications',
      );
      _isInitialized = true;
    } catch (e, stack) {
      AppLogger.instance.error(
        'notification_init_failed',
        feature: 'notifications',
        error: e,
        stackTrace: stack,
        message: 'Notification service initialization failed.',
      );
    }
  }

  Future<bool> areNotificationsEnabled() async {
    try {
      final android =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        return await android.areNotificationsEnabled() ?? false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openSystemNotificationSettings() async {
    try {
      final opened = await _settingsChannel.invokeMethod<bool>(
        'openNotificationSettings',
      );
      return opened ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestPermission() async {
    return circuitBreaker.execute(() async {
      try {
        final android =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        if (android != null) {
          final granted = await AsyncTimeout.run(
            action: android.requestNotificationsPermission,
            timeout: AsyncTimeout.notificationTimeout,
            operationName: 'androidRequestNotificationsPermission',
          );
          return granted ?? false;
        }

        final ios = _notificationsPlugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        if (ios != null) {
          final granted = await AsyncTimeout.run(
            action: () => ios.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ),
            timeout: AsyncTimeout.notificationTimeout,
            operationName: 'iosRequestPermissions',
          );
          return granted ?? false;
        }

        return true;
      } catch (e, stack) {
        AppLogger.instance.error(
          'notification_permission_error',
          feature: 'notifications',
          error: e,
          stackTrace: stack,
        );
        rethrow;
      }
    });
  }

  /// Evaluates whether [hour] and [minute] fall inside quiet hours
  /// window (supports both daytime and overnight intervals such as 22:00-07:00).
  static bool isTimeWithinQuietHours({
    required int hour,
    required int minute,
    required bool quietHoursEnabled,
    required int quietStartHour,
    required int quietStartMinute,
    required int quietEndHour,
    required int quietEndMinute,
  }) {
    if (!quietHoursEnabled) return false;
    final target = hour * 60 + minute;
    final start = quietStartHour * 60 + quietStartMinute;
    final end = quietEndHour * 60 + quietEndMinute;
    if (start == end) return false;
    if (start < end) {
      return target >= start && target < end;
    }
    return target >= start || target < end;
  }

  static List<int> parseWeekdaysJson(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List<dynamic>) {
        final days = decoded
            .map((e) => e is num ? e.toInt() : int.tryParse('$e'))
            .whereType<int>()
            .where((d) => d >= 1 && d <= 7)
            .toSet()
            .toList()
          ..sort();
        if (days.isNotEmpty) return days;
      }
    } catch (_) {}
    return const [1, 2, 3, 4, 5, 6, 7];
  }

  Future<void> cancelReminderNotificationIds(int notificationId) async {
    await circuitBreaker.execute(() async {
      await AsyncTimeout.run(
        action: () async {
          await _notificationsPlugin.cancel(notificationId);
          for (var day = 1; day <= 7; day++) {
            await _notificationsPlugin.cancel(notificationId * 10 + day);
          }
        },
        timeout: AsyncTimeout.notificationTimeout,
        operationName: 'cancelReminderIds',
      );
    });
  }

  /// Schedules or cancels a structured [ReminderEntry] using inexact Android
  /// scheduling (`inexactAllowWhileIdle`) with timezone refresh and quiet-hours
  /// protection, never duplicating OS notifications.
  Future<void> scheduleReminderEntry(ReminderEntry reminder) async {
    await cancelReminderNotificationIds(reminder.notificationId);
    if (!reminder.isEnabled) return;

    if (isTimeWithinQuietHours(
      hour: reminder.hour,
      minute: reminder.minute,
      quietHoursEnabled: reminder.quietHoursEnabled,
      quietStartHour: reminder.quietStartHour,
      quietStartMinute: reminder.quietStartMinute,
      quietEndHour: reminder.quietEndHour,
      quietEndMinute: reminder.quietEndMinute,
    )) {
      AppLogger.instance.info(
        'reminder_suppressed_quiet_hours',
        feature: 'notifications',
        message:
            'Reminder ${reminder.id} skipped because time falls in quiet hours.',
      );
      return;
    }

    await circuitBreaker.execute(() async {
      if (!_isInitialized) await initialize();
      await refreshLocalTimezone();

      final days = parseWeekdaysJson(reminder.weekdaysJson);
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_orbit_reminder',
          'Practice Reminders',
          channelDescription:
              'Timezone-aware reminders for coding practice, streaks, and goals',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

      if (reminder.frequency == 'daily' && days.length == 7) {
        final scheduledDate =
            _nextInstanceOfTime(reminder.hour, reminder.minute);
        await AsyncTimeout.run(
          action: () => _notificationsPlugin.zonedSchedule(
            reminder.notificationId,
            reminder.title,
            reminder.customMessage,
            scheduledDate,
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.time,
          ),
          timeout: AsyncTimeout.notificationTimeout,
          operationName: 'zonedScheduleDaily',
        );
      } else {
        for (final weekday in days) {
          final scheduledDate = _nextInstanceOfWeekdayTime(
            weekday,
            reminder.hour,
            reminder.minute,
          );
          await AsyncTimeout.run(
            action: () => _notificationsPlugin.zonedSchedule(
              reminder.notificationId * 10 + weekday,
              reminder.title,
              reminder.customMessage,
              scheduledDate,
              details,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
              matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
            ),
            timeout: AsyncTimeout.notificationTimeout,
            operationName: 'zonedScheduleWeekday',
          );
        }
      }
    });
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String title = 'Time to keep your streak in orbit!',
    String body = 'A daily practice keeps you sharp. Log your problem today!',
  }) async {
    await circuitBreaker.execute(() async {
      if (!_isInitialized) await initialize();
      await refreshLocalTimezone();
      await cancelAll();

      final scheduledDate = _nextInstanceOfTime(hour, minute);

      await AsyncTimeout.run(
        action: () => _notificationsPlugin.zonedSchedule(
          0,
          title,
          body,
          scheduledDate,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'daily_orbit_reminder',
              'Daily Practice Reminders',
              channelDescription:
                  'Notifications reminding you to practice coding problems daily',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        ),
        timeout: AsyncTimeout.notificationTimeout,
        operationName: 'zonedSchedule',
      );
    });
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  tz.TZDateTime _nextInstanceOfWeekdayTime(
    int weekday,
    int hour,
    int minute,
  ) {
    var scheduled = _nextInstanceOfTime(hour, minute);
    while (scheduled.weekday != weekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> showInstantNotification({
    int id = 1,
    required String title,
    required String body,
  }) async {
    await circuitBreaker.execute(() async {
      if (!_isInitialized) await initialize();
      await AsyncTimeout.run(
        action: () => _notificationsPlugin.show(
          id,
          title,
          body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'daily_orbit_reminder',
              'Daily Practice Reminders',
              channelDescription:
                  'Notifications reminding you to practice coding problems daily',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
        ),
        timeout: AsyncTimeout.notificationTimeout,
        operationName: 'showInstantNotification',
      );
    });
  }

  Future<void> cancelAll() async {
    await circuitBreaker.execute(() async {
      await AsyncTimeout.run(
        action: _notificationsPlugin.cancelAll,
        timeout: AsyncTimeout.notificationTimeout,
        operationName: 'cancelAllNotifications',
      );
    });
  }
}
