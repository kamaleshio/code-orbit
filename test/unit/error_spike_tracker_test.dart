import 'package:codeorbit/core/services/error_spike_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ErrorSpikeTracker (Item 23)', () {
    late ErrorSpikeTracker tracker;

    setUp(() {
      tracker = ErrorSpikeTracker(
        windowDuration: const Duration(minutes: 10),
        spikeThreshold: 5,
      );
    });

    test('does not report spike below threshold', () {
      final now = DateTime(2026, 6, 1, 12);
      for (var i = 0; i < 4; i++) {
        tracker.recordError(now.add(Duration(minutes: i)));
      }

      expect(
          tracker.errorCountInWindow(now.add(const Duration(minutes: 5))), 4);
      expect(tracker.hasSpike(now.add(const Duration(minutes: 5))), isFalse);
    });

    test('reports spike when threshold of 5 errors within 10 minutes is met',
        () {
      final now = DateTime(2026, 6, 1, 12);
      for (var i = 0; i < 5; i++) {
        tracker.recordError(now.add(Duration(minutes: i)));
      }

      expect(
          tracker.errorCountInWindow(now.add(const Duration(minutes: 6))), 5);
      expect(tracker.hasSpike(now.add(const Duration(minutes: 6))), isTrue);
    });

    test('prunes stale errors older than the 10-minute window', () {
      final t0 = DateTime(2026, 6, 1, 12);
      // 4 errors at t0
      for (var i = 0; i < 4; i++) {
        tracker.recordError(t0);
      }

      // Fast forward 11 minutes
      final t1 = t0.add(const Duration(minutes: 11));
      // 1 error at t1
      tracker.recordError(t1);

      // The 4 errors at t0 should have been pruned
      expect(tracker.errorCountInWindow(t1), 1);
      expect(tracker.hasSpike(t1), isFalse);
    });
  });
}
