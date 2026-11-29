import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/stones/domain/stone_evaluator.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

StoneSolveRecord _solve(
  String id, {
  String difficulty = 'Hard',
  List<String> topics = const ['Array'],
  required DateTime at,
  SolveSource source = SolveSource.synced,
  int? timeMinutes,
}) {
  return StoneSolveRecord(
    problemId: id,
    difficulty: difficulty,
    topics: topics,
    solvedAt: at,
    source: source,
    timeMinutes: timeMinutes,
  );
}

List<StoneSolveRecord> _buildAllSixStonesSolves(DateTime endDay) {
  final solves = <StoneSolveRecord>[];
  // Spread across 100 consecutive days, up to 3 unique synced problems per day (total 300 max, plenty for all rules).
  // Topics 0..2 get 50 problems each (Master tier for Compiler).
  // Topics 3..7 get 25 problems each (total 8 topics >= 25 for Pointer).
  // Include 25+ Hard solves (Kernel), 10 fast Mediums <= 30m (Compiler), >= 150 synced solves (Runtime).
  // Include 20 problems re-solved >= 35 days after earliest solve (Daemon).
  final topicAllocation = [
    for (var i = 0; i < 50; i++) 'topic_0',
    for (var i = 0; i < 50; i++) 'topic_1',
    for (var i = 0; i < 50; i++) 'topic_2',
    for (var i = 0; i < 25; i++) 'topic_3',
    for (var i = 0; i < 25; i++) 'topic_4',
    for (var i = 0; i < 25; i++) 'topic_5',
    for (var i = 0; i < 25; i++) 'topic_6',
    for (var i = 0; i < 25; i++) 'topic_7',
  ]; // 275 unique synced solves -> at 3/day = ~92 days + extra solves on remaining days up to 100 consecutive days.

  var idx = 0;
  for (var dayOffset = 99; dayOffset >= 0; dayOffset--) {
    final day = endDay.subtract(Duration(days: dayOffset));
    for (var slot = 0; slot < 3 && idx < topicAllocation.length; slot++) {
      final isHard = idx < 30;
      final isFastMed = idx >= 30 && idx < 45;
      solves.add(
        _solve(
          'p_$idx',
          difficulty: isHard ? 'Hard' : (isFastMed ? 'Medium' : 'Easy'),
          topics: [topicAllocation[idx]],
          at: DateTime(day.year, day.month, day.day, 10 + slot),
          timeMinutes: isFastMed ? 20 : 40,
        ),
      );
      idx++;
    }
    if (dayOffset < 8) {
      // Ensure every day of the 100 days has at least 1 synced solve for Uptime streak.
      solves.add(
        _solve(
          'streak_pad_$dayOffset',
          difficulty: 'Easy',
          topics: const ['Math'],
          at: DateTime(day.year, day.month, day.day, 18),
        ),
      );
    }
  }

  // Re-solve p_0..p_19 (which occurred 99..93 days ago) on endDay (no cap on Daemon).
  for (var d = 0; d < 20; d++) {
    solves.add(
      _solve(
        'p_$d',
        difficulty: 'Hard',
        topics: ['topic_0'],
        at: DateTime(endDay.year, endDay.month, endDay.day, 21, d),
      ),
    );
  }
  return solves;
}

