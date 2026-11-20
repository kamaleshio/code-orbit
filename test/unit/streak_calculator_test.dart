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
  });
}
