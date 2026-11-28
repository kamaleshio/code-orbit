import 'package:flutter_test/flutter_test.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';

void main() {
  group('StreakCalculator', () {
    final now = DateTime(2026, 11, 19, 14, 30); // Thursday

    test('returns 0 streak when dates list is empty', () {
      final res = StreakCalculator.calculateStreak(dates: [], now: now);
      expect(res.currentStreak, 0);
      expect(res.bestStreak, 0);
      expect(res.solvedToday, false);
    });

    test('returns 1 streak when solved only today', () {
      final dates = [DateTime(2026, 11, 19, 9, 0)];
      final res = StreakCalculator.calculateStreak(dates: dates, now: now);
      expect(res.currentStreak, 1);
      expect(res.bestStreak, 1);
      expect(res.solvedToday, true);
    });

    test('preserves streak when solved yesterday but not yet today', () {
      final dates = [DateTime(2026, 11, 18, 20, 0)];
      final res = StreakCalculator.calculateStreak(dates: dates, now: now);
      expect(res.currentStreak, 1);
      expect(res.bestStreak, 1);
      expect(res.solvedToday, false);
    });

    test('resets current streak to 0 when last solve was 2 days ago', () {
      final dates = [
        DateTime(2026, 11, 17, 10, 0),
        DateTime(2026, 11, 16, 10, 0),
      ];
      final res = StreakCalculator.calculateStreak(dates: dates, now: now);
      expect(res.currentStreak, 0);
      expect(res.bestStreak, 2);
      expect(res.solvedToday, false);
    });

    test('deduplicates multiple solves on the same calendar day', () {
      final dates = [
        DateTime(2026, 11, 19, 8, 0),
        DateTime(2026, 11, 19, 12, 0),
        DateTime(2026, 11, 19, 18, 0),
        DateTime(2026, 11, 18, 10, 0),
        DateTime(2026, 11, 18, 15, 0),
        DateTime(2026, 11, 17, 9, 0),
      ];
      final res = StreakCalculator.calculateStreak(dates: dates, now: now);
      expect(res.currentStreak, 3);
      expect(res.bestStreak, 3);
      expect(res.solvedToday, true);
    });

    test('calculates historical best streak higher than current streak', () {
      final dates = [
        // 5-day streak in October
        DateTime(2026, 10, 1),
        DateTime(2026, 10, 2),
        DateTime(2026, 10, 3),
        DateTime(2026, 10, 4),
        DateTime(2026, 10, 5),
        // 2-day current streak in November
        DateTime(2026, 11, 18),
        DateTime(2026, 11, 19),
      ];
      final res = StreakCalculator.calculateStreak(dates: dates, now: now);
      expect(res.currentStreak, 2);
      expect(res.bestStreak, 5);
      expect(res.solvedToday, true);
    });

    test('counts problems solved in current calendar week correctly', () {
      final dates = [
        DateTime(2026, 11, 16, 10, 0), // Monday
        DateTime(2026, 11, 17, 11, 0), // Tuesday
        DateTime(2026, 11, 19, 12, 0), // Thursday (today)
        DateTime(2026, 11, 15, 23, 0), // Sunday last week (should not count)
      ];
      final count =
          StreakCalculator.countSolvedThisWeek(dates: dates, now: now);
      expect(count, 3);
    });

    test('bestStreak is always >= currentStreak across mixed histories', () {
      final dates = [
        DateTime(2026, 11, 10),
        DateTime(2026, 11, 11),
        DateTime(2026, 11, 12),
        DateTime(2026, 11, 13),
        DateTime(2026, 11, 14),
        DateTime(2026, 11, 15),
        DateTime(2026, 11, 16), // 7-day best streak ending Nov 16
        DateTime(2026, 11, 19), // solved today after gap
      ];
      final res = StreakCalculator.calculateStreak(dates: dates, now: now);
      expect(res.currentStreak, 1);
      expect(res.bestStreak, 7);
      expect(res.bestStreak >= res.currentStreak, isTrue);
    });

    test(
        'displayStreak and daysInOrbit match computed currentStreak even when stale platformStreak exists',
        () {
      // Simulate Nov 17 last solve checked on Nov 28 (gap > 1 day)
      final nov28 = DateTime(2026, 11, 28, 12, 0);
      final nov11To17 = [
        for (int d = 11; d <= 17; d++) DateTime(2026, 11, d, 10, 0),
      ];
      final res =
          StreakCalculator.calculateStreak(dates: nov11To17, now: nov28);
      final stats = StreakStats(
        currentStreak: res.currentStreak,
        bestStreak: res.bestStreak,
        solvedToday: res.solvedToday,
        solvedThisWeek: 0,
        totalSolved: nov11To17.length,
        totalMinutes: 0,
        easyCount: nov11To17.length,
        mediumCount: 0,
        hardCount: 0,
        datesWithSolves: const {},
        platformStreak: 9, // stale synced value from connected account
      );

      expect(stats.currentStreak, 0);
      expect(stats.bestStreak, 7);
      expect(stats.displayStreak, 0);
      expect(stats.daysInOrbit, 0);
      expect(stats.bestStreak >= stats.currentStreak, isTrue);
    });
  });
}