void main() {
  final now = DateTime(2026, 11, 29, 12, 0);

  group('Stone Evaluator Rules (Section 13)', () {
    test('Daily cap: 5 unique synced solves in one day count as 3', () {
      final day = DateTime(2026, 11, 29, 9, 0);
      final solves = [
        for (var i = 0; i < 5; i++)
          _solve(
            'hard_$i',
            difficulty: 'Hard',
            topics: ['DP'],
            at: day.add(Duration(hours: i)),
          ),
      ];

      final res = evaluateStones(solves, now);
      expect(res[StoneId.kernelStone]!.currentValue, 3);
      expect(res[StoneId.runtimeStone]!.currentValue, 3);
    });

    test('Unique problems: same problem logged twice counts once', () {
      final solves = [
        _solve('two-sum', difficulty: 'Hard', at: DateTime(2026, 11, 20, 10)),
        _solve('two-sum', difficulty: 'Hard', at: DateTime(2026, 11, 21, 10)),
        _solve('two-sum', difficulty: 'Hard', at: DateTime(2026, 11, 22, 10)),
      ];

      final res = evaluateStones(solves, now);
      expect(res[StoneId.kernelStone]!.currentValue, 1);
      expect(res[StoneId.runtimeStone]!.currentValue, 1);
    });

    test('Manual solves are excluded from Kernel, Pointer, Compiler, Daemon',
        () {
      final solves = <StoneSolveRecord>[
        for (var i = 0; i < 30; i++)
          _solve(
            'man_$i',
            difficulty: i < 25 ? 'Hard' : 'Medium',
            topics: ['Array'],
            at: now.subtract(Duration(days: i + 1)),
            source: SolveSource.manual,
            timeMinutes: 10,
          ),
        // Manual re-solve 59 days after an Easy synced solve must not count for Daemon
        // or Kernel either.
        _solve(
          'man_0',
          difficulty: 'Easy',
          at: now.subtract(const Duration(days: 60)),
          source: SolveSource.synced,
        ),
      ];

      final res = evaluateStones(solves, now);
      expect(res[StoneId.kernelStone]!.currentValue, 0);
      expect(res[StoneId.pointerStone]!.currentValue, 0);
      expect(res[StoneId.compilerStone]!.currentValue, 0);
      expect(res[StoneId.daemonStone]!.currentValue, 0);
      expect(res[StoneId.uptimeStone]!.currentValue, 0);
      // Only 1 synced solve vs 29 unique manual-only problems
      expect(res[StoneId.runtimeStone]!.currentValue, 1);
    });

    test('Runtime: synced share at 69% fails, 70% with 150 synced passes', () {
      // Place 150 synced solves across 50 days (3/day).
      final synced = <StoneSolveRecord>[
        for (var i = 0; i < 150; i++)
          _solve(
            'sync_$i',
            difficulty: 'Easy',
            topics: ['Array'],
            at: now.subtract(Duration(days: i ~/ 3)),
          ),
      ];

      // 68 manual solves => 150 / 218 = 68.8% (~69%) -> fails.
      final with68Manual = [
        ...synced,
        for (var m = 0; m < 68; m++)
          _solve(
            'man_fail_$m',
            difficulty: 'Easy',
            at: now.subtract(Duration(days: m)),
            source: SolveSource.manual,
          ),
      ];
      final resFail = evaluateStones(with68Manual, now);
      expect(resFail[StoneId.runtimeStone]!.unlocked, isFalse);

      // 64 manual solves => 150 / 214 = 70.09% (>= 70%) -> passes!
      final with64Manual = [
        ...synced,
        for (var m = 0; m < 64; m++)
          _solve(
            'man_ok_$m',
            difficulty: 'Easy',
            at: now.subtract(Duration(days: m)),
            source: SolveSource.manual,
          ),
      ];
      final resPass = evaluateStones(with64Manual, now);
      expect(resPass[StoneId.runtimeStone]!.unlocked, isTrue);
      expect(resPass[StoneId.runtimeStone]!.stage, StoneStage.release);
    });

    test('Compiler requires BOTH Master in 3 topics AND 10 fast Mediums <= 30m',
        () {
      // Only Condition A (3 topics x 50 solves = 150 problems across 50 days), 0 fast Mediums.
      final onlyMasterTopics = <StoneSolveRecord>[];
      for (var t = 0; t < 3; t++) {
        for (var i = 0; i < 50; i++) {
          final index = t * 50 + i;
          onlyMasterTopics.add(
            _solve(
              'm_${t}_$i',
              difficulty: 'Easy',
              topics: ['topic_$t'],
              at: now.subtract(Duration(days: index ~/ 3)),
              timeMinutes: 45,
            ),
          );
        }
      }
      final resOnlyA = evaluateStones(onlyMasterTopics, now);
      expect(resOnlyA[StoneId.compilerStone]!.unlocked, isFalse);
      expect(resOnlyA[StoneId.compilerStone]!.progress, closeTo(0.5, 0.01));

      // Add 10 Medium solves > 30m -> still fails!
      final slowMediums = [
        ...onlyMasterTopics,
        for (var k = 0; k < 10; k++)
          _solve(
            'slow_med_$k',
            difficulty: 'Medium',
            topics: ['Sorting'],
            at: now.subtract(Duration(days: 60 + k ~/ 3)),
            timeMinutes: 31,
          ),
      ];
      expect(
        evaluateStones(slowMediums, now)[StoneId.compilerStone]!.unlocked,
        isFalse,
      );

      // Add 10 Medium solves <= 30m -> unlocks!
      final bothMet = [
        ...onlyMasterTopics,
        for (var k = 0; k < 10; k++)
          _solve(
            'fast_med_$k',
            difficulty: 'Medium',
            topics: ['Sorting'],
            at: now.subtract(Duration(days: 60 + k ~/ 3)),
            timeMinutes: k == 0 ? 30 : 18,
          ),
      ];
      final resBoth = evaluateStones(bothMet, now);
      expect(resBoth[StoneId.compilerStone]!.unlocked, isTrue);
      expect(resBoth[StoneId.compilerStone]!.stage, StoneStage.release);
    });

    test('Stage thresholds at 29% / 30% / 59% / 60% / 100%', () {
      // Using Uptime (target 100 days): exact percentages 29, 30, 59, 60, 100!
      List<StoneSolveRecord> consecutiveDays(int days) => [
            for (var d = 0; d < days; d++)
              _solve(
                'day_$d',
                difficulty: 'Easy',
                at: now.subtract(Duration(days: d)),
              ),
          ];

      expect(
        evaluateStones(consecutiveDays(29), now)[StoneId.uptimeStone]!.stage,
        StoneStage.locked,
      );
      expect(
        evaluateStones(consecutiveDays(30), now)[StoneId.uptimeStone]!.stage,
        StoneStage.draft,
      );
      expect(
        evaluateStones(consecutiveDays(59), now)[StoneId.uptimeStone]!.stage,
        StoneStage.draft,
      );
      expect(
        evaluateStones(consecutiveDays(60), now)[StoneId.uptimeStone]!.stage,
        StoneStage.beta,
      );
      expect(
        evaluateStones(consecutiveDays(100), now)[StoneId.uptimeStone]!.stage,
        StoneStage.release,
      );
    });

    test('Uptime resets on missed day unless already unlocked at 100 days', () {
      // 45-day streak ending 2 days ago (missed yesterday and today).
      final broken45 = [
        for (var d = 2; d < 47; d++)
          _solve(
            'u_$d',
            difficulty: 'Easy',
            at: now.subtract(Duration(days: d)),
          ),
      ];
      final evalBroken = evaluateStones(broken45, now)[StoneId.uptimeStone]!;
      expect(evalBroken.unlocked, isFalse);
      expect(evalBroken.currentValue, 0);
      expect(evalBroken.progress, 0.0);

      // Achieved 100 consecutive days ending 10 days ago, then missed -> still unlocked!
      final achieved100Earlier = [
        for (var d = 10; d < 110; d++)
          _solve(
            'hist_$d',
            difficulty: 'Easy',
            at: now.subtract(Duration(days: d)),
          ),
      ];
      final evalPersisted =
          evaluateStones(achieved100Earlier, now)[StoneId.uptimeStone]!;
      expect(evalPersisted.unlocked, isTrue);
      expect(evalPersisted.stage, StoneStage.release);
    });

    test('Daemon: 29-day-old re-solve fails, 30-day-old re-solve counts once',
        () {
      final baseDate = DateTime(2026, 10, 1, 10);
      final solves = [
        // p29 re-solved after 29 days -> does not count
        _solve('p29', at: baseDate),
        _solve('p29', at: baseDate.add(const Duration(days: 29))),
        // p30 re-solved twice after 30 days & 40 days -> counts ONCE
        _solve('p30', at: baseDate),
        _solve('p30', at: baseDate.add(const Duration(days: 30))),
        _solve('p30', at: baseDate.add(const Duration(days: 40))),
      ];

      final res = evaluateStones(solves, now)[StoneId.daemonStone]!;
      expect(res.currentValue, 1);
      expect(res.unlocked, isFalse);
    });
  });

  group('Tamper Resistance, Deploy, Trial & Badges (Section 13)', () {
    late AppDatabase db;
    late StoneReconciliationService reconciler;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      reconciler = StoneReconciliationService(db.stoneDao);
    });

    tearDown(() async => db.close());

    test('Tampering with stone_state in SQLite does not unlock a Stone',
        () async {
      // Directly tamper DB row for kernel_stone with fake unlockedAt & Release stage.
      await db.stoneDao.upsertStoneState(
        StoneStatesCompanion.insert(
          stoneId: StoneId.kernelStone.id,
          unlockedAt: Value(now.millisecondsSinceEpoch),
          stageSeen: const Value(3),
          unlockAnimationPlayed: const Value(1),
        ),
      );

      final snapshot = await reconciler.reconcile(
        solves: [
          _solve('h1', difficulty: 'Hard', at: now),
        ],
        now: now,
      );

      final kernel = snapshot.stones[StoneId.kernelStone]!;
      expect(kernel.evaluation.unlocked, isFalse);
      expect(kernel.displayStage, StoneStage.locked);

      final dbRows = await db.stoneDao.getAllStoneStates();
      final kernelRow =
          dbRows.firstWhere((r) => r.stoneId == StoneId.kernelStone.id);
      expect(kernelRow.unlockedAt, isNull);
      expect(kernelRow.stageSeen, lessThan(StoneStage.release.order));
    });

    test('Deploy allowed only with 6 stones unlocked and recorded once',
        () async {
      // With 0 stones unlocked, even a tampered exo_state deploy timestamp is ignored.
      await db.stoneDao.markDeployCompleted(now.millisecondsSinceEpoch);
      final snap0 = await reconciler.reconcile(solves: const [], now: now);
      expect(snap0.unlockedCount, 0);
      expect(snap0.deployCompletedAt, isNull);
      expect(snap0.badges[RarityBadgeId.fullStack]!.earned, isFalse);

      // Unlock all 6 stones + valid Deploy -> Full Stack earned!
      final allSix = _buildAllSixStonesSolves(now);
      await db.stoneDao.markDeployCompleted(now.millisecondsSinceEpoch);
      final snap6 = await reconciler.reconcile(solves: allSix, now: now);
      expect(snap6.unlockedCount, 6);
      expect(snap6.deployCompletedAt, isNotNull);
      expect(snap6.badges[RarityBadgeId.singleStone]!.earned, isTrue);
      expect(snap6.badges[RarityBadgeId.tripleStack]!.earned, isTrue);
      expect(snap6.badges[RarityBadgeId.fullStack]!.earned, isTrue);
      expect(snap6.badges[RarityBadgeId.singularityArchitect]!.earned, isFalse);
    });

    test(
        'Production Trial requires 7 consecutive synced Medium/Hard days post-Deploy and resets on missed day',
        () {
      final deployAt = DateTime(2026, 11, 20, 9, 0);
      final checkNow = DateTime(2026, 11, 26, 18, 0); // Day 7 since Nov 20

      // Pre-deploy solves never count; manual or Easy solves never count.
      final invalidTrial = [
        for (var d = 1; d <= 10; d++)
          _solve(
            'pre_$d',
            difficulty: 'Hard',
            at: deployAt.subtract(Duration(days: d)),
          ),
        for (var d = 0; d < 7; d++)
          _solve(
            'easy_only_$d',
            difficulty: 'Easy',
            at: deployAt.add(Duration(days: d, hours: 1)),
          ),
        _solve(
          'man_only',
          difficulty: 'Hard',
          at: deployAt.add(const Duration(days: 2, hours: 2)),
          source: SolveSource.manual,
        ),
      ];
      final resInvalid = evaluateProductionTrial(
        solves: invalidTrial,
        deployCompletedAt: deployAt,
        now: checkNow,
      );
      expect(resInvalid.completed, isFalse);
      expect(resInvalid.consecutiveDays, 0);

      // Missed day resets trial: solved days 0,1,2, missed day 3, solved days 4,5,6 -> streak = 3.
      final missedMiddle = [
        for (final d in [0, 1, 2, 4, 5, 6])
          _solve(
            'gap_$d',
            difficulty: 'Medium',
            at: deployAt.add(Duration(days: d, hours: 2)),
          ),
      ];
      final resGap = evaluateProductionTrial(
        solves: missedMiddle,
        deployCompletedAt: deployAt,
        now: checkNow,
      );
      expect(resGap.completed, isFalse);
      expect(resGap.consecutiveDays, 3);

      // 7 consecutive synced Medium/Hard days -> Trial complete & Singularity Architect earned!
      final valid7Days = [
        for (var d = 0; d < 7; d++)
          _solve(
            'trial_$d',
            difficulty: d.isEven ? 'Medium' : 'Hard',
            at: deployAt.add(Duration(days: d, hours: 2)),
          ),
      ];
      final resPass = evaluateProductionTrial(
        solves: valid7Days,
        deployCompletedAt: deployAt,
        now: checkNow,
      );
      expect(resPass.completed, isTrue);
      expect(resPass.consecutiveDays, 7);

      final allSixEvals =
          evaluateStones(_buildAllSixStonesSolves(deployAt), checkNow);
      final badges = evaluateBadges(
        stones: allSixEvals,
        deployCompletedAt: deployAt,
        trial: resPass,
      );
      expect(badges[RarityBadgeId.singleStone]!.earned, isTrue);
      expect(badges[RarityBadgeId.tripleStack]!.earned, isTrue);
      expect(badges[RarityBadgeId.fullStack]!.earned, isTrue);
      expect(badges[RarityBadgeId.singularityArchitect]!.earned, isTrue);
    });
  });
}
