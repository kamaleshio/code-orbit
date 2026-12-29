import 'dart:convert';
import 'dart:math' as math;

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';

/// Pure Stone evaluator: computes progress (0..1), display counters, stage, and
/// unlocked state solely from [solves] and [now].
Map<StoneId, StoneEvaluation> evaluateStones(
  List<StoneSolveRecord> solves,
  DateTime now,
) {
  final syncedChrono = solves
      .where((s) => s.source == SolveSource.synced)
      .toList()
    ..sort((a, b) => a.solvedAt.compareTo(b.solvedAt));

  // Deduplicate synced solves by unique problemId (earliest solve per problem).
  final uniqueSyncedByProblem = <String, StoneSolveRecord>{};
  for (final solve in syncedChrono) {
    final key = solve.problemId.trim().toLowerCase();
    if (key.isEmpty) continue;
    uniqueSyncedByProblem.putIfAbsent(key, () => solve);
  }

  // Apply daily cap (3 unique synced solves per local calendar day) for count-based stones (1, 2, 4, 6).
  final sortedUniqueSynced = uniqueSyncedByProblem.values.toList()
    ..sort((a, b) => a.solvedAt.compareTo(b.solvedAt));
  final perDayCounts = <DateTime, int>{};
  final cappedSynced = <StoneSolveRecord>[];
  for (final solve in sortedUniqueSynced) {
    final localDay = _localDay(solve.solvedAt);
    final count = perDayCounts[localDay] ?? 0;
    if (count < kDailyCountStoneCap) {
      perDayCounts[localDay] = count + 1;
      cappedSynced.add(solve);
    }
  }

  // Unique manual problem IDs (never counted toward stones; denominator only for Runtime share).
  final uniqueManualIds = <String>{};
  for (final solve in solves) {
    if (solve.source == SolveSource.manual) {
      final key = solve.problemId.trim().toLowerCase();
      if (key.isNotEmpty && !uniqueSyncedByProblem.containsKey(key)) {
        uniqueManualIds.add(key);
      }
    }
  }

  // Shared topic counts (each unique capped problem increments each of its non-empty topics once).
  final topicCounts = <String, int>{};
  var hardCount = 0;
  var fastMediumCount = 0;

  for (final solve in cappedSynced) {
    final diff = solve.difficulty.toLowerCase();
    if (diff == 'hard') {
      hardCount++;
    } else if (diff == 'medium' &&
        solve.timeMinutes != null &&
        solve.timeMinutes! <= kTargetMediumMinutes) {
      fastMediumCount++;
    }

    final seenTopicsForSolve = <String>{};
    for (final rawTopic in solve.topics) {
      final topic = rawTopic.trim();
      if (topic.isEmpty) continue;
      final norm = topic.toLowerCase();
      if (seenTopicsForSolve.add(norm)) {
        topicCounts[norm] = (topicCounts[norm] ?? 0) + 1;
      }
    }
  }

  // 1. Kernel Stone: 25 unique synced Hard solves.
  const kernelTarget = 25;
  final kernelProgress = (hardCount / kernelTarget).clamp(0.0, 1.0);
  final kernelUnlocked = hardCount >= kernelTarget;
  final kernelEval = StoneEvaluation(
    definition: StoneCatalog.kernel,
    progress: kernelProgress,
    currentValue: hardCount.clamp(0, kernelTarget),
    targetValue: kernelTarget,
    progressLabel: '${hardCount.clamp(0, kernelTarget)} / $kernelTarget Hard',
    stage: _stageFrom(kernelProgress, kernelUnlocked),
    unlocked: kernelUnlocked,
  );

  // 2. Pointer Stone: Adept tier (25 unique synced solves) in 8 or more topics.
  const pointerTarget = 8;
  const adeptThreshold = 25;
  final adeptTopics =
      topicCounts.values.where((c) => c >= adeptThreshold).length;
  final pointerProgress = (adeptTopics / pointerTarget).clamp(0.0, 1.0);
  final pointerUnlocked = adeptTopics >= pointerTarget;
  final pointerEval = StoneEvaluation(
    definition: StoneCatalog.pointer,
    progress: pointerProgress,
    currentValue: adeptTopics.clamp(0, pointerTarget),
    targetValue: pointerTarget,
    progressLabel:
        '${adeptTopics.clamp(0, pointerTarget)} / $pointerTarget Adept topics',
    stage: _stageFrom(pointerProgress, pointerUnlocked),
    unlocked: pointerUnlocked,
  );

  // 3. Uptime Stone: 100-day streak using shared StreakCalculator on verified synced solves (no cap).
  const uptimeTarget = 100;
  final syncedDates = syncedChrono.map((s) => s.solvedAt).toList();
  final streakResult = kEnableCosmicShield
      ? _calculateCosmicShieldStreak(dates: syncedDates, now: now)
      : StreakCalculator.calculateStreak(dates: syncedDates, now: now);
  final uptimeUnlocked = streakResult.bestStreak >= uptimeTarget;
  final currentStreakDays = streakResult.currentStreak;
  final uptimeProgress =
      uptimeUnlocked ? 1.0 : (currentStreakDays / uptimeTarget).clamp(0.0, 1.0);
  final uptimeDisplayDays =
      uptimeUnlocked ? uptimeTarget : currentStreakDays.clamp(0, uptimeTarget);
  final uptimeEval = StoneEvaluation(
    definition: StoneCatalog.uptime,
    progress: uptimeProgress,
    currentValue: uptimeDisplayDays,
    targetValue: uptimeTarget,
    progressLabel: uptimeUnlocked
        ? '100 / 100 days'
        : '$currentStreakDays / $uptimeTarget days',
    stage: _stageFrom(uptimeProgress, uptimeUnlocked),
    unlocked: uptimeUnlocked,
  );

  // 4. Compiler Stone: Master tier (50) in 3 topics AND 10 unique Medium solves <= 30 min.
  const masterTopicTarget = 3;
  const masterThreshold = 50;
  const fastMediumTarget = 10;
  final masterTopics =
      topicCounts.values.where((c) => c >= masterThreshold).length;
  final pMaster = (masterTopics / masterTopicTarget).clamp(0.0, 1.0);
  final pFast = (fastMediumCount / fastMediumTarget).clamp(0.0, 1.0);
  final compilerUnlocked =
      masterTopics >= masterTopicTarget && fastMediumCount >= fastMediumTarget;
  final compilerProgress =
      compilerUnlocked ? 1.0 : ((pMaster + pFast) / 2.0).clamp(0.0, 1.0);
  final compilerEval = StoneEvaluation(
    definition: StoneCatalog.compiler,
    progress: compilerProgress,
    currentValue: (masterTopics.clamp(0, masterTopicTarget) * 10) +
        fastMediumCount.clamp(0, fastMediumTarget),
    targetValue: masterTopicTarget * 10 + fastMediumTarget,
    progressLabel:
        '${masterTopics.clamp(0, masterTopicTarget)}/$masterTopicTarget Master topics · ${fastMediumCount.clamp(0, fastMediumTarget)}/$fastMediumTarget fast Med',
    secondaryLabel:
        'Fast Mediums (<= ${kTargetMediumMinutes}m): ${fastMediumCount.clamp(0, fastMediumTarget)} / $fastMediumTarget',
    secondaryProgress: pFast,
    stage: _stageFrom(compilerProgress, compilerUnlocked),
    unlocked: compilerUnlocked,
  );

  // 5. Daemon Stone: re-solve 20 distinct problems whose earlier solve is 30+ days old (synced re-solve).
  const daemonTarget = 20;
  final allGroupedByProblem = <String, List<StoneSolveRecord>>{};
  for (final solve in solves) {
    final key = solve.problemId.trim().toLowerCase();
    if (key.isEmpty) continue;
    allGroupedByProblem.putIfAbsent(key, () => []).add(solve);
  }
  var daemonCount = 0;
  for (final records in allGroupedByProblem.values) {
    if (records.length < 2) continue;
    records.sort((a, b) => a.solvedAt.compareTo(b.solvedAt));
    final earliestDay = _localDay(records.first.solvedAt);
    final hasQualifyingResolve = records.skip(1).any(
          (r) =>
              r.source == SolveSource.synced &&
              _localDay(r.solvedAt).difference(earliestDay).inDays >= 30,
        );
    if (hasQualifyingResolve) {
      daemonCount++;
    }
  }
  final daemonProgress = (daemonCount / daemonTarget).clamp(0.0, 1.0);
  final daemonUnlocked = daemonCount >= daemonTarget;
  final daemonEval = StoneEvaluation(
    definition: StoneCatalog.daemon,
    progress: daemonProgress,
    currentValue: daemonCount.clamp(0, daemonTarget),
    targetValue: daemonTarget,
    progressLabel:
        '${daemonCount.clamp(0, daemonTarget)} / $daemonTarget re-solves',
    stage: _stageFrom(daemonProgress, daemonUnlocked),
    unlocked: daemonUnlocked,
  );

  // 6. Runtime Stone: >= 150 unique synced solves AND synced share >= 70%.
  const runtimeTarget = 150;
  final totalSynced = cappedSynced.length;
  final totalCombined = totalSynced + uniqueManualIds.length;
  final syncedPercent =
      totalCombined == 0 ? 0 : ((totalSynced * 100) / totalCombined).round();
  final meetsCount = totalSynced >= runtimeTarget;
  final meetsShare =
      totalCombined > 0 && (totalSynced * 10 >= totalCombined * 7);
  final runtimeUnlocked = meetsCount && meetsShare;
  final pRuntimeCount = (totalSynced / runtimeTarget).clamp(0.0, 1.0);
  final pShare = totalCombined == 0
      ? 0.0
      : ((totalSynced / totalCombined) / 0.70).clamp(0.0, 1.0);
  final runtimeProgress =
      runtimeUnlocked ? 1.0 : math.min(pRuntimeCount, pShare);
  final runtimeEval = StoneEvaluation(
    definition: StoneCatalog.runtime,
    progress: runtimeProgress,
    currentValue: totalSynced.clamp(0, runtimeTarget),
    targetValue: runtimeTarget,
    progressLabel:
        '${totalSynced.clamp(0, runtimeTarget)} / $runtimeTarget synced · $syncedPercent% share',
    secondaryLabel: 'Synced share: $syncedPercent% (need >= 70%)',
    secondaryProgress: pShare,
    stage: _stageFrom(runtimeProgress, runtimeUnlocked),
    unlocked: runtimeUnlocked,
  );

  return {
    StoneId.kernelStone: kernelEval,
    StoneId.pointerStone: pointerEval,
    StoneId.uptimeStone: uptimeEval,
    StoneId.compilerStone: compilerEval,
    StoneId.daemonStone: daemonEval,
    StoneId.runtimeStone: runtimeEval,
  };
}

