import 'dart:convert';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/onboarding/presentation/onboarding_screen.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:codeorbit/features/rewards/presentation/collection_screen.dart';
import 'package:codeorbit/features/settings/presentation/recently_deleted_screen.dart';
import 'package:codeorbit/features/settings/presentation/reminders_screen.dart';
import 'package:codeorbit/features/settings/presentation/settings_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class _StubNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<String> refreshLocalTimezone() async => 'UTC';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  group(
      'Phase 6 Pre-Launch: Responsive Matrix (320px, 360px, 412px @ 1.3x Text Scale)',
      () {
    const widths = [320.0, 360.0, 412.0];
    const textScale = 1.3;

    for (final width in widths) {
      testWidgets(
          'OnboardingScreen renders at ${width}px @ 1.3x scale without overflow',
          (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
                child: OnboardingScreen(),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Welcome to Code Orbit'), findsOneWidget);
        expect(find.text('Get Started'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      });

      testWidgets(
          'RecentlyDeletedScreen renders at ${width}px @ 1.3x scale without overflow',
          (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              undoServiceProvider.overrideWithValue(undoService),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
                child: RecentlyDeletedScreen(),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Recently Deleted'), findsOneWidget);
        expect(find.text('Trash is Empty'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      });

      testWidgets(
          'RemindersScreen renders at ${width}px @ 1.3x scale without overflow',
          (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              notificationServiceProvider
                  .overrideWithValue(_StubNotificationService()),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
                child: RemindersScreen(),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Reminders & Daily Focus'), findsOneWidget);
        expect(find.text('Daily Focus Reminder'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      });

      testWidgets(
          'CollectionScreen renders at ${width}px @ 1.3x scale without overflow',
          (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              allActivitiesStreamProvider
                  .overrideWith((ref) => Stream.value([])),
              undoServiceProvider.overrideWithValue(undoService),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
                child: CollectionScreen(),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Stellar Collection'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      });

      testWidgets(
          'SettingsScreen renders at ${width}px @ 1.3x scale without overflow',
          (tester) async {
        tester.view.physicalSize = Size(width, 3600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              undoServiceProvider.overrideWithValue(undoService),
              allActivitiesStreamProvider
                  .overrideWith((ref) => Stream.value([])),
              filteredActivitiesStreamProvider
                  .overrideWith((ref) => Stream.value([])),
              connectedAccountsStreamProvider
                  .overrideWith((ref) => Stream.value([])),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
                child: SettingsScreen(),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Preferences'), findsOneWidget);
        expect(find.text('Reminders & Daily Focus'), findsOneWidget);
        expect(find.text('Data & privacy'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      });
    }
  });

  group('Phase 6 Pre-Launch: Security, Zero-PII, & Privacy Audits (WP14)', () {
    test(
        'Database tables activities and tombstones do not store credentials or tokens',
        () async {
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'sec-act-1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 24),
          problemUrl: const Value('https://leetcode.com/problems/two-sum/'),
          notes: const Value('Hash map solution'),
          externalId: const Value('two-sum'),
          slug: const Value('two-sum'),
          solutionCode: const Value('def twoSum(nums, target): pass'),
        ),
      );

      final row = (await db.activityDao.getActivityById('sec-act-1'))!;
      final map = row.toJson();

      // Ensure no auth tokens or credentials keys exist in database columns
      expect(map.containsKey('token'), isFalse);
      expect(map.containsKey('password'), isFalse);
      expect(map.containsKey('cookie'), isFalse);
      expect(map.containsKey('session'), isFalse);
      expect(map.containsKey('secret'), isFalse);
    });

    test('Full JSON export contains zero secrets or credential fields', () {
      final activity = ActivityEntry(
        id: 'export-test-1',
        platform: 'LeetCode',
        topic: 'Two Pointers',
        difficulty: 'Medium',
        slug: '3sum',
        tags: 'Array,Two Pointers',
        solutionCode: 'class Solution: pass',
        runtimeMs: 120,
        notes: 'Two pointers after sorting',
        githubSyncState: 'synced',
        githubPath: 'LeetCode/0015-3sum/solution.py',
        completionDate: DateTime(2026, 11, 24),
        createdAt: DateTime(2026, 11, 24),
        title: '3Sum',
        source: 'manual',
      );

      final jsonStr = ExportService.generateJsonString([activity]);
      expect(jsonStr.contains('token'), isFalse);
      expect(jsonStr.contains('password'), isFalse);
      expect(jsonStr.contains('cookie'), isFalse);
      expect(jsonStr.contains('secret'), isFalse);

      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(decoded['version'], '1.0');
      expect(decoded['activities'], hasLength(1));
    });

    test('SecureStore cleanly deletes all tokens on account wipe', () async {
      final mockStorage = MockFlutterSecureStorage();
      final store = SecureStore(storage: mockStorage);

      when(mockStorage.deleteAll).thenAnswer((_) async {});
      when(() => mockStorage.delete(key: any(named: 'key')))
          .thenAnswer((_) async {});

      await store.deleteGitHubToken();
      await store.deleteAllCredentials();

      verify(() => mockStorage.delete(key: 'auth_github_token')).called(1);
      verify(mockStorage.deleteAll).called(1);
    });
  });

  group(
      'Phase 6 Pre-Launch: Local-First Offline Guarantees (WP10 & Standing Rules)',
      () {
    test(
        'Stardust rules and constellation calculations operate offline without network',
        () {
      // Offline calculation tests
      expect(StardustRules.easyProblem, 10);
      expect(StardustRules.mediumProblem, 25);
      expect(StardustRules.hardProblem, 50);
      expect(StardustRules.streakBonus(5), 25);
      expect(StardustRules.weeklyGoalBonus, 50);

      final arrayConstellation = RewardsCatalog.constellations.firstWhere(
        (c) => c.topicKey == 'Array',
      );
      expect(arrayConstellation.currentTier(0), isNull);
      expect(arrayConstellation.nextTier(4), ConstellationTier.novice);
      expect(arrayConstellation.problemsUntilNextTier(4), 1);
    });
  });
}
