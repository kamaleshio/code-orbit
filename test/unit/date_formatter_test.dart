import 'package:flutter_test/flutter_test.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';

void main() {
  group('DateFormatter', () {
    test('isToday returns true for current date', () {
      expect(DateFormatter.isToday(DateTime.now()), isTrue);
    });

    test('isYesterday returns true for 24 hours ago date', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(DateFormatter.isYesterday(yesterday), isTrue);
    });

    test('relativeDate outputs Today and Yesterday correctly', () {
      final now = DateTime.now();
      expect(DateFormatter.relativeDate(now), 'Today');

      final yesterday = now.subtract(const Duration(days: 1));
      expect(DateFormatter.relativeDate(yesterday), 'Yesterday');
    });

    test('formatIso produces yyyy-MM-dd format', () {
      final testDate = DateTime(2026, 5, 14);
      expect(DateFormatter.formatIso(testDate), '2026-05-14');
    });
  });
}
