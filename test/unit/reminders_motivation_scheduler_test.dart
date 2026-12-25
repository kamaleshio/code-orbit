import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/reminders/data/reminder_preferences_repository.dart';
import 'package:codeorbit/features/reminders/data/reminder_scheduler.dart';
import 'package:codeorbit/features/reminders/data/sms_delivery_service.dart';
import 'package:codeorbit/features/reminders/domain/daily_focus_reminder_service.dart';
import 'package:codeorbit/features/reminders/domain/motivation_notification_service.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingNotificationService extends NotificationService {
  _RecordingNotificationService({this.permissionGranted = true});

  bool permissionGranted;
  final List<int> cancelledIds = [];
  final List<
      (
        int id,
        int hour,
        int minute,
        String title,
        String body,
        String payload
      )> scheduledDaily = [];
  final List<(int id, DateTime at, String title, String body, String payload)>
      scheduledOneShots = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<String> refreshLocalTimezone() async => 'UTC';

  @override
  Future<bool> areNotificationsEnabled() async => permissionGranted;

  @override
  Future<void> cancelNotificationId(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelNotificationRange(int startId, int count) async {
    for (var i = 0; i < count; i++) {
      cancelledIds.add(startId + i);
    }
  }

  @override
  Future<void> scheduleDailySlot({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required String payload,
    String channelId = 'daily_focus_channel',
    String channelName = 'Daily Focus Reminders',
    String channelDescription = '',
  }) async {
    scheduledDaily.add((id, hour, minute, title, body, payload));
  }

  @override
  Future<void> scheduleOneShotSlot({
    required int id,
    required DateTime scheduledLocalTime,
    required String title,
    required String body,
    required String payload,
    String channelId = 'motivation_channel',
    String channelName = 'Motivation Reminders',
    String channelDescription = '',
  }) async {
    scheduledOneShots.add((id, scheduledLocalTime, title, body, payload));
  }
}

