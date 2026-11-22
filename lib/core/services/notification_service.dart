import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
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

  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    tz_data.initializeTimeZones();
    try {
      final timeZoneName = await AsyncTimeout.run(
        action: FlutterTimezone.getLocalTimezone,
        timeout: AsyncTimeout.notificationTimeout,
        operationName: 'getLocalTimezone',
        onTimeout: () => 'UTC',
      );
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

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

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String title = 'Time to keep your streak in orbit!',
    String body = 'A daily practice keeps you sharp. Log your problem today!',
  }) async {
    await circuitBreaker.execute(() async {
      if (!_isInitialized) await initialize();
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
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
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