/// Evaluates the 7-day Production Trial strictly after [deployCompletedAt].
ProductionTrialEvaluation evaluateProductionTrial({
  required List<StoneSolveRecord> solves,
  required DateTime? deployCompletedAt,
  required DateTime now,
}) {
  if (deployCompletedAt == null) {
    return const ProductionTrialEvaluation(
      active: false,
      completed: false,
      consecutiveDays: 0,
      dayCompletedFlags: [false, false, false, false, false, false, false],
    );
  }

  final deployDay = _localDay(deployCompletedAt);
  final qualifyingDates = <DateTime>{};
  for (final solve in solves) {
    if (solve.source != SolveSource.synced) continue;
    final diff = solve.difficulty.toLowerCase();
    if (diff != 'medium' && diff != 'hard') continue;
    final solveLocal =
        solve.solvedAt.isUtc ? solve.solvedAt.toLocal() : solve.solvedAt;
    if (solveLocal.isBefore(deployCompletedAt)) continue;
    final day = DateTime(solveLocal.year, solveLocal.month, solveLocal.day);
    if (!day.isBefore(deployDay)) {
      qualifyingDates.add(day);
    }
  }

  final result = StreakCalculator.calculateStreak(
    dates: qualifyingDates,
    now: now,
  );
  final completed = result.bestStreak >= 7;
  final days = completed ? 7 : result.currentStreak.clamp(0, 7);

  return ProductionTrialEvaluation(
    active: !completed,
    completed: completed,
    consecutiveDays: days,
    dayCompletedFlags: List<bool>.generate(7, (i) => i < days),
  );
}