class _MockDio extends Mock implements Dio {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DailyFocusReminderService', () {
    test(
        'personalizes message from real SQLite problem & streak without faking data',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      // Empty state: never invents a problem title or fake streak.
      final emptyMsg =
          await const DailyFocusReminderService().buildPersonalizedMessage(
        db: db,
        prefs: const ReminderPreferencesModel(dailyFocusHour: 8),
        now: DateTime(2026, 12, 23, 7, 30),
      );
      expect(emptyMsg.title, DailyFocusReminderService.notificationTitle);
      expect(emptyMsg.problemTitle, isNull);
      expect(emptyMsg.body, contains('Good morning!'));

      // With cached catalog & real today solve: references actual problem & streak.
      await db.foundationDao.upsertCatalogBatch([
        ProblemCatalogItemsCompanion.insert(
          slug: 'two-sum',
          frontendId: const drift.Value('1'),
          title: 'Two Sum',
          difficulty: const drift.Value('Easy'),
          topicsJson: const drift.Value('["Array","Hash Table"]'),
          url: 'https://leetcode.com/problems/two-sum/',
          cachedAt: DateTime(2026, 12, 23),
        ),
      ]);
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'solve-today',
          title: 'Valid Anagram',
          platform: 'LeetCode',
          topic: 'String',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 12, 23),
          slug: const drift.Value('valid-anagram'),
          source: const drift.Value('synced'),
        ),
      );

      final realMsg =
          await const DailyFocusReminderService().buildPersonalizedMessage(
        db: db,
        prefs: const ReminderPreferencesModel(dailyFocusHour: 9),
        now: DateTime(2026, 12, 23, 8, 0),
      );
      expect(realMsg.problemTitle, 'Two Sum');
      expect(realMsg.body, contains('Two Sum (Easy)'));
      expect(realMsg.body, contains('1-day coding streak'));
    });

    test('computes next daily occurrence strictly after current time', () {
      const svc = DailyFocusReminderService();
      final before = svc.nextOccurrence(
        now: DateTime(2026, 12, 23, 8, 59),
        hour: 9,
        minute: 0,
      );
      expect(before, DateTime(2026, 12, 23, 9, 0));

      final after = svc.nextOccurrence(
        now: DateTime(2026, 12, 23, 9, 1),
        hour: 9,
        minute: 0,
      );
      expect(after, DateTime(2026, 12, 24, 9, 0));
    });
  });

  group('MotivationNotificationService', () {
    const svc = MotivationNotificationService();

    test('supports every_1_hour, every_2_hours, once_daily, and disabled', () {
      final now = DateTime(2026, 12, 23, 9, 15);
      final h1 = svc.computeUpcomingSlots(
        now: now,
        prefs: const ReminderPreferencesModel(
          motivationFrequency: MotivationFrequency.every1Hour,
          quietHoursEnabled: false,
        ),
        horizonHours: 6,
      );
      expect(h1.length, 6);

      final h2 = svc.computeUpcomingSlots(
        now: now,
        prefs: const ReminderPreferencesModel(
          motivationFrequency: MotivationFrequency.every2Hours,
          quietHoursEnabled: false,
        ),
        horizonHours: 6,
      );
      expect(h2.length, 3);

      final once = svc.computeUpcomingSlots(
        now: now,
        prefs: const ReminderPreferencesModel(
          motivationFrequency: MotivationFrequency.onceDaily,
        ),
      );
      expect(once.length, 1);
      expect(once.first.scheduledAt.hour, 14);

      final disabled = svc.computeUpcomingSlots(
        now: now,
        prefs: const ReminderPreferencesModel(
          motivationEnabled: false,
          motivationFrequency: MotivationFrequency.disabled,
        ),
      );
      expect(disabled, isEmpty);
    });

    test(
        'respects overnight quiet hours (22:00-07:00), never emits past backlog, and rotates messages',
        () {
      final now = DateTime(2026, 12, 23, 21, 10);
      final slots = svc.computeUpcomingSlots(
        now: now,
        prefs: const ReminderPreferencesModel(
          motivationFrequency: MotivationFrequency.every1Hour,
          quietHoursEnabled: true,
          quietStartHour: 22,
          quietStartMinute: 0,
          quietEndHour: 7,
          quietEndMinute: 0,
        ),
        horizonHours: 14,
      );

      expect(slots, isNotEmpty);
      for (final slot in slots) {
        expect(slot.scheduledAt.isAfter(now), isTrue);
        expect(
          svc.isWithinQuietHours(
            slot.scheduledAt,
            const ReminderPreferencesModel(),
          ),
          isFalse,
          reason: 'Slot ${slot.scheduledAt} leaked into quiet hours',
        );
      }

      // First deferred slot after 22:00 should resume at or after 07:00 AM next day.
      expect(slots.first.scheduledAt.hour, 7);

      // Consecutive slots never repeat the exact same motivational copy.
      for (var i = 1; i < slots.length; i++) {
        expect(slots[i].message, isNot(slots[i - 1].message));
      }
    });
  });

  group('ReminderScheduler & Preferences Persistence', () {
    test(
        'schedules Daily Focus + Motivation, cancels prior IDs on change, and clears on disable',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final notif = _RecordingNotificationService();
      final scheduler = ReminderScheduler(db, notif);

      final res1 = await scheduler.updateAndReschedule(
        const ReminderPreferencesModel(
          dailyFocusEnabled: true,
          dailyFocusHour: 9,
          dailyFocusMinute: 30,
          motivationEnabled: true,
          motivationFrequency: MotivationFrequency.every2Hours,
        ),
        now: DateTime(2026, 12, 23, 8, 10),
      );
      expect(res1.dailyScheduled, isTrue);
      expect(res1.motivationScheduledCount, greaterThan(0));
      expect(notif.scheduledDaily.length, 1);
      expect(notif.scheduledDaily.first.$1, 2001);
      expect(notif.scheduledDaily.first.$2, 9);
      expect(notif.scheduledDaily.first.$3, 30);
      expect(notif.scheduledDaily.first.$6, 'daily_focus');
      expect(
        notif.scheduledOneShots
            .every((s) => s.$5 == ReminderScheduler.motivationPayload),
        isTrue,
      );

      // Changing time cancels old IDs first then reschedules cleanly.
      notif.cancelledIds.clear();
      notif.scheduledDaily.clear();
      notif.scheduledOneShots.clear();

      await scheduler.updateAndReschedule(
        res1.preferences.copyWith(dailyFocusHour: 18, dailyFocusMinute: 0),
        now: DateTime(2026, 12, 23, 8, 15),
      );
      expect(notif.cancelledIds, contains(2001));
      expect(notif.cancelledIds, contains(2101));
      expect(notif.scheduledDaily.single.$2, 18);

      // Disabling stops scheduling completely.
      notif.scheduledDaily.clear();
      notif.scheduledOneShots.clear();
      final disabledRes = await scheduler.updateAndReschedule(
        res1.preferences.copyWith(
          dailyFocusEnabled: false,
          motivationEnabled: false,
          motivationFrequency: MotivationFrequency.disabled,
        ),
        now: DateTime(2026, 12, 23, 8, 20),
      );
      expect(disabledRes.dailyScheduled, isFalse);
      expect(disabledRes.motivationScheduledCount, 0);
      expect(notif.scheduledDaily, isEmpty);
      expect(notif.scheduledOneShots, isEmpty);
    });

    test('denies scheduling gracefully when OS permission is revoked',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final notif = _RecordingNotificationService(permissionGranted: false);
      final scheduler = ReminderScheduler(db, notif);

      final res = await scheduler.syncSchedules(now: DateTime(2026, 12, 23, 8));
      expect(res.permissionGranted, isFalse);
      expect(res.dailyScheduled, isFalse);
      expect(res.motivationScheduledCount, 0);
      expect(notif.scheduledDaily, isEmpty);
      expect(notif.scheduledOneShots, isEmpty);
    });
  });

  group('SmsDeliveryService & AndroidManifest Compliance', () {
    test(
        'does not fake SMS delivery when unconfigured and handles consent/failures safely',
        () async {
      final unconfigured = SmsDeliveryService();
      expect(unconfigured.isProviderConfigured, isFalse);

      final noConsent = await unconfigured.sendReminderSms(
        smsEnabled: true,
        consentGranted: false,
        phoneNumber: '+15551234567',
        body: 'Practice now',
        deduplicationKey: 'k1',
      );
      expect(noConsent.status, SmsDeliveryStatus.consentRequired);

      final badPhone = await unconfigured.sendReminderSms(
        smsEnabled: true,
        consentGranted: true,
        phoneNumber: '12345',
        body: 'Practice now',
        deduplicationKey: 'k1',
      );
      expect(badPhone.status, SmsDeliveryStatus.invalidPhoneNumber);

      final missingProvider = await unconfigured.sendReminderSms(
        smsEnabled: true,
        consentGranted: true,
        phoneNumber: '+15551234567',
        body: 'Practice now',
        deduplicationKey: 'k1',
      );
      expect(missingProvider.status, SmsDeliveryStatus.unconfigured);
      expect(missingProvider.isDelivered, isFalse);

      // Configured provider delivers once, prevents duplicates, and handles errors.
      final mockDio = _MockDio();
      when(
        () => mockDio.post<Map<String, dynamic>>(
          'https://sms.example.com/send',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          data: {'ok': true},
          statusCode: 202,
          requestOptions: RequestOptions(path: '/send'),
        ),
      );
      final configured = SmsDeliveryService(
        dio: mockDio,
        webhookUrlOverride: 'https://sms.example.com/send',
      );
      final sent = await configured.sendReminderSms(
        smsEnabled: true,
        consentGranted: true,
        phoneNumber: '+15551234567',
        body: 'Practice now',
        deduplicationKey: 'daily-2026-12-23',
      );
      expect(sent.status, SmsDeliveryStatus.sent);

      final dup = await configured.sendReminderSms(
        smsEnabled: true,
        consentGranted: true,
        phoneNumber: '+15551234567',
        body: 'Practice now',
        deduplicationKey: 'daily-2026-12-23',
      );
      expect(dup.status, SmsDeliveryStatus.duplicateSuppressed);

      // Provider error -> clean failure status without crashing.
      when(
        () => mockDio.post<Map<String, dynamic>>(
          'https://sms.example.com/send',
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/send'),
          response: Response<void>(
            statusCode: 503,
            requestOptions: RequestOptions(path: '/send'),
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      final failed = await configured.sendReminderSms(
        smsEnabled: true,
        consentGranted: true,
        phoneNumber: '+15551234567',
        body: 'Practice now',
        deduplicationKey: 'daily-2026-12-24',
      );
      expect(failed.status, SmsDeliveryStatus.failed);
      expect(LogRecord.sanitize('to +15551234567'),
          isNot(contains('+15551234567')));
      expect(LogRecord.sanitize('to +15551234567'), contains('[REDACTED]'));
    });

    test(
        'ReminderPreferencesRepository stores phone PII in SecureStore and scrubs SQLite',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final storeMap = <String, String>{};
      final fakeSecureStore = _InMemorySmsSecureStore(storeMap);
      final repo = ReminderPreferencesRepository(
        db,
        secureStore: fakeSecureStore,
      );

      await repo.savePreferences(
        const ReminderPreferencesModel(
          smsEnabled: true,
          smsConsentGranted: true,
          smsPhoneNumber: '+15559876543',
        ),
      );

      expect(storeMap['phone'], '+15559876543');
      final rawRow = await db.foundationDao.getReminderPreferences();
      expect(rawRow, isNotNull);
      expect(rawRow!.smsPhoneNumber, isNull);

      final loaded = await repo.getPreferences();
      expect(loaded.smsPhoneNumber, '+15559876543');

      // Legacy plaintext SQLite phone row migrates to SecureStore and clears SQLite.
      storeMap.clear();
      await db.foundationDao.upsertReminderPreferences(
        const ReminderPreferencesCompanion(
          id: drift.Value(ReminderPreferencesRepository.defaultId),
          smsPhoneNumber: drift.Value('+15550001111'),
        ),
      );
      final migrated = await repo.getPreferences();
      expect(migrated.smsPhoneNumber, '+15550001111');
      expect(storeMap['phone'], '+15550001111');
      final scrubbedRow = await db.foundationDao.getReminderPreferences();
      expect(scrubbedRow!.smsPhoneNumber, isNull);
    });

    test(
        'AndroidManifest never requests restricted SEND_SMS or exact-alarm permissions',
        () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('POST_NOTIFICATIONS'));
      expect(manifest, contains('RECEIVE_BOOT_COMPLETED'));
      expect(manifest, isNot(contains('SEND_SMS')));
      expect(manifest, isNot(contains('SCHEDULE_EXACT_ALARM')));
      expect(manifest, isNot(contains('USE_EXACT_ALARM')));
    });
  });
}

class _InMemorySmsSecureStore extends SecureStore {
  _InMemorySmsSecureStore(this._store);

  final Map<String, String> _store;

  @override
  Future<void> saveSmsPhoneNumber(String phoneNumber) async {
    _store['phone'] = phoneNumber.trim();
  }

  @override
  Future<String?> getSmsPhoneNumber() async => _store['phone'];

  @override
  Future<void> deleteSmsPhoneNumber() async {
    _store.remove('phone');
  }
}
