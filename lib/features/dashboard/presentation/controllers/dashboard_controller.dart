import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks calculation executions to prove cache validity.
class DashboardRebuildTracker {
  static int calculationCount = 0;

  static void reset() {
    calculationCount = 0;
  }
}

final dashboardStatsProvider = Provider<StreakStats>((ref) {
  final activitiesAsync = ref.watch(allActivitiesStreamProvider);
  final platformFilter = ref.watch(platformFilterProvider);
  final accounts = ref.watch(connectedAccountsStreamProvider).valueOrNull ?? [];

  // Find platform-reported headline totals
  int? headlineTotal;
  int? headlineEasy;
  int? headlineMedium;
  int? headlineHard;
  int? platformStreak;

  for (final acc in accounts) {
    if (platformFilter == 'all' ||
        platformFilter.toLowerCase() == acc.platform.toLowerCase()) {
      if (acc.platformTotalSolved != null && acc.platformTotalSolved! > 0) {
        headlineTotal = (headlineTotal ?? 0) + acc.platformTotalSolved!;
        headlineEasy = (headlineEasy ?? 0) + (acc.platformEasyCount ?? 0);
        headlineMedium = (headlineMedium ?? 0) + (acc.platformMediumCount ?? 0);
        headlineHard = (headlineHard ?? 0) + (acc.platformHardCount ?? 0);
        if (acc.platformStreak != null &&
            (platformStreak == null || acc.platformStreak! > platformStreak)) {
          platformStreak = acc.platformStreak;
        }
      }
    }
  }

  return activitiesAsync.maybeWhen(
    data: (allList) {
      DashboardRebuildTracker.calculationCount++;
      if (allList.isEmpty) {
        final emptyStreak = StreakCalculator.calculateStreak(dates: const []);
        if (headlineTotal != null && headlineTotal > 0) {
          return StreakStats(
            currentStreak: emptyStreak.currentStreak,
            bestStreak: emptyStreak.bestStreak,
            solvedToday: emptyStreak.solvedToday,
            solvedThisWeek: 0,
            totalSolved: 0,
            totalMinutes: 0,
            easyCount: 0,
            mediumCount: 0,
            hardCount: 0,
            datesWithSolves: const {},
            headlineTotalSolved: headlineTotal,
            headlineEasyCount: headlineEasy,
            headlineMediumCount: headlineMedium,
            headlineHardCount: headlineHard,
            platformStreak: platformStreak,
          );
        }
        return StreakStats.empty;
      }

      final list = platformFilter == 'all'
          ? allList
          : allList.where((a) {
              final src = a.source.toLowerCase();
              final plat = a.platform.toLowerCase();
              final filter = platformFilter.toLowerCase();
              if (filter == 'manual') {
                return src == 'manual';
              }
              return src == filter || plat == filter;
            }).toList();

      if (list.isEmpty) {
        final emptyStreak = StreakCalculator.calculateStreak(dates: const []);
        if (headlineTotal != null && headlineTotal > 0) {
          return StreakStats(
            currentStreak: emptyStreak.currentStreak,
            bestStreak: emptyStreak.bestStreak,
            solvedToday: emptyStreak.solvedToday,
            solvedThisWeek: 0,
            totalSolved: 0,
            totalMinutes: 0,
            easyCount: 0,
            mediumCount: 0,
            hardCount: 0,
            datesWithSolves: const {},
            headlineTotalSolved: headlineTotal,
            headlineEasyCount: headlineEasy,
            headlineMediumCount: headlineMedium,
            headlineHardCount: headlineHard,
            platformStreak: platformStreak,
          );
        }
        return StreakStats.empty;
      }

      final completionDates = list.map((a) => a.completionDate).toList();
      final streakRes =
          StreakCalculator.calculateStreak(dates: completionDates);
      final thisWeekCount =
          StreakCalculator.countSolvedThisWeek(dates: completionDates);
      final weekDays =
          StreakCalculator.computeWeekDaySolves(dates: completionDates);

      var totalMinutes = 0;
      var easyCount = 0;
      var mediumCount = 0;
      var hardCount = 0;
      final datesSet = <String>{};

      for (final a in list) {
        totalMinutes += a.timeSpentMinutes ?? 0;
        datesSet.add(StreakCalculator.toIsoDate(a.completionDate));

        final diff = a.difficulty.toLowerCase();
        if (diff.contains('easy')) {
          easyCount++;
        } else if (diff.contains('medium')) {
          mediumCount++;
        } else if (diff.contains('hard')) {
          hardCount++;
        }
      }

      return StreakStats(
        currentStreak: streakRes.currentStreak,
        bestStreak: streakRes.bestStreak,
        solvedToday: streakRes.solvedToday,
        solvedThisWeek: thisWeekCount,
        totalSolved: list.length,
        totalMinutes: totalMinutes,
        easyCount: easyCount,
        mediumCount: mediumCount,
        hardCount: hardCount,
        datesWithSolves: datesSet,
        weekDaySolves: weekDays,
        headlineTotalSolved:
            headlineTotal != null && headlineTotal > list.length
                ? headlineTotal
                : null,
        headlineEasyCount: headlineEasy != null && headlineEasy > easyCount
            ? headlineEasy
            : null,
        headlineMediumCount:
            headlineMedium != null && headlineMedium > mediumCount
                ? headlineMedium
                : null,
        headlineHardCount: headlineHard != null && headlineHard > hardCount
            ? headlineHard
            : null,
        platformStreak: platformStreak,
      );
    },
    orElse: () => StreakStats.empty,
  );
});
