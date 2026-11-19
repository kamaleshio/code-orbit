import 'package:codeorbit/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Single GROUP BY Aggregations (Item 2)', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());

      final now = DateTime(2026, 3, 15);
      await db.batch((batch) {
        batch.insertAll(db.activities, [
          ActivitiesCompanion.insert(
            id: '1',
            title: 'Problem 1',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            timeSpentMinutes: const Value(15),
            completionDate: now,
          ),
          ActivitiesCompanion.insert(
            id: '2',
            title: 'Problem 2',
            platform: 'LeetCode',
            topic: 'Graph',
            difficulty: 'Medium',
            timeSpentMinutes: const Value(30),
            completionDate: now,
          ),
          ActivitiesCompanion.insert(
            id: '3',
            title: 'Problem 3',
            platform: 'HackerRank',
            topic: 'Array',
            difficulty: 'Hard',
            timeSpentMinutes: const Value(45),
            completionDate: now,
          ),
          ActivitiesCompanion.insert(
            id: '4',
            title: 'Problem 4',
            platform: 'Codeforces',
            topic: 'DP',
            difficulty: 'Medium',
            timeSpentMinutes: const Value(20),
            completionDate: now,
          ),
        ]);
      });
    });

    tearDown(() async {
      await db.close();
    });

    test('computes difficulty splits and total minutes in single query',
        () async {
      final summary = await db.activityDao.getActivityStatsSummary();

      expect(summary.totalCount, 4);
      expect(summary.totalMinutes, 110);
      expect(summary.easyCount, 1);
      expect(summary.mediumCount, 2);
      expect(summary.hardCount, 1);
    });

    test('computes platform distribution via SQL GROUP BY', () async {
      final platforms = await db.activityDao.getPlatformDistribution();

      expect(platforms['LeetCode'], 2);
      expect(platforms['HackerRank'], 1);
      expect(platforms['Codeforces'], 1);
    });

    test('computes topic distribution via SQL GROUP BY', () async {
      final topics = await db.activityDao.getTopicDistribution();

      expect(topics['Array'], 2);
      expect(topics['Graph'], 1);
      expect(topics['DP'], 1);
    });
  });
}
