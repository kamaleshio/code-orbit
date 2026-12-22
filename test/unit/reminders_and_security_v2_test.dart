import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/domain/webview_security_policy.dart';
import 'package:codeorbit/features/reminders/data/reminder_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class _MockFlPlugin extends Mock implements FlutterLocalNotificationsPlugin {}

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC'));
    registerFallbackValue(tz.TZDateTime.now(tz.local));
    registerFallbackValue(const NotificationDetails());
    registerFallbackValue(AndroidScheduleMode.inexactAllowWhileIdle);
    registerFallbackValue(UILocalNotificationDateInterpretation.absoluteTime);
  });

  group('Reminders Service & Manifest Policy', () {
    late AppDatabase db;
    late _MockFlPlugin plugin;
    late NotificationService notifService;
    late ReminderService reminderService;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      plugin = _MockFlPlugin();
      when(() => plugin.cancel(any())).thenAnswer((_) async {});
      when(() => plugin.cancelAll()).thenAnswer((_) async {});
      when(
        () => plugin.zonedSchedule(
          any(),
          any(),
          any(),
          any(),
          any(),
          androidScheduleMode: any(named: 'androidScheduleMode'),
          uiLocalNotificationDateInterpretation:
              any(named: 'uiLocalNotificationDateInterpretation'),
          matchDateTimeComponents: any(named: 'matchDateTimeComponents'),
        ),
      ).thenAnswer((_) async {});

      notifService = NotificationService(plugin: plugin);
      reminderService = ReminderService(db, notifService);
    });

    tearDown(() async {
      await db.close();
    });

    test('supports multiple reminders CRUD and quiet hours interval checks',
        () async {
      final r1 = await reminderService.saveReminder(
        title: 'Morning Warmup',
        reminderType: 'daily_practice',
        customMessage: '15 min warm-up solve',
        isEnabled: true,
        hour: 9,
        minute: 30,
        weekdays: const [1, 2, 3, 4, 5],
      );
      expect(r1.reminder.notificationId, 1001);
      expect(r1.reminder.frequency, 'custom');

      final r2 = await reminderService.saveReminder(
        title: 'Night Quiet Suppressed',
        reminderType: 'streak_protection',
        customMessage: 'Late ping',
        isEnabled: true,
        hour: 23,
        minute: 15,
        weekdays: const [1, 2, 3, 4, 5, 6, 7],
        quietHoursEnabled: true,
        quietStartHour: 22,
        quietStartMinute: 0,
        quietEndHour: 7,
        quietEndMinute: 0,
      );
      expect(r2.reminder.notificationId, 1002);
      expect(r2.suppressedByQuietHours, isTrue);
      expect(r2.scheduledInOs, isFalse);

      expect(
        NotificationService.isTimeWithinQuietHours(
          hour: 23,
          minute: 30,
          quietHoursEnabled: true,
          quietStartHour: 22,
          quietStartMinute: 0,
          quietEndHour: 7,
          quietEndMinute: 0,
        ),
        isTrue,
      );
      expect(
        NotificationService.isTimeWithinQuietHours(
          hour: 18,
          minute: 0,
          quietHoursEnabled: true,
          quietStartHour: 22,
          quietStartMinute: 0,
          quietEndHour: 7,
          quietEndMinute: 0,
        ),
        isFalse,
      );

      final all = await reminderService.getReminders();
      expect(all.length, 2);

      await reminderService.deleteReminder(r1.reminder.id);
      expect((await reminderService.getReminders()).length, 1);
    });

    test('AndroidManifest removes SCHEDULE_EXACT_ALARM and USE_EXACT_ALARM',
        () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, isNot(contains('SCHEDULE_EXACT_ALARM')));
      expect(manifest, isNot(contains('USE_EXACT_ALARM')));
      expect(manifest, contains('POST_NOTIFICATIONS'));
    });
  });

  group('Phase 7-8 Security Hardening v2', () {
    test(
        'LogRecord.sanitize redacts x-csrftoken, Set-Cookie, and sensitive query parameters',
        () {
      const raw =
          'x-csrftoken: secret_csrf_abc123; Set-Cookie: session=xyz; GET https://example.com/cb?token=ghp_1234567890abcd';
      final sanitized = LogRecord.sanitize(raw);
      expect(sanitized, isNot(contains('secret_csrf_abc123')));
      expect(sanitized, isNot(contains('ghp_1234567890abcd')));
      expect(sanitized, contains('[REDACTED]'));
    });

    test('WebViewSecurityPolicy blocks lookalike LeetCode hosts', () {
      expect(
        WebViewSecurityPolicy.isTrustedLeetCodeUri(
          Uri.parse('https://leetcode.com/problems/two-sum/'),
        ),
        isTrue,
      );
      expect(
        WebViewSecurityPolicy.isTrustedLeetCodeUri(
          Uri.parse('https://notleetcode.com/problems/two-sum/'),
        ),
        isFalse,
      );
      expect(
        WebViewSecurityPolicy.isTrustedLeetCodeUri(
          Uri.parse('https://leetcode.com.evil.example/problems/two-sum/'),
        ),
        isFalse,
      );
    });

    test(
        'GitDataClient rejects traversal in repository owner/repo/ref arguments',
        () async {
      final client = GitDataClient(tokenProvider: () async => 'ghp_test_token');
      await expectLater(
        () => client.getRepository('../evil', 'repo'),
        throwsA(isA<GitDataException>()),
      );
      await expectLater(
        () => client.getRef('owner', 'repo', 'heads/../secrets'),
        throwsA(isA<GitDataException>()),
      );
    });

    test(
        'ExportService.generateCompleteUserDataJsonString never includes secrets',
        () {
      final jsonStr = ExportService.generateCompleteUserDataJsonString(
        displayName: 'Alex',
        weeklyGoal: 5,
        languageCode: 'en',
        activities: const [],
        accounts: const [],
        consents: const [],
        reminders: const [],
        auditLogs: const [],
      );
      expect(jsonStr,
          contains('"storageModel": "local_only_sqlite_and_keystore"'));
      expect(jsonStr, isNot(contains('LEETCODE_SESSION')));
      expect(jsonStr, isNot(contains('github_pat_')));
    });
  });
}
