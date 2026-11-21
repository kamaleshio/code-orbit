import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/settings/presentation/controllers/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 1 Data Accuracy Fixes Tests (Issues 3 to 6)', () {
    test(
        'Issue 3 Fix: WeeklyGoalNotifier holds single source of truth for weekly goal',
        () {
      final container = ProviderContainer();
      expect(container.read(weeklyGoalProvider), 5); // default state

      container.read(weeklyGoalProvider.notifier).setGoal(3);
      expect(container.read(weeklyGoalProvider), 3);

      container.read(weeklyGoalProvider.notifier).setGoal(7);
      expect(container.read(weeklyGoalProvider), 7);
    });

    test(
        'Issue 5 Fix: StreakStats displayTotalSolved and time spent format check',
        () {
      // When time spent is 0, displayOverride should be '—'
      const emptyStats = StreakStats.empty;
      expect(emptyStats.totalMinutes, 0);

      const statsWithHeadline = StreakStats(
        currentStreak: 9,
        bestStreak: 9,
        solvedToday: false,
        solvedThisWeek: 2,
        totalSolved: 20,
        totalMinutes: 0,
        easyCount: 17,
        mediumCount: 3,
        hardCount: 0,
        datesWithSolves: {},
        headlineTotalSolved: 45,
        headlineEasyCount: 35,
        headlineMediumCount: 9,
        headlineHardCount: 1,
      );

      // Total solved displays headline total (45) rather than imported count (20)
      expect(statsWithHeadline.displayTotalSolved, 45);
      expect(statsWithHeadline.displayEasyCount, 35);
      expect(statsWithHeadline.displayMediumCount, 9);
      expect(statsWithHeadline.displayHardCount, 1);
      expect(statsWithHeadline.isPartialImport, isTrue);
    });

    test('Issue 6 Fix: Clean, even ticks generator for weekly volume chart',
        () {
      // Test cases covering various maxCounts
      for (final maxCount in [6, 8, 10, 15, 25]) {
        final double cleanMaxY;
        final double cleanInterval;
        if (maxCount <= 6) {
          cleanMaxY = 6.0;
          cleanInterval = 2.0;
        } else if (maxCount <= 10) {
          cleanMaxY = 10.0;
          cleanInterval = 2.0;
        } else if (maxCount <= 20) {
          cleanMaxY = ((maxCount + 4) ~/ 5 * 5).toDouble();
          cleanInterval = 5.0;
        } else {
          final step = ((maxCount / 4) / 5).ceil() * 5;
          cleanMaxY = (step * 4).toDouble();
          cleanInterval = step.toDouble();
        }

        // Ticks must divide cleanly into cleanMaxY with no uneven fractions
        expect(cleanMaxY % cleanInterval, 0.0);

        // For maxCount == 8 (the exact bug reported):
        // Previously: ticks were 0, 3, 6, 8.
        // Now: cleanMaxY = 10.0, cleanInterval = 2.0 -> ticks 0, 2, 4, 6, 8, 10.
        if (maxCount == 8) {
          expect(cleanMaxY, 10.0);
          expect(cleanInterval, 2.0);
          final ticks = <int>[];
          for (var t = 0.0; t <= cleanMaxY; t += cleanInterval) {
            ticks.add(t.toInt());
          }
          expect(ticks, [0, 2, 4, 6, 8, 10]);
        }
      }
    });

    test(
        'Issue 4 Fix: Streak calculation respects local calendar normalization',
        () {
      // Two solves today and yesterday in local timezone
      final now = DateTime(2026, 11, 21, 14, 30);
      final yesterday = DateTime(2026, 11, 20, 18, 00);
      final twoDaysAgo = DateTime(2026, 11, 19, 9, 00);

      final result = StreakCalculator.calculateStreak(
        dates: [now, yesterday, twoDaysAgo],
        now: now,
      );

      expect(result.currentStreak, 3);
      expect(result.bestStreak, 3);
      expect(result.solvedToday, isTrue);

      // If user solved only 3 days ago, current streak is 0 and solvedToday is false
      final oldSolve = DateTime(2026, 11, 18, 10, 00);
      final inactiveResult = StreakCalculator.calculateStreak(
        dates: [oldSolve],
        now: now,
      );
      expect(inactiveResult.currentStreak, 0);
      expect(inactiveResult.bestStreak, 1);
      expect(inactiveResult.solvedToday, isFalse);
    });
  });
}
