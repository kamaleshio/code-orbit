import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Benchmark - 10,000 rows indexed query time and EXPLAIN QUERY PLAN',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final baseDate = DateTime(2026, 1, 1);
    final platforms = ['LeetCode', 'HackerRank', 'Codeforces', 'CodeChef'];
    final topics = ['Array', 'Dynamic Programming', 'Graph', 'Tree', 'String'];
    final difficulties = ['Easy', 'Medium', 'Hard'];

    // 1. Insert 10,000 rows in batches
    final stopwatchInsert = Stopwatch()..start();
    await db.batch((batch) {
      final entries = <ActivitiesCompanion>[];
      for (var i = 0; i < 10000; i++) {
        entries.add(
          ActivitiesCompanion.insert(
            id: 'bench-$i',
            title: 'Problem $i',
            platform: platforms[i % platforms.length],
            topic: topics[i % topics.length],
            difficulty: difficulties[i % difficulties.length],
            completionDate: baseDate.add(Duration(hours: i)),
          ),
        );
        if (entries.length >= 1000) {
          batch.insertAll(db.activities, entries);
          entries.clear();
        }
      }
      if (entries.isNotEmpty) {
        batch.insertAll(db.activities, entries);
      }
    });
    stopwatchInsert.stop();

    // 2. Query Explain Query Plan to verify index usage (Item 1)
    final explainResult = await db.customSelect(
      'EXPLAIN QUERY PLAN SELECT * FROM activities WHERE platform = ? AND difficulty = ? AND completion_date >= ? ORDER BY completion_date DESC',
      variables: [
        Variable<String>('LeetCode'),
        Variable<String>('Medium'),
        Variable<DateTime>(DateTime(2026, 6, 1)),
      ],
    ).get();

    final plan = explainResult.map((row) => row.data.toString()).join('\n');
    stdout.writeln('OPTIMIZED_EXPLAIN_PLAN:\n$plan');

    // Confirm that query plan uses an index
    final usesIndex = plan.contains('USING INDEX') ||
        plan.contains('USING COVERING INDEX') ||
        plan.contains('idx_activities');
    expect(
      usesIndex,
      isTrue,
      reason: 'Query must use SQLite indexes rather than table scan',
    );

    // 3. Measure query latency across 20 iterations
    final latencies = <int>[];
    for (var i = 0; i < 20; i++) {
      final sw = Stopwatch()..start();
      final results = await db.activityDao.getFilteredActivities(
        platform: 'LeetCode',
        difficulty: 'Medium',
        startDate: DateTime(2026, 6, 1),
      );
      sw.stop();
      expect(results, isNotEmpty);
      latencies.add(sw.elapsedMicroseconds);
    }

    latencies.sort();
    final p50 = latencies[latencies.length ~/ 2] / 1000.0;
    final p95 = latencies[(latencies.length * 0.95).toInt()] / 1000.0;
    final min = latencies.first / 1000.0;
    final max = latencies.last / 1000.0;

    stdout.writeln(
      'OPTIMIZED_10K_QUERY_BENCHMARK: insert=${stopwatchInsert.elapsedMilliseconds}ms, min=${min}ms, p50=${p50}ms, p95=${p95}ms, max=${max}ms',
    );
  });
}
