import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Stats Consistency Single Source of Truth', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());

      final now = DateTime(2026, 11, 28, 12, 0);
      await db.batch((batch) {
        batch.insertAll(db.activities, [
          ActivitiesCompanion.insert(
            id: 'a1',
            title: 'Two Sum',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            source: const Value('leetcode_api'),
            completionDate: now,
          ),
          ActivitiesCompanion.insert(
            id: 'a2',
            title: '3Sum',
            platform: 'LeetCode',
            topic: 'Two Pointers',
            difficulty: 'Medium',
            source: const Value('leetcode_api'),
            completionDate: now.subtract(const Duration(days: 1)),
          ),
          ActivitiesCompanion.insert(
            id: 'a3',
            title: 'Median of Two Sorted Arrays',
            platform: 'LeetCode',
            topic: 'Binary Search',
            difficulty: 'Hard',
            source: const Value('manual'),
            completionDate: now,
          ),
          ActivitiesCompanion.insert(
            id: 'a4',
            title: 'Watermelon',
            platform: 'Codeforces',
            topic: 'Math',
            difficulty: '800', // non-standard rating falls into Medium cleanly
            source: const Value('codeforces_api'),
            completionDate: now,
          ),
        ]);

        // Deliberately mismatched headline counts must not corrupt unified totals
        batch.insert(
          db.connectedAccounts,
          ConnectedAccountsCompanion.insert(
            id: 'acc_lc',
            platform: 'LeetCode',
            username: 'orbit_user',
            status: const Value('connected'),
            platformTotalSolved: const Value(62),
            platformEasyCount: const Value(52),
            platformMediumCount: const Value(10),
            platformHardCount: const Value(0),
            platformStreak: const Value(9),
          ),
        );
      });
    });

    tearDown(() async {
      await db.close();
    });

    test(
        'Dashboard, Breakdown, Insights, and Platform Distribution agree on Total == Easy + Medium + Hard',
        () async {
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      // Wait for single activities stream to emit
      final activities =
          await container.read(allActivitiesStreamProvider.future);
      expect(activities.length, 4);

      final dashStats = container.read(dashboardStatsProvider);
      final insightsStats = container.read(allStatsProvider);

      expect(dashStats.displayTotalSolved, 4);
      expect(
        dashStats.displayEasyCount +
            dashStats.displayMediumCount +
            dashStats.displayHardCount,
        dashStats.displayTotalSolved,
      );
      expect(dashStats.displayEasyCount, 1);
      expect(dashStats.displayMediumCount, 2);
      expect(dashStats.displayHardCount, 1);

      expect(insightsStats.totalSolved, dashStats.displayTotalSolved);
      final platformSum =
          insightsStats.platformCounts.values.fold<int>(0, (a, b) => a + b);
      expect(platformSum, insightsStats.totalSolved);
      expect(insightsStats.platformCounts['LeetCode'], 3);
      expect(insightsStats.platformCounts['Codeforces'], 1);

      // Filtered view also preserves Total == Easy + Medium + Hard
      container.read(platformFilterProvider.notifier).state = 'leetcode';
      final lcStats = container.read(dashboardStatsProvider);
      expect(lcStats.displayTotalSolved, 3);
      expect(
        lcStats.displayEasyCount +
            lcStats.displayMediumCount +
            lcStats.displayHardCount,
        3,
      );
    });

    test('ActivityDao single SQL query matches Easy + Medium + Hard == Total',
        () async {
      final summary = await db.activityDao.getActivityStatsSummary();
      final platforms = await db.activityDao.getPlatformDistribution();
      final platformTotal = platforms.values.fold<int>(0, (a, b) => a + b);

      expect(summary.totalCount, 4);
      expect(summary.easyCount + summary.mediumCount + summary.hardCount,
          summary.totalCount);
      expect(platformTotal, summary.totalCount);
    });

    test(
        'Shared milestone list is [3, 7, 14, 30, 60, 100] and shared streak guarantees best >= current',
        () {
      expect(
        StreakFleetTier.sharedMilestones.map((t) => t.requiredStreak).toList(),
        [3, 7, 14, 30, 60, 100],
      );
      expect(
        StreakFleetTier.insightsMilestones,
        StreakFleetTier.sharedMilestones,
      );
      expect(
        StreakFleetTier.milestoneDays,
        {3, 7, 14, 30, 60, 100},
      );

      final today = DateTime(2026, 11, 29, 12, 0);
      final current = StreakCalculator.currentStreak(
        dates: [
          today.subtract(const Duration(days: 3)),
          today.subtract(const Duration(days: 4)),
          today.subtract(const Duration(days: 5)),
        ],
        now: today,
      );
      final best = StreakCalculator.bestStreak(
        dates: [
          today.subtract(const Duration(days: 3)),
          today.subtract(const Duration(days: 4)),
          today.subtract(const Duration(days: 5)),
        ],
        now: today,
      );
      expect(current, 0);
      expect(best, 3);
      expect(best >= current, isTrue);
    });
  });
}