/// Computes the 4-tier Rarity Badge ladder dynamically from evaluations.
Map<RarityBadgeId, BadgeEvaluation> evaluateBadges({
  required Map<StoneId, StoneEvaluation> stones,
  required DateTime? deployCompletedAt,
  required ProductionTrialEvaluation trial,
  DateTime? persistedTrialCompletedAt,
}) {
  final unlockedCount = stones.values.where((s) => s.unlocked).length;
  final single = unlockedCount >= 1;
  final triple = unlockedCount >= 3;
  final fullStack = unlockedCount == 6 && deployCompletedAt != null;
  final architect =
      fullStack && (trial.completed || persistedTrialCompletedAt != null);

  return {
    RarityBadgeId.singleStone: BadgeEvaluation(
      badgeId: RarityBadgeId.singleStone,
      earned: single,
    ),
    RarityBadgeId.tripleStack: BadgeEvaluation(
      badgeId: RarityBadgeId.tripleStack,
      earned: triple,
    ),
    RarityBadgeId.fullStack: BadgeEvaluation(
      badgeId: RarityBadgeId.fullStack,
      earned: fullStack,
    ),
    RarityBadgeId.singularityArchitect: BadgeEvaluation(
      badgeId: RarityBadgeId.singularityArchitect,
      earned: architect,
    ),
  };
}

