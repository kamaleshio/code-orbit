import 'dart:async';
import 'dart:collection';

/// Immutable statistical summary of recorded latencies.
class LatencySummary {
  const LatencySummary({
    required this.operation,
    required this.count,
    required this.minMs,
    required this.maxMs,
    required this.avgMs,
    required this.p50Ms,
    required this.p90Ms,
    required this.p95Ms,
    required this.p99Ms,
  });

  final String operation;
  final int count;
  final int minMs;
  final int maxMs;
  final double avgMs;
  final int p50Ms;
  final int p90Ms;
  final int p95Ms;
  final int p99Ms;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'operation': operation,
        'count': count,
        'minMs': minMs,
        'maxMs': maxMs,
        'avgMs': avgMs,
        'p50Ms': p50Ms,
        'p90Ms': p90Ms,
        'p95Ms': p95Ms,
        'p99Ms': p99Ms,
      };
}

/// Rolling window latency tracker for DB operations, aggregations, and screen rendering.
class LatencyTracker {
  LatencyTracker._();
  static final LatencyTracker instance = LatencyTracker._();

  static const int maxSamplesPerOp = 100;
  final Map<String, DoubleLinkedQueue<int>> _samples = {};

  void record(String operation, int durationMs) {
    final queue = _samples.putIfAbsent(
      operation,
      DoubleLinkedQueue<int>.new,
    );
    if (queue.length >= maxSamplesPerOp) {
      queue.removeFirst();
    }
    queue.addLast(durationMs);
  }

  T measure<T>(String operation, T Function() action) {
    final sw = Stopwatch()..start();
    try {
      return action();
    } finally {
      sw.stop();
      record(operation, sw.elapsedMilliseconds);
    }
  }

  Future<T> measureAsync<T>(
    String operation,
    Future<T> Function() action,
  ) async {
    final sw = Stopwatch()..start();
    try {
      return await action();
    } finally {
      sw.stop();
      record(operation, sw.elapsedMilliseconds);
    }
  }

  LatencySummary? getSummary(String operation) {
    final queue = _samples[operation];
    if (queue == null || queue.isEmpty) return null;

    final sorted = queue.toList()..sort();
    final count = sorted.length;
    final min = sorted.first;
    final max = sorted.last;
    final sum = sorted.fold<int>(0, (acc, val) => acc + val);
    final avg = sum / count;

    int percentile(double p) {
      final index = ((count - 1) * p).round();
      return sorted[index];
    }

    return LatencySummary(
      operation: operation,
      count: count,
      minMs: min,
      maxMs: max,
      avgMs: double.parse(avg.toStringAsFixed(2)),
      p50Ms: percentile(0.50),
      p90Ms: percentile(0.90),
      p95Ms: percentile(0.95),
      p99Ms: percentile(0.99),
    );
  }

  Map<String, LatencySummary> getAllSummaries() {
    final result = <String, LatencySummary>{};
    for (final op in _samples.keys) {
      final summary = getSummary(op);
      if (summary != null) {
        result[op] = summary;
      }
    }
    return result;
  }

  void clear() {
    _samples.clear();
  }
}
