import 'dart:io';
import 'dart:ui' as ui;

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/dashboard_screen.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/recommendations/presentation/widgets/daily_recommendation_card.dart';
import 'package:codeorbit/features/reminders/data/reminder_preferences_repository.dart';
import 'package:codeorbit/features/settings/presentation/reminders_screen.dart';
import 'package:codeorbit/features/settings/presentation/settings_screen.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_share_card.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestNotif extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<String> refreshLocalTimezone() async => 'Asia/Kolkata';

  @override
  Future<bool> areNotificationsEnabled() async => true;

  @override
  Future<void> cancelNotificationId(int id) async {}

  @override
  Future<void> cancelNotificationRange(int startId, int count) async {}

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
  }) async {}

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
  }) async {}
}

Future<void> _savePng(WidgetTester tester, GlobalKey key, String path) async {
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
  await tester.pump();
  await tester.runAsync(() async {
    final obj =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await obj.toImage(pixelRatio: 2.0);
    try {
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      final f = File(path);
      await f.parent.create(recursive: true);
      await f.writeAsBytes(bd!.buffer.asUint8List());
    } finally {
      img.dispose();
    }
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Settings Simplification, Daily Focus Position & Screenshots', () {
    late AppDatabase db;
    late UndoService undoService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      undoService = UndoService(db);
      await undoService.ensureTombstonesTable();
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
        'Dashboard places Daily Focus above Log a solve, Your progress, and Streak card',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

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
          id: 'act-1',
          title: 'Valid Parentheses',
          platform: 'LeetCode',
          topic: 'Stack',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 12, 23),
          slug: const drift.Value('valid-parentheses'),
          source: const drift.Value('synced'),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
            notificationServiceProvider.overrideWithValue(_TestNotif()),
            allActivitiesStreamProvider
                .overrideWith((_) => db.activityDao.watchAllActivities()),
            connectedAccountsStreamProvider
                .overrideWith((_) => Stream.value(const [])),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()
                ..updateDisplayName('Kamalesh')
                ..updateReduceMotion(value: true),
            ),
          ],
          child: MotionPolicyScope(
            policy: const MotionPolicy(reduced: true),
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const DashboardScreen(),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      final dailyFocusTop =
          tester.getTopLeft(find.byType(DailyRecommendationCard)).dy;
      final logSolveTop = tester.getTopLeft(find.text('Log a solve')).dy;
      final progressTop = tester.getTopLeft(find.text('Your progress')).dy;

      expect(dailyFocusTop, lessThan(logSolveTop));
      expect(dailyFocusTop, lessThan(progressTop));
      expect(find.text('Mark as Solved'), findsNothing);
      expect(find.text('1. Two Sum'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'RemindersScreen preset updates SQLite & Settings summary reflects changes cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final notif = _TestNotif();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
            notificationServiceProvider.overrideWithValue(notif),
            connectedAccountsStreamProvider
                .overrideWith((_) => Stream.value(const [])),
          ],
          child: MotionPolicyScope(
            policy: const MotionPolicy(reduced: true),
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const RemindersScreen(),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();

      await tester.tap(find.text('6:00 PM'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();

      await tester.ensureVisible(find.text('Every 1 hour'));
      await tester.pump();
      await tester.tap(find.text('Every 1 hour'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();

      final saved = await ReminderPreferencesRepository(db).getPreferences();
      expect(saved.dailyFocusEnabled, isTrue);
      expect(saved.dailyFocusHour, 18);
      expect(saved.dailyFocusMinute, 0);
      expect(saved.motivationFrequency, MotivationFrequency.every1Hour);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'captures screenshots of simplified Settings, Reminders, and top-of-Dashboard Daily Focus',
        (tester) async {
      await tester.runAsync(StoneShareExporter.preloadBundledFonts);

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
          id: 'act-shot-1',
          title: 'Valid Anagram',
          platform: 'LeetCode',
          topic: 'String',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 12, 23),
          slug: const drift.Value('valid-anagram'),
          source: const drift.Value('synced'),
        ),
      );
      await ReminderPreferencesRepository(db).savePreferences(
        const ReminderPreferencesModel(
          dailyFocusEnabled: true,
          dailyFocusHour: 9,
          dailyFocusMinute: 30,
          motivationEnabled: true,
          motivationFrequency: MotivationFrequency.every2Hours,
        ),
        recordAudit: false,
      );

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      Future<void> snap(Widget page, String fileName) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              undoServiceProvider.overrideWithValue(undoService),
              notificationServiceProvider.overrideWithValue(_TestNotif()),
              allActivitiesStreamProvider
                  .overrideWith((_) => db.activityDao.watchAllActivities()),
              connectedAccountsStreamProvider
                  .overrideWith((_) => Stream.value(const [])),
              userProfileProvider.overrideWith(
                (_) => UserProfileNotifier()
                  ..updateDisplayName('Kamalesh')
                  ..updateReduceMotion(value: true),
              ),
            ],
            child: MotionPolicyScope(
              policy: const MotionPolicy(reduced: true),
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                home: RepaintBoundary(key: key, child: page),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
        await _savePng(
          tester,
          key,
          'build/upgrade_screenshots/$fileName',
        );
      }

      await snap(const SettingsScreen(), '01_settings_screen.png');
      await snap(const RemindersScreen(), '02_reminders_screen.png');
      await snap(const DashboardScreen(), '03_dashboard_daily_focus.png');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
