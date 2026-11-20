import 'package:codeorbit/core/utils/friday_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FridayGuard (Item 40: Never Deploy on Friday)', () {
    const guard = FridayGuard(); // Default Asia/Kolkata (+05:30)

    test('permits deployment on non-Friday days (e.g., Thursday)', () {
      final thursday = DateTime.utc(2026, 11, 19, 10, 0); // Thursday 15:30 IST
      final result = guard.checkDeploy(now: thursday);

      expect(result.isAllowed, isTrue);
      expect(result.isOverridden, isFalse);
      expect(result.reason, contains('not Friday'));
    });

    test('permits deployment on non-Friday days (e.g., Saturday)', () {
      final saturday = DateTime.utc(2026, 11, 21, 10, 0); // Saturday 15:30 IST
      final result = guard.checkDeploy(now: saturday);

      expect(result.isAllowed, isTrue);
      expect(result.isOverridden, isFalse);
    });

    test('blocks deployment on Friday when no override reason provided', () {
      final friday = DateTime.utc(2026, 11, 20, 10, 0); // Friday 15:30 IST
      final result = guard.checkDeploy(now: friday);

      expect(result.isAllowed, isFalse);
      expect(result.isOverridden, isFalse);
      expect(result.reason, contains('BLOCKED'));
    });

    test(
        'authorizes Friday deployment when written override reason is provided',
        () {
      final friday = DateTime.utc(2026, 11, 20, 10, 0);
      final result = guard.checkDeploy(
        now: friday,
        overrideReason: 'Critical security vulnerability patch CVE-2026-9999',
      );

      expect(result.isAllowed, isTrue);
      expect(result.isOverridden, isTrue);
      expect(result.reason, contains('CVE-2026-9999'));
    });

    test('handles timezone boundary (Thursday night UTC becomes Friday in IST)',
        () {
      // 2026-11-19 19:00 UTC + 5:30 = 2026-11-20 00:30 IST (Friday morning!)
      final thursdayNightUtc = DateTime.utc(2026, 11, 19, 19, 0);
      final result = guard.checkDeploy(now: thursdayNightUtc);

      expect(result.isAllowed, isFalse);
      expect(result.reason, contains('BLOCKED'));
    });

    test('custom timezone offset can be configured', () {
      const utcGuard = FridayGuard(timeZoneOffset: Duration.zero);
      final thursdayNightUtc = DateTime.utc(2026, 11, 19, 19, 0);
      final result = utcGuard.checkDeploy(now: thursdayNightUtc);

      expect(result.isAllowed, isTrue);
    });
  });
}
