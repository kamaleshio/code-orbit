import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:codeorbit/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('ActivityDao', () {
    test('inserts and retrieves an activity by id', () async {
      final now = DateTime.now();
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'test-1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: now,
          problemUrl: const Value('https://leetcode.com/problems/two-sum'),
        ),
      );

      final retrieved = await db.activityDao.getActivityById('test-1');
      expect(retrieved, isNotNull);
      expect(retrieved!.title, 'Two Sum');
      expect(retrieved.platform, 'LeetCode');
      expect(retrieved.difficulty, 'Easy');
    });

    test('filters activities by platform and difficulty in SQL', () async {
      final now = DateTime.now();
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: '1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: now,
        ),
      );
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: '2',
          title: 'LRU Cache',
          platform: 'LeetCode',
          topic: 'Design',
          difficulty: 'Medium',
          completionDate: now,
        ),
      );
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: '3',
          title: 'Watermelon',
          platform: 'Codeforces',
          topic: 'Math',
          difficulty: 'Easy',
          completionDate: now,
        ),
      );

      // Filter by platform LeetCode
      final leetcodeResults = await db.activityDao.getFilteredActivities(
        platform: 'LeetCode',
      );
      expect(leetcodeResults.length, 2);

      // Filter by difficulty Easy
      final easyResults = await db.activityDao.getFilteredActivities(
        difficulty: 'Easy',
      );
      expect(easyResults.length, 2);

      // Search by title keyword
      final searchResults = await db.activityDao.getFilteredActivities(
        search: 'Cache',
      );
      expect(searchResults.length, 1);
      expect(searchResults.first.title, 'LRU Cache');
    });

    test('deletes an activity by id', () async {
      final now = DateTime.now();
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'del-1',
          title: 'Binary Tree Inorder',
          platform: 'LeetCode',
          topic: 'Tree',
          difficulty: 'Easy',
          completionDate: now,
        ),
      );

      final rowsDeleted = await db.activityDao.deleteActivity('del-1');
      expect(rowsDeleted, 1);

      final retrieved = await db.activityDao.getActivityById('del-1');
      expect(retrieved, isNull);
    });
  });

  group('ReminderSettingsDao', () {
    test('saves and reads reminder settings', () async {
      await db.reminderSettingsDao.saveSettings(
        const ReminderSettingsCompanion(
          isEnabled: Value(true),
          hour: Value(21),
          minute: Value(30),
          customMessage: Value('Keep your streak in orbit!'),
        ),
      );

      final settings = await db.reminderSettingsDao.getSettings();
      expect(settings, isNotNull);
      expect(settings!.isEnabled, isTrue);
      expect(settings.hour, 21);
      expect(settings.minute, 30);
    });
  });
}
