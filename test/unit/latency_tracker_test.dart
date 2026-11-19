import 'package:codeorbit/core/services/latency_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LatencyTracker (Item 26)', () {
    late LatencyTracker tracker;

    setUp(() {
      tracker = LatencyTracker.instance;
      tracker.clear();
    });

    test('computes exact statistical percentiles on uniform distribution', () {
      // Feed values 1 through 100 ms
      for (var i = 1; i <= 100; i++) {
        tracker.record('db_query', i);
      }

      final summary = tracker.getSummary('db_query');
      expect(summary, isNotNull);
      expect(summary!.count, 100);
      expect(summary.minMs, 1);
      expect(summary.maxMs, 100);
      expect(summary.avgMs, 50.5);
      expect(summary.p50Ms, 51); // 99 * 0.50 = 49.5 -> index 50 -> value 51
      expect(summary.p90Ms, 90); // 99 * 0.90 = 89.1 -> index 89 -> value 90
      expect(summary.p95Ms, 95); // 99 * 0.95 = 94.05 -> index 94 -> value 95
      expect(summary.p99Ms, 99); // 99 * 0.99 = 98.01 -> index 98 -> value 99
    });

    test('caps rolling window to max 100 samples', () {
      for (var i = 1; i <= 150; i++) {
        tracker.record('test_op', i);
      }

      final summary = tracker.getSummary('test_op');
      expect(summary!.count, LatencyTracker.maxSamplesPerOp);
      expect(summary.minMs, 51);
      expect(summary.maxMs, 150);
    });

    test('measures synchronous and asynchronous execution durations',
        () async {
      final syncResult = tracker.measure('sync_op', () => 42 * 2);
      expect(syncResult, 84);

      final asyncResult = await tracker.measureAsync(
        'async_op',
        () => Future.delayed(const Duration(milliseconds: 15), () => 'orbit'),
      );
      expect(asyncResult, 'orbit');

      final asyncSummary = tracker.getSummary('async_op');
      expect(asyncSummary, isNotNull);
      expect(asyncSummary!.count, 1);
      expect(asyncSummary.p50Ms, greaterThanOrEqualTo(10));
    });
  });
}
