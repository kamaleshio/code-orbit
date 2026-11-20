import 'package:codeorbit/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Transactional Writes & Rollback (Item 37)', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('batch insert commits all records when no errors occur', () async {
      final entries = [
        ActivitiesCompanion.insert(
          id: 'tx-1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 1),
        ),
        ActivitiesCompanion.insert(
          id: 'tx-2',
          title: '3Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Medium',
          completionDate: DateTime(2026, 11, 2),
        ),
      ];

      await db.activityDao.insertActivitiesBatch(entries);

      final all = await db.activityDao.watchAllActivities().first;
      expect(all.length, equals(2));
      expect(all.map((a) => a.id), containsAll(['tx-1', 'tx-2']));
    });

    test('aborts transaction mid-execution and rolls back on failure',
        () async {
      final entries = [
        ActivitiesCompanion.insert(
          id: 'tx-valid',
          title: 'Valid Problem',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 1),
        ),
        // Duplicate primary key will cause a SQLite constraint failure
        ActivitiesCompanion.insert(
          id: 'tx-valid',
          title: 'Duplicate ID Problem',
          platform: 'LeetCode',
          topic: 'Graph',
          difficulty: 'Hard',
          completionDate: DateTime(2026, 11, 2),
        ),
      ];

      await expectLater(
        () => db.activityDao.insertActivitiesBatch(entries),
        throwsA(anything),
      );

      // Verify that tx-valid was NOT persisted due to transaction rollback
      final all = await db.activityDao.watchAllActivities().first;
      expect(all, isEmpty);
    });
  });
}
