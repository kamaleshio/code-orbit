import 'dart:convert';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/cloud_sync_service.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/settings/presentation/settings_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  group('CloudSyncService (WP10)', () {
    test('signInOrCreate validates email and registers cloud session',
        () async {
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          undoServiceProvider.overrideWithValue(undoService),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(cloudSyncProvider.notifier);

      // Invalid email fails
      final invalidRes = await notifier.signInOrCreate('not-an-email');
      expect(invalidRes, false);
      expect(container.read(cloudSyncProvider).isSignedIn, false);

      // Valid email succeeds
      final validRes = await notifier.signInOrCreate('coder@codeorbit.app');
      expect(validRes, true);

      final state = container.read(cloudSyncProvider);
      expect(state.isSignedIn, true);
      expect(state.email, 'coder@codeorbit.app');
      expect(state.lastSyncedAt, isNotNull);
      expect(state.connectedDevices, ['This Device (Android)']);

      // Sign out
      await notifier.signOut();
      expect(container.read(cloudSyncProvider).isSignedIn, false);
    });

    test('syncNow runs sync cycle and respects tombstones', () async {
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          undoServiceProvider.overrideWithValue(undoService),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(cloudSyncProvider.notifier);
      await notifier.signInOrCreate('sync@codeorbit.app');

      // Insert an active activity
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'cloud_act_1',
          title: '3Sum',
          platform: 'LeetCode',
          topic: 'Two Pointers',
          difficulty: 'Medium',
          completionDate: DateTime.now(),
          externalId: const Value('3sum'),
        ),
      );

      // Insert another activity and then soft-delete it
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'cloud_act_2',
          title: 'Deleted Problem',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime.now(),
          externalId: const Value('deleted-problem'),
        ),
      );
      final toDelete = (await db.activityDao.getActivityById('cloud_act_2'))!;
      await undoService.softDeleteActivity(toDelete);

      // Run syncNow
      final syncResult = await notifier.syncNow();
      expect(syncResult.success, true);
      // Only the 1 non-tombstoned activity is counted
      expect(syncResult.syncedCount, 1);
    });
  });

  group('ExportService JSON & CSV (WP7 & WP10)', () {
    test('generateJsonString includes all metadata and zero secrets', () {
      final activity = ActivityEntry(
        id: 'export_1',
        title: 'Trapping Rain Water',
        platform: 'LeetCode',
        topic: 'Two Pointers',
        difficulty: 'Hard',
        completionDate: DateTime(2026, 11, 22),
        problemUrl: 'https://leetcode.com/problems/trapping-rain-water/',
        notes: 'Monotonic stack or two pointer approach',
        timeSpentMinutes: 45,
        source: 'manual',
        externalId: 'trapping-rain-water',
        slug: 'trapping-rain-water',
        language: 'dart',
        runtimeMs: 12,
        tags: 'Two Pointers, Stack',
        solutionCode: 'class Solution {}',
        createdAt: DateTime(2026, 11, 22),
        githubSyncState: 'none',
      );

      final jsonStr = ExportService.generateJsonString([activity]);
      final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;

      expect(parsed['totalCount'], 1);
      final list = parsed['activities'] as List<dynamic>;
      expect(list.length, 1);
      final item = list.first as Map<String, dynamic>;
      expect(item['title'], 'Trapping Rain Water');
      expect(item['difficulty'], 'Hard');
      expect(item['solutionCode'], 'class Solution {}');

      // Verify no secrets or internal tokens are present
      expect(jsonStr.contains('token'), false);
      expect(jsonStr.contains('cookie'), false);
      expect(jsonStr.contains('LEETCODE_SESSION'), false);
    });

    test('generateCsvString correctly escapes commas and quotes', () {
      final rows = [
        {
          'id': '1',
          'title': 'Problem, with comma',
          'platform': 'LeetCode',
          'topic': 'String',
          'difficulty': 'Easy',
          'completionDate': '2026-11-22',
          'problemUrl': 'https://example.com',
          'timeSpent': '30',
          'notes': 'Notes with "quotes" inside',
        }
      ];

      final csvStr = ExportService.generateCsvString(rows);
      expect(csvStr.contains('"Problem, with comma"'), true);
      expect(csvStr.contains('"Notes with ""quotes"" inside"'), true);
    });

    test(
        'importActivitiesFromJson imports valid, skips duplicates and tombstones',
        () async {
      // 1. Tombstone a problem in advance
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'temp_del',
          title: 'Tombstoned Problem',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime.now(),
          externalId: const Value('tombstoned-slug'),
          slug: const Value('tombstoned-slug'),
        ),
      );
      final toTombstone = (await db.activityDao.getActivityById('temp_del'))!;
      await undoService.softDeleteActivity(toTombstone);

      // 2. Pre-insert an existing problem
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'existing_1',
          title: 'Existing Problem',
          platform: 'LeetCode',
          topic: 'Math',
          difficulty: 'Easy',
          completionDate: DateTime.now(),
          externalId: const Value('existing-slug'),
          slug: const Value('existing-slug'),
        ),
      );

      // 3. Prepare JSON with 3 items: 1 new, 1 duplicate, 1 tombstoned
      final backupJson = jsonEncode({
        'version': '1.0',
        'activities': [
          {
            'id': 'new_1',
            'title': 'Brand New Problem',
            'platform': 'LeetCode',
            'topic': 'Graph',
            'difficulty': 'Medium',
            'completionDate': '2026-11-23T10:00:00Z',
            'externalId': 'brand-new-problem',
            'slug': 'brand-new-problem',
          },
          {
            'id': 'existing_1',
            'title': 'Existing Problem',
            'platform': 'LeetCode',
            'topic': 'Math',
            'difficulty': 'Easy',
            'completionDate': '2026-11-23T10:00:00Z',
            'externalId': 'existing-slug',
            'slug': 'existing-slug',
          },
          {
            'id': 'tomb_1',
            'title': 'Tombstoned Problem',
            'platform': 'LeetCode',
            'topic': 'Array',
            'difficulty': 'Easy',
            'completionDate': '2026-11-23T10:00:00Z',
            'externalId': 'tombstoned-slug',
            'slug': 'tombstoned-slug',
          },
        ]
      });

      final result = await ExportService.importActivitiesFromJson(
        backupJson,
        db: db,
        undoService: undoService,
      );

      expect(result.imported, 1);
      expect(result.skipped, 2); // 1 duplicate + 1 tombstoned

      final newProblem = await (db.select(db.activities)
            ..where((t) => t.slug.equals('brand-new-problem')))
          .getSingleOrNull();
      expect(newProblem, isNotNull);
      expect(newProblem!.title, 'Brand New Problem');
    });
  });

  group('Settings Screen Cloud & Sync UI (WP10)', () {
    testWidgets('SettingsScreen renders Cloud Account and Push to GitHub rows',
        (tester) async {
      tester.view.physicalSize = const Size(412, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
            allActivitiesStreamProvider.overrideWith((ref) => Stream.value([])),
            filteredActivitiesStreamProvider
                .overrideWith((ref) => Stream.value([])),
            connectedAccountsStreamProvider
                .overrideWith((ref) => Stream.value([])),
          ],
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Cloud Account (Optional)'), findsOneWidget);
      expect(find.text('Sign In or Create Account'), findsOneWidget);
      expect(find.text('Push All to GitHub'), findsOneWidget);
      expect(find.text('Export Practice History'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
  });
}