/// Converts SQLite [ActivityEntry] rows into normalized [StoneSolveRecord] items,
/// preserving an earlier acceptance timestamp if a problem was re-solved 30+ days later.
List<StoneSolveRecord> mapActivitiesToStoneSolves(List<ActivityEntry> entries) {
  final records = <StoneSolveRecord>[];
  for (final a in entries) {
    final problemId = _resolveProblemId(a);
    final source = _resolveSource(a.source);
    final topics = _parseTopics(a);
    final latestTime = a.solvedAt ?? a.completionDate;

    // If firstAcceptedAt precedes latestTime, emit the historical baseline so Daemon detects 30+ day re-solves cleanly.
    if (a.firstAcceptedAt != null &&
        _localDay(latestTime)
                .difference(_localDay(a.firstAcceptedAt!))
                .inDays >=
            1) {
      records.add(
        StoneSolveRecord(
          problemId: problemId,
          difficulty: a.difficulty,
          topics: topics,
          solvedAt: a.firstAcceptedAt!,
          source: source,
          timeMinutes: a.timeSpentMinutes,
        ),
      );
    }

    records.add(
      StoneSolveRecord(
        problemId: problemId,
        difficulty: a.difficulty,
        topics: topics,
        solvedAt: latestTime,
        source: source,
        timeMinutes: a.timeSpentMinutes,
      ),
    );
  }
  return records;
}

String _resolveProblemId(ActivityEntry a) {
  final slug = a.slug?.trim();
  if (slug != null && slug.isNotEmpty) {
    return '${a.platform.toLowerCase()}:$slug';
  }
  final ext = a.externalId?.trim();
  if (ext != null && ext.isNotEmpty) {
    return '${a.platform.toLowerCase()}:$ext';
  }
  return '${a.platform.toLowerCase()}:${a.title.trim().toLowerCase()}';
}

SolveSource _resolveSource(String rawSource) {
  final s = rawSource.trim().toLowerCase();
  if (s == 'synced' ||
      s == 'leetcode' ||
      s == 'codeforces' ||
      s == 'leetcode_api' ||
      s == 'codeforces_api' ||
      s == 'leetcode_github') {
    return SolveSource.synced;
  }
  return SolveSource.manual;
}

List<String> _parseTopics(ActivityEntry a) {
  final result = <String>[];
  if (a.tags != null && a.tags!.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(a.tags!);
      if (decoded is List) {
        for (final item in decoded) {
          final str = item.toString().trim();
          if (str.isNotEmpty) result.add(str);
        }
      }
    } catch (_) {}
  }
  if (result.isEmpty && a.topic.trim().isNotEmpty) {
    result.add(a.topic.trim());
  }
  return result;
}

DateTime _localDay(DateTime dt) {
  final local = dt.isUtc ? dt.toLocal() : dt;
  return DateTime(local.year, local.month, local.day);
}

StoneStage _stageFrom(double progress, bool unlocked) {
  if (unlocked) return StoneStage.release;
  if (progress >= 0.60) return StoneStage.beta;
  if (progress >= 0.30) return StoneStage.draft;
  return StoneStage.locked;
}

({int currentStreak, int bestStreak, bool solvedToday, int totalActiveDays})
    _calculateCosmicShieldStreak({
  required Iterable<DateTime> dates,
  required DateTime now,
}) {
  final uniqueDays = dates.map(_localDay).toSet().toList()
    ..sort((a, b) => a.compareTo(b));
  if (uniqueDays.isEmpty) {
    return (
      currentStreak: 0,
      bestStreak: 0,
      solvedToday: false,
      totalActiveDays: 0,
    );
  }

  final today = _localDay(now);
  final solvedToday = uniqueDays.contains(today);

  var best = 0;
  var curRun = 0;
  DateTime? lastShieldUsedDay;

  for (var i = 0; i < uniqueDays.length; i++) {
    final day = uniqueDays[i];
    if (i == 0) {
      curRun = 1;
    } else {
      final gap = day.difference(uniqueDays[i - 1]).inDays;
      if (gap == 1) {
        curRun++;
      } else if (gap == 2 &&
          (lastShieldUsedDay == null ||
              day.difference(lastShieldUsedDay).inDays >= 30)) {
        // Cosmic Shield protects a single 1-day gap once every 30 days.
        curRun++;
        lastShieldUsedDay = day.subtract(const Duration(days: 1));
      } else {
        curRun = 1;
      }
    }
    if (curRun > best) best = curRun;
  }

  // Current streak trailing from today / yesterday / 2 days ago if shield available.
  final lastSolve = uniqueDays.last;
  final gapToToday = today.difference(lastSolve).inDays;
  var current = 0;
  if (gapToToday <= 1 ||
      (gapToToday == 2 &&
          (lastShieldUsedDay == null ||
              today.difference(lastShieldUsedDay).inDays >= 30))) {
    current = curRun;
  }

  return (
    currentStreak: current,
    bestStreak: math.max(best, current),
    solvedToday: solvedToday,
    totalActiveDays: uniqueDays.length,
  );
}
