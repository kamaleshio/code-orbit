import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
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

  return activitiesAsync.maybeWhen(
    data: (list) {
      DashboardRebuildTracker.calculationCount++;
      if (list.isEmpty) return StreakStats.empty;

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
      );
    },
    orElse: () => StreakStats.empty,
  );
});
