import 'package:codeorbit/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Keyset Pagination (Item 10)', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());

      // Insert 75 test activities with descending timestamps
      final baseDate = DateTime(2026, 6, 1, 12);
      await db.batch((batch) {
        final entries = <ActivitiesCompanion>[];
        for (var i = 0; i < 75; i++) {
          entries.add(
            ActivitiesCompanion.insert(
              id: 'item-$i',
              title: 'Problem $i',
              platform: i.isEven ? 'LeetCode' : 'HackerRank',
              topic: 'Array',
              difficulty: 'Medium',
              completionDate: baseDate.subtract(Duration(hours: i)),
            ),
          );
        }
        batch.insertAll(db.activities, entries);
      });
    });

    tearDown(() async {
      await db.close();
    });

    test('retrieves first page of 30 items without cursor', () async {
      final page1 = await db.activityDao.getPagedActivities(limit: 30);
      expect(page1.length, 30);
      expect(page1.first.id, 'item-0');
      expect(page1.last.id, 'item-29');
    });

    test('retrieves subsequent page via keyset (lastDate + lastId)', () async {
      final page1 = await db.activityDao.getPagedActivities(limit: 30);
      final last1 = page1.last;

      final page2 = await db.activityDao.getPagedActivities(
        limit: 30,
        lastDate: last1.completionDate,
        lastId: last1.id,
      );

      expect(page2.length, 30);
      expect(page2.first.id, 'item-30');
      expect(page2.last.id, 'item-59');

      // Verify no overlap between page 1 and page 2
      final page1Ids = page1.map((e) => e.id).toSet();
      for (final item in page2) {
        expect(page1Ids.contains(item.id), isFalse);
      }

      // Page 3: remaining 15 items
      final last2 = page2.last;
      final page3 = await db.activityDao.getPagedActivities(
        limit: 30,
        lastDate: last2.completionDate,
        lastId: last2.id,
      );
      expect(page3.length, 15);
      expect(page3.first.id, 'item-60');
      expect(page3.last.id, 'item-74');
    });

    test('keyset pagination works with filter criteria', () async {
      final leetcodePage = await db.activityDao.getPagedActivities(
        limit: 20,
        platform: 'LeetCode',
      );
      expect(leetcodePage.length, 20);
      for (final item in leetcodePage) {
        expect(item.platform, 'LeetCode');
      }
    });
  });
}
