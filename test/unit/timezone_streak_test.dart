import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Timezone & Streak Consistency (Bug-proofing 7)', () {
    test('UTC timestamp late in the evening converts to local next day', () {
      // 2026-11-19 20:30 UTC -> in UTC+05:30 (Asia/Kolkata) is 2026-11-20 02:00
      final utcDate = DateTime.utc(2026, 11, 19, 20, 30);
      final localDate = utcDate.toLocal();

      final isoDate = StreakCalculator.toIsoDate(utcDate);
      expect(
        isoDate,
        StreakCalculator.toIsoDate(localDate),
        reason: 'toIsoDate must format using the local day boundary',
      );
    });

    test('streak calculation respects local day boundaries across UTC midnight',
        () {
      // User solved at 01:00 AM on Nov 20 local time (which was 19:30 PM Nov 19 UTC)
      // And solved at 23:00 PM on Nov 20 local time (which was 17:30 PM Nov 20 UTC)
      final localSolve1 = DateTime(2026, 11, 20, 1);
      final localSolve2 = DateTime(2026, 11, 20, 23);

      final now = DateTime(2026, 11, 20, 23, 30);

      final res = StreakCalculator.calculateStreak(
        dates: [localSolve1.toUtc(), localSolve2.toUtc()],
        now: now,
      );

      // Both belong to the same local day (Nov 20)
      expect(res.currentStreak, 1);
      expect(res.bestStreak, 1);
      expect(res.solvedToday, true);
    });

    test('consecutive days separated by UTC boundary form uninterrupted streak',
        () {
      // Solve 1: Nov 19 23:30 local (Nov 19 18:00 UTC)
      // Solve 2: Nov 20 00:30 local (Nov 19 19:00 UTC) - in UTC they are the SAME day, but in local they are 2 consecutive days!
      final day1Local = DateTime(2026, 11, 19, 23, 30);
      final day2Local = DateTime(2026, 11, 20, 0, 30);

      final now = DateTime(2026, 11, 20, 10);

      final res = StreakCalculator.calculateStreak(
        dates: [day1Local.toUtc(), day2Local.toUtc()],
        now: now,
      );

      expect(
        res.currentStreak,
        2,
        reason:
            'Consecutive local calendar days must count as 2-day streak even if both occurred on same UTC day',
      );
      expect(res.bestStreak, 2);
      expect(res.solvedToday, true);
    });
  });
}
