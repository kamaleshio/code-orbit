class StreakStats {
  const StreakStats({
    required this.currentStreak,
    required this.bestStreak,
    required this.solvedToday,
    required this.solvedThisWeek,
    required this.totalSolved,
    required this.totalMinutes,
    required this.easyCount,
    required this.mediumCount,
    required this.hardCount,
    required this.datesWithSolves,
    this.headlineTotalSolved,
    this.headlineEasyCount,
    this.headlineMediumCount,
    this.headlineHardCount,
    this.platformStreak,
    this.platformCounts = const {},
    this.topicCounts = const {},
    this.weekDaySolves = const [
      false,
      false,
      false,
      false,
      false,
      false,
      false
    ],
  });

  final int currentStreak;
  final int bestStreak;
  final bool solvedToday;
  final int solvedThisWeek;
  final int totalSolved;
  final int totalMinutes;
  final int easyCount;
  final int mediumCount;
  final int hardCount;
  final Set<String> datesWithSolves; // Set of 'yyyy-MM-dd'
  final List<bool> weekDaySolves; // 7 booleans for Mon through Sun
  final int? headlineTotalSolved;
  final int? headlineEasyCount;
  final int? headlineMediumCount;
  final int? headlineHardCount;
  final int? platformStreak;
  final Map<String, int> platformCounts;
  final Map<String, int> topicCounts;

  int get displayTotalSolved => headlineTotalSolved ?? totalSolved;
  int get displayEasyCount => headlineEasyCount ?? easyCount;
  int get displayMediumCount => headlineMediumCount ?? mediumCount;
  int get displayHardCount => headlineHardCount ?? hardCount;
  int get displayStreak => currentStreak;
  int get daysInOrbit => currentStreak;
  bool get isPartialImport =>
      headlineTotalSolved != null && headlineTotalSolved! > totalSolved;

  static const empty = StreakStats(
    currentStreak: 0,
    bestStreak: 0,
    solvedToday: false,
    solvedThisWeek: 0,
    totalSolved: 0,
    totalMinutes: 0,
    easyCount: 0,
    mediumCount: 0,
    hardCount: 0,
    datesWithSolves: {},
    weekDaySolves: [false, false, false, false, false, false, false],
  );
}

class StreakCalculator {
  const StreakCalculator._();

  static const int _unknownDateCutoffMs = 86400000;

  static bool hasKnownDate(DateTime? dt) =>
      dt != null && dt.millisecondsSinceEpoch > _unknownDateCutoffMs;

  /// Returns the effective local-aware solve date, or `null` when unknown
  /// (`solvedAt == null` and sentinel epoch-0 `completionDate`).
  static DateTime? effectiveSolveDate({
    required DateTime? solvedAt,
    required DateTime completionDate,
  }) {
    final candidate = solvedAt ?? completionDate;
    return hasKnownDate(candidate) ? candidate : null;
  }

  static DateTime _normalize(DateTime dt) {
    final local = dt.isUtc ? dt.toLocal() : dt;
    return DateTime(local.year, local.month, local.day);
  }

  static String toIsoDate(DateTime dt) {
    final local = dt.isUtc ? dt.toLocal() : dt;
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Returns the current consecutive-day streak from [dates] using [now].
  static int currentStreak({
    required Iterable<DateTime> dates,
    DateTime? now,
  }) =>
      calculateStreak(dates: dates, now: now).currentStreak;

  /// Returns the all-time best consecutive-day streak from [dates].
  static int bestStreak({
    required Iterable<DateTime> dates,
    DateTime? now,
  }) =>
      calculateStreak(dates: dates, now: now).bestStreak;

  /// Calculates consecutive day streaks.
  /// [now] can be passed explicitly for deterministic testing.
  static ({int currentStreak, int bestStreak, bool solvedToday})
      calculateStreak({
    required Iterable<DateTime> dates,
    DateTime? now,
  }) {
    if (dates.isEmpty) {
      return (currentStreak: 0, bestStreak: 0, solvedToday: false);
    }

    final referenceToday = _normalize(now ?? DateTime.now());
    final referenceYesterday = referenceToday.subtract(const Duration(days: 1));

    // Normalize and deduplicate days
    final uniqueDays = dates.map(_normalize).toSet().toList()
      ..sort((a, b) => b.compareTo(a)); // Descending order (newest first)

    final solvedToday = uniqueDays.contains(referenceToday);
    final solvedYesterday = uniqueDays.contains(referenceYesterday);

    // Current streak calculation:
    // If user has not solved today AND not solved yesterday, current streak is 0.
    int currentStreak = 0;
    if (solvedToday || solvedYesterday) {
      var checkDay = solvedToday ? referenceToday : referenceYesterday;
      for (final day in uniqueDays) {
        if (day.isAtSameMomentAs(checkDay)) {
          currentStreak++;
          checkDay = checkDay.subtract(const Duration(days: 1));
        } else if (day.isBefore(checkDay)) {
          // Missed day
          break;
        }
      }
    }

    // Best streak calculation across all time:
    // Sort in ascending order
    final ascDays = uniqueDays.reversed.toList();
    int bestStreak = 0;
    int runningStreak = 0;
    DateTime? prevDay;

    for (final day in ascDays) {
      if (prevDay == null) {
        runningStreak = 1;
      } else {
        final diff = day.difference(prevDay).inDays;
        if (diff == 1) {
          runningStreak++;
        } else {
          runningStreak = 1;
        }
      }
      if (runningStreak > bestStreak) {
        bestStreak = runningStreak;
      }
      prevDay = day;
    }

    final safeBest = bestStreak < currentStreak ? currentStreak : bestStreak;

    return (
      currentStreak: currentStreak,
      bestStreak: safeBest,
      solvedToday: solvedToday,
    );
  }

  /// Counts problems solved in the current calendar week (Monday to Sunday)
  static int countSolvedThisWeek({
    required Iterable<DateTime> dates,
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();
    // Monday of this week:
    final monday =
        _normalize(refNow.subtract(Duration(days: refNow.weekday - 1)));
    final nextMonday = monday.add(const Duration(days: 7));

    return dates.where((d) {
      final normalized = _normalize(d);
      return !normalized.isBefore(monday) && normalized.isBefore(nextMonday);
    }).length;
  }

  /// Returns 7 booleans for Mon through Sun of the current week indicating if
  /// at least one problem was solved on that day.
  static List<bool> computeWeekDaySolves({
    required Iterable<DateTime> dates,
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();
    final monday =
        _normalize(refNow.subtract(Duration(days: refNow.weekday - 1)));
    final dateSet = dates.map(_normalize).toSet();

    return List.generate(7, (i) {
      final day = monday.add(Duration(days: i));
      return dateSet.contains(day);
    });
  }
}
