import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks calculation executions to prove cache validity.
class DashboardRebuildTracker {
  static int calculationCount = 0;

  static void reset() {
    calculationCount = 0;
  }
}

/// Computes all dashboard & insights statistics from canonical unique problems
/// so Total Solved == Easy + Medium + Hard == sum(platformCounts) everywhere
/// and duplicate rows never inflate unique solved totals.
StreakStats computeStatsFromActivities(
  List<ActivityEntry> list, {
  DateTime? now,
}) {
  if (list.isEmpty) {
    return StreakStats.empty;
  }

  // Deduplicate by canonical problem identity so duplicate historical rows or
  // multi-submission mocks never inflate unique solved totals.
  final uniqueByKey = <String, ActivityEntry>{};
  for (final a in list) {
    final key = CanonicalProblemIdentity.computeKeyForEntry(a);
    final prev = uniqueByKey[key];
    if (prev == null) {
      uniqueByKey[key] = a;
    } else {
      final prevHasCode =
          prev.solutionCode != null && prev.solutionCode!.trim().isNotEmpty;
      final nextHasCode =
          a.solutionCode != null && a.solutionCode!.trim().isNotEmpty;
      if (nextHasCode && !prevHasCode) {
        uniqueByKey[key] = a;
      }
    }
  }
  final uniqueProblems = uniqueByKey.values.toList();

  final knownDates = <DateTime>[];
  for (final a in list) {
    final dt = StreakCalculator.effectiveSolveDate(
      solvedAt: a.solvedAt,
      completionDate: a.completionDate,
    );
    if (dt != null) {
      knownDates.add(dt);
    }
  }
  final streakRes =
      StreakCalculator.calculateStreak(dates: knownDates, now: now);
  final thisWeekCount =
      StreakCalculator.countSolvedThisWeek(dates: knownDates, now: now);
  final weekDays =
      StreakCalculator.computeWeekDaySolves(dates: knownDates, now: now);

  var totalMinutes = 0;
  var easyCount = 0;
  var mediumCount = 0;
  var hardCount = 0;
  final datesSet = <String>{};
  final platformCounts = <String, int>{};
  final topicCounts = <String, int>{};

  for (final a in uniqueProblems) {
    totalMinutes += a.timeSpentMinutes ?? 0;
    final knownDt = StreakCalculator.effectiveSolveDate(
      solvedAt: a.solvedAt,
      completionDate: a.completionDate,
    );
    if (knownDt != null) {
      datesSet.add(StreakCalculator.toIsoDate(knownDt));
    }
    final displayPlatform =
        CanonicalProblemIdentity.displayPlatformName(a.platform);
    platformCounts[displayPlatform] =
        (platformCounts[displayPlatform] ?? 0) + 1;
    topicCounts[a.topic] = (topicCounts[a.topic] ?? 0) + 1;

    final diff = a.difficulty.toLowerCase();
    if (diff.contains('easy')) {
      easyCount++;
    } else if (diff.contains('hard')) {
      hardCount++;
    } else {
      mediumCount++;
    }
  }

  return StreakStats(
    currentStreak: streakRes.currentStreak,
    bestStreak: streakRes.bestStreak,
    solvedToday: streakRes.solvedToday,
    solvedThisWeek: thisWeekCount,
    totalSolved: easyCount + mediumCount + hardCount,
    totalMinutes: totalMinutes,
    easyCount: easyCount,
    mediumCount: mediumCount,
    hardCount: hardCount,
    datesWithSolves: datesSet,
    totalActiveDays: streakRes.totalActiveDays,
    weekDaySolves: weekDays,
    platformCounts: platformCounts,
    topicCounts: topicCounts,
  );
}

final allStatsProvider = Provider<StreakStats>((ref) {
  final activitiesAsync = ref.watch(allActivitiesStreamProvider);
  return activitiesAsync.maybeWhen(
    data: computeStatsFromActivities,
    orElse: () => StreakStats.empty,
  );
});

final dashboardStatsProvider = Provider<StreakStats>((ref) {
  final activitiesAsync = ref.watch(allActivitiesStreamProvider);
  final platformFilter = ref.watch(platformFilterProvider);

  return activitiesAsync.maybeWhen(
    data: (allList) {
      DashboardRebuildTracker.calculationCount++;
      if (platformFilter == 'all') {
        return computeStatsFromActivities(allList);
      }

      final filter = platformFilter.toLowerCase();
      final filtered = allList.where((a) {
        final src = a.source.toLowerCase();
        final plat = a.platform.toLowerCase();
        if (filter == 'manual') {
          return src == 'manual';
        }
        return src == filter || plat == filter;
      }).toList();

      return computeStatsFromActivities(filtered);
    },
    orElse: () => StreakStats.empty,
  );
});

final practiceEventsStreamProvider =
    StreamProvider<List<PracticeEventEntry>>((ref) {
  return ref.watch(databaseProvider).foundationDao.watchPracticeEvents();
});

final persistedStreakProvider = StreamProvider<PersistedStreakState>((ref) {
  return ref.watch(databaseProvider).watchPersistedStreakState();
});
