import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:codeorbit/features/rewards/presentation/collection_screen.dart';
import 'package:codeorbit/features/rewards/presentation/success_moment_sheet.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';
import 'package:codeorbit/features/settings/presentation/recently_deleted_screen.dart';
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

  group('UndoService & Tombstones (WP4)', () {
    test('softDeleteActivity removes activity and creates tombstone', () async {
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'act_101',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 20, 10, 30),
          problemUrl: const Value('https://leetcode.com/problems/two-sum/'),
          notes: const Value('Classic hash map approach'),
          timeSpentMinutes: const Value(15),
          externalId: const Value('two-sum'),
        ),
      );

      final entry = (await db.activityDao.getActivityById('act_101'))!;

      final softDeleted = await undoService.softDeleteActivity(entry);
      expect(softDeleted.entityType, 'activity');
      expect(softDeleted.title, 'Two Sum');

      final all = await db.activityDao.getAllActivities();
      expect(all.isEmpty, true);

      final recentlyDeleted = await undoService.getRecentlyDeleted();
      expect(recentlyDeleted.length, 1);
      expect(recentlyDeleted.first.id, softDeleted.id);
      expect(recentlyDeleted.first.daysRemaining, 30);

      final isTombstoned =
          await undoService.isTombstoned('LeetCode', 'two-sum');
      expect(isTombstoned, true);

      final restored = await undoService.restore(softDeleted.id);
      expect(restored, true);

      final restoredList = await db.activityDao.getAllActivities();
      expect(restoredList.length, 1);
      expect(restoredList.first.id, 'act_101');
      expect(restoredList.first.title, 'Two Sum');

      final isTombstonedAfter =
          await undoService.isTombstoned('LeetCode', 'two-sum');
      expect(isTombstonedAfter, false);
    });

    test('permanentDelete purges entity forever and retains tombstone',
        () async {
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'act_102',
          title: 'Add Two Numbers',
          platform: 'LeetCode',
          topic: 'Linked List',
          difficulty: 'Medium',
          completionDate: DateTime(2026, 11, 21),
          externalId: const Value('add-two-numbers'),
        ),
      );

      final entry = (await db.activityDao.getActivityById('act_102'))!;
      final entity = await undoService.softDeleteActivity(entry);
      await undoService.permanentDelete(entity.id);

      final recentlyDeleted = await undoService.getRecentlyDeleted();
      expect(recentlyDeleted.isEmpty, true);

      final isTombstoned =
          await undoService.isTombstoned('LeetCode', 'add-two-numbers');
      expect(isTombstoned, true);
    });

    test('emptyTrash clears all soft-deleted entities', () async {
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'act_1',
          title: 'Problem 1',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime.now(),
        ),
      );
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'act_2',
          title: 'Problem 2',
          platform: 'LeetCode',
          topic: 'String',
          difficulty: 'Easy',
          completionDate: DateTime.now(),
        ),
      );

      final entry1 = (await db.activityDao.getActivityById('act_1'))!;
      final entry2 = (await db.activityDao.getActivityById('act_2'))!;

      await undoService.softDeleteActivity(entry1);
      await undoService.softDeleteActivity(entry2);

      var list = await undoService.getRecentlyDeleted();
      expect(list.length, 2);

      await undoService.emptyTrash();
      list = await undoService.getRecentlyDeleted();
      expect(list.isEmpty, true);
    });
  });

  group('Rewards & Stardust Formulas (WP5)', () {
    test('Stardust formulas calculate correctly', () {
      expect(StardustRules.easyProblem, 10);
      expect(StardustRules.mediumProblem, 25);
      expect(StardustRules.hardProblem, 50);
      expect(StardustRules.dailyFirstSolveBonus, 15);
      expect(StardustRules.weeklyGoalBonus, 50);

      expect(StardustRules.streakBonus(0), 0);
      expect(StardustRules.streakBonus(1), 5);
      expect(StardustRules.streakBonus(7), 35);
      expect(StardustRules.streakBonus(10), 50);
      expect(StardustRules.streakBonus(20), 50);
    });

    test('TopicConstellation calculates tiers and remaining accurately', () {
      final constellation = RewardsCatalog.constellations.firstWhere(
        (c) => c.topicKey == 'Array',
      );

      expect(constellation.currentTier(0), null);
      expect(constellation.currentTier(4), null);
      expect(constellation.nextTier(4), ConstellationTier.novice);
      expect(constellation.problemsUntilNextTier(4), 1);

      expect(constellation.currentTier(5), ConstellationTier.novice);
      expect(constellation.problemsUntilNextTier(5), 5);

      expect(constellation.currentTier(10), ConstellationTier.apprentice);
      expect(constellation.currentTier(22), ConstellationTier.apprentice);
      expect(constellation.problemsUntilNextTier(22), 3);

      expect(constellation.currentTier(25), ConstellationTier.adept);
      expect(constellation.problemsUntilNextTier(25), 25);

      expect(constellation.currentTier(50), ConstellationTier.master);
      expect(constellation.problemsUntilNextTier(50), 0);
    });

    test('Companions unlock criteria evaluate correctly', () {
      final fox =
          RewardsCatalog.companions.firstWhere((c) => c.id == 'companion_fox');
      final owl =
          RewardsCatalog.companions.firstWhere((c) => c.id == 'companion_owl');
      final dragon = RewardsCatalog.companions
          .firstWhere((c) => c.id == 'companion_dragon');

      expect(
        fox.checkUnlocked(
          totalSolved: 20,
          bestStreak: 3,
          topicCounts: {'Array': 8},
          hasPerfectWeek: false,
        ),
        false,
      );

      expect(
        fox.checkUnlocked(
          totalSolved: 25,
          bestStreak: 5,
          topicCounts: {'Array': 9},
          hasPerfectWeek: false,
        ),
        true,
      );

      expect(
        owl.checkUnlocked(
          totalSolved: 25,
          bestStreak: 5,
          topicCounts: {'Array': 10},
          hasPerfectWeek: false,
        ),
        true,
      );

      expect(
        dragon.checkUnlocked(
          totalSolved: 99,
          bestStreak: 10,
          topicCounts: {'Array': 50},
          hasPerfectWeek: true,
        ),
        false,
      );
      expect(
        dragon.checkUnlocked(
          totalSolved: 100,
          bestStreak: 10,
          topicCounts: {'Array': 50},
          hasPerfectWeek: true,
        ),
        true,
      );
    });

    test('Cosmetic Shop purchase and equip deduction works', () async {
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(rewardsProvider.notifier);

      expect(container.read(rewardsProvider).isSkinUnlocked('classic_orbit'),
          true);
      expect(
          container.read(rewardsProvider).isSkinUnlocked('solar_gold'), false);

      final solarGold =
          RewardsCatalog.ringSkins.firstWhere((s) => s.id == 'solar_gold');
      final purchasedWithoutFunds = await notifier.purchaseSkin(solarGold);
      expect(purchasedWithoutFunds, false);

      await notifier.equipSkin('classic_orbit');
      expect(container.read(rewardsProvider).equippedSkinId, 'classic_orbit');
    });

    test(
        'Next Milestone subtracts CURRENT streak from next locked threshold using StreakCalculator',
        () {
      // Historical 7-day best streak (unlocks 3d and 7d tiers), but current streak is 0 (gap since Nov 17).
      expect(
        RewardsNotifier.computeNextMilestoneSummary(
          solveDates: [
            for (int d = 11; d <= 17; d++) DateTime(2026, 11, d, 10, 0),
          ],
          now: DateTime(2026, 11, 28, 12, 0),
        ),
        '14 days of streak to unlock Solar Cruiser',
      );

      // Historical 7-day best streak + active 2-day current streak -> needs 14 - 2 = 12 days.
      expect(
        RewardsNotifier.computeNextMilestoneSummary(
          solveDates: [
            for (int d = 11; d <= 17; d++) DateTime(2026, 11, d, 10, 0),
            DateTime(2026, 11, 27, 10, 0),
            DateTime(2026, 11, 28, 10, 0),
          ],
          now: DateTime(2026, 11, 28, 12, 0),
        ),
        '12 days of streak to unlock Solar Cruiser',
      );

      // Active 2-day streak with bestStreak == 2 -> needs 3 - 2 = 1 day for Scout Probe.
      expect(
        RewardsNotifier.computeNextMilestoneSummary(
          solveDates: [
            DateTime(2026, 11, 27, 10, 0),
            DateTime(2026, 11, 28, 10, 0),
          ],
          now: DateTime(2026, 11, 28, 12, 0),
        ),
        '1 day of streak to unlock Scout Probe',
      );
    });
  });

  group('Phase 4 Widget Tests', () {
    testWidgets('RecentlyDeletedScreen renders empty state when trash is clean',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
          ],
          child: const MaterialApp(
            home: RecentlyDeletedScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Recently Deleted'), findsOneWidget);
      expect(find.text('Trash is Empty'), findsOneWidget);
    });

    testWidgets(
        'RecentlyDeletedScreen shows visible Restore button and restores item under AppTheme.darkTheme',
        (tester) async {
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'restore_widget_1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 20),
          problemUrl: const Value('https://leetcode.com/problems/two-sum/'),
        ),
      );
      final inserted =
          (await db.activityDao.getActivityById('restore_widget_1'))!;
      await undoService.softDeleteActivity(inserted);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const RecentlyDeletedScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Two Sum'), findsOneWidget);
      expect(find.text('Delete Forever'), findsOneWidget);
      final restoreFinder = find.text('Restore');
      expect(restoreFinder, findsOneWidget);
      expect(tester.getSize(restoreFinder).width, greaterThan(0));
      expect(tester.takeException(), isNull);

      await tester.tap(restoreFinder);
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final restored = await db.activityDao.getActivityById('restore_widget_1');
      expect(restored?.title, 'Two Sum');
      expect(restored?.problemUrl, 'https://leetcode.com/problems/two-sum/');
      expect(find.text('Trash is Empty'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });

    testWidgets('CollectionScreen renders tabs and constellations',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            allActivitiesStreamProvider.overrideWith((ref) => Stream.value([])),
            undoServiceProvider.overrideWithValue(undoService),
          ],
          child: const MaterialApp(
            home: CollectionScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Stellar Collection'), findsOneWidget);
      expect(find.text('Constellations'), findsOneWidget);
      expect(find.text('Orbital Fleet'), findsOneWidget);
      expect(find.text('Companions'), findsOneWidget);
      expect(find.text('Titles'), findsOneWidget);
      expect(find.text('Cosmetic Shop'), findsOneWidget);

      expect(find.text('Algorithmic Star Map'), findsOneWidget);
      expect(find.textContaining('Array • The Great Matrix'), findsOneWidget);

      await tester.tap(find.byTooltip('Dismiss explainer'));
      await tester.pumpAndSettle();
      expect(find.text('Algorithmic Star Map'), findsNothing);

      await tester.tap(find.text('Orbital Fleet'));
      await tester.pumpAndSettle();
      expect(find.text('Orbital Streak Fleet'), findsOneWidget);

      await tester.tap(find.byTooltip('Dismiss explainer'));
      await tester.pumpAndSettle();
      expect(find.text('Orbital Streak Fleet'), findsNothing);

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getBool('collection_star_map_explainer_dismissed'),
        isTrue,
      );
      expect(
        prefs.getBool('collection_streak_fleet_explainer_dismissed'),
        isTrue,
      );

      // Clean up widget tree
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'SuccessMomentSheet displays celebration sequence and dismisses',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            allActivitiesStreamProvider.overrideWith((ref) => Stream.value([])),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SuccessMomentSheet(
                problemTitle: 'Two Sum',
                difficulty: 'Easy',
                topic: 'Array',
                newMilestoneTitle: 'Ascending Orbit',
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('Orbit Advance!'), findsOneWidget);
      expect(find.text('Two Sum'), findsOneWidget);
      expect(find.text('+10'), findsOneWidget);
      expect(find.text('Stardust'), findsOneWidget);
      expect(find.text('Array'), findsOneWidget);
      expect(find.text('Milestone Unlocked: Ascending Orbit!'), findsOneWidget);
      expect(find.text('Return to Orbit'), findsOneWidget);

      // Clean up widget tree
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'Constellation cards show lit vs unlit stars and progress bar at 320dp',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final now = DateTime.now().toUtc();
      for (var i = 0; i < 4; i++) {
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'array-$i',
            title: 'Array Problem ${i + 1}',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: now.subtract(Duration(hours: i)),
          ),
        );
      }
      final activities = await db.activityDao.getAllActivities();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            allActivitiesStreamProvider
                .overrideWith((ref) => Stream.value(activities)),
            undoServiceProvider.overrideWithValue(undoService),
          ],
          child: const MaterialApp(
            home: CollectionScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final arrayTotalStars = RewardsCatalog.constellations
          .firstWhere((c) => c.topicKey == 'Array')
          .coordinates
          .length;

      expect(find.text('1 / $arrayTotalStars stars lit'), findsOneWidget);
      expect(find.text('4 Solved'), findsOneWidget);
      expect(find.text('4 / 5 to Novice'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsWidgets);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
      expect(find.byIcon(Icons.star_outline_rounded), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
  });
}
