import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/cloud_sync_service.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/dashboard/presentation/dashboard_screen.dart';
import 'package:codeorbit/features/history/presentation/history_screen.dart';
import 'package:codeorbit/features/insights/presentation/insights_screen.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';
import 'package:codeorbit/features/settings/presentation/controllers/settings_controller.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopNotificationService extends NotificationService {
  @override
  Future<void> cancelAll() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Step 1: Clean Start & Zero Fake Data', () {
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

    test('fresh database has zero rows across user tables', () async {
      expect(await db.activityDao.getAllActivities(), isEmpty);
      expect(await db.connectedAccountDao.getAllAccounts(), isEmpty);
      expect(await db.select(db.userTemplates).get(), isEmpty);
      expect(await db.select(db.repoSettings).get(), isEmpty);
    });

    test(
        'migration from v4 to v5 removes only seeded is_default templates and keeps user/synced rows',
        () async {
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'manual_1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          source: const Value('manual'),
          completionDate: DateTime.now(),
        ),
      );
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'synced_1',
          title: '3Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Medium',
          source: const Value('synced'),
          completionDate: DateTime.now(),
        ),
      );
      await db.studyWorkspaceDao.upsertTemplate(
        UserTemplatesCompanion(
          id: const Value('seed_1'),
          topic: const Value('Binary Search'),
          language: const Value('python'),
          templateName: const Value('Standard Binary Search'),
          code: const Value('def bs(): pass'),
          isDefault: const Value(true),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await db.studyWorkspaceDao.upsertTemplate(
        UserTemplatesCompanion(
          id: const Value('user_1'),
          topic: const Value('Graph'),
          language: const Value('python'),
          templateName: const Value('My BFS'),
          code: const Value('def bfs(): pass'),
          isDefault: const Value(false),
          updatedAt: Value(DateTime.now()),
        ),
      );

      await db.migration.onUpgrade(db.createMigrator(), 4, 5);

      final remainingTemplates = await db.select(db.userTemplates).get();
      expect(remainingTemplates.map((t) => t.id).toList(), ['user_1']);
      final remainingActivities = await db.activityDao.getAllActivities();
      expect(remainingActivities.map((a) => a.id).toSet(),
          {'manual_1', 'synced_1'});
    });

    test('cloud sync service never fabricates Secondary Tablet or Web Preview',
        () async {
      SharedPreferences.setMockInitialValues({
        'cloud_sync_signed_in': true,
        'cloud_sync_email': 'user@example.com',
        'cloud_sync_devices': [
          'This Device (Android)',
          'Code Orbit Secondary (Tablet)',
          'Code Orbit Web Preview',
        ],
      });

      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          undoServiceProvider.overrideWithValue(undoService),
        ],
      );
      addTearDown(container.dispose);

      // Trigger provider creation so async _loadFromPrefs runs
      container.read(cloudSyncProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final state = container.read(cloudSyncProvider);
      expect(state.connectedDevices, ['This Device (Android)']);
      expect(state.connectedDevices,
          isNot(contains('Code Orbit Secondary (Tablet)')));
      expect(state.connectedDevices, isNot(contains('Code Orbit Web Preview')));
    });

    test('clearAllData returns database and preferences to clean zero state',
        () async {
      SharedPreferences.setMockInitialValues({
        'stardust_spent_amount': 120,
        'user_display_name': 'Alex',
        'cloud_sync_signed_in': true,
      });

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'a1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime.now(),
        ),
      );
      await db.studyWorkspaceDao.upsertTemplate(
        UserTemplatesCompanion(
          id: const Value('t1'),
          topic: const Value('Array'),
          language: const Value('python'),
          templateName: const Value('Custom'),
          code: const Value('pass'),
          isDefault: const Value(false),
          updatedAt: Value(DateTime.now()),
        ),
      );

      final repo = SettingsRepository(db, _NoopNotificationService());
      await repo.clearAllData();

      expect(await db.activityDao.getAllActivities(), isEmpty);
      expect(await db.connectedAccountDao.getAllAccounts(), isEmpty);
      expect(await db.select(db.userTemplates).get(), isEmpty);
      expect(await db.select(db.repoSettings).get(), isEmpty);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('stardust_spent_amount'), isNull);
      expect(prefs.getString('user_display_name'), isNull);
      expect(prefs.getBool('cloud_sync_signed_in'), isNull);
    });

    testWidgets(
        'new user sees 0 solved, 0 streak on Dashboard, friendly empty History, empty Insights and 0 active days',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          undoServiceProvider.overrideWithValue(undoService),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(rewardsProvider).unlockedTitleIds, isEmpty);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('0 solved'), findsOneWidget);
      expect(find.text('0 streak'), findsOneWidget);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const HistoryScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('No solves yet. Add your first problem'),
        findsOneWidget,
      );
      expect(find.text('Log a Problem'), findsOneWidget);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const InsightsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('No Practice Stats Yet'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
