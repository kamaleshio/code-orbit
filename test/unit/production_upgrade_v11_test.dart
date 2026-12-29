import 'package:codeorbit/core/constants/developer_config.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/url_validator.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Schema v11 Migration & Persistent Streak State', () {
    test('v10 -> v11 migration creates streak_state and backfills streak data',
        () async {
      final now = DateTime.now();
      final todaySec = DateTime(now.year, now.month, now.day, 12, 0)
              .millisecondsSinceEpoch ~/
          1000;
      final yestSec = DateTime(now.year, now.month, now.day, 12, 0)
              .subtract(const Duration(days: 1))
              .millisecondsSinceEpoch ~/
          1000;
      final old1Sec = DateTime(now.year, now.month, now.day, 12, 0)
              .subtract(const Duration(days: 10))
              .millisecondsSinceEpoch ~/
          1000;

      final executor = NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE activities (
              id TEXT PRIMARY KEY NOT NULL,
              title TEXT NOT NULL,
              platform TEXT NOT NULL,
              topic TEXT NOT NULL,
              difficulty TEXT NOT NULL,
              completion_date INTEGER NOT NULL,
              problem_url TEXT,
              notes TEXT,
              time_spent_minutes INTEGER,
              source TEXT NOT NULL DEFAULT 'manual',
              external_id TEXT,
              problem_number TEXT,
              slug TEXT,
              solved_at INTEGER,
              language TEXT,
              runtime_ms INTEGER,
              runtime_percentile REAL,
              memory_bytes INTEGER,
              memory_percentile REAL,
              tags TEXT,
              solution_code TEXT,
              github_sync_state TEXT NOT NULL DEFAULT 'none',
              github_path TEXT,
              github_commit_sha TEXT,
              last_pushed_content_hash TEXT,
              first_accepted_at INTEGER,
              github_commit_url TEXT,
              canonical_key TEXT
            );
          ''');
          rawDb.execute('''
            INSERT INTO activities (id, title, platform, topic, difficulty, completion_date, canonical_key)
            VALUES
              ('a1', 'Two Sum', 'LeetCode', 'Array', 'Easy', $todaySec, 'leetcode::two-sum'),
              ('a2', '3Sum', 'LeetCode', 'Array', 'Medium', $yestSec, 'leetcode::3sum'),
              ('a3', 'Binary Search', 'LeetCode', 'Binary Search', 'Easy', $old1Sec, 'leetcode::binary-search');
          ''');
          rawDb.execute('PRAGMA user_version = 10;');
        },
      );

      final db = AppDatabase.forTesting(executor);
      addTearDown(db.close);

      expect(db.schemaVersion, 11);
      final persisted = await db.getPersistedStreakState();
      expect(persisted.currentStreak, 2);
      expect(persisted.longestStreak, 2);
      expect(persisted.totalActiveDays, 3);
      expect(persisted.solvedToday, isTrue);
      expect(persisted.lastActiveDate, isNotNull);
    });

    test(
        'persisted streak stays idempotent on duplicate imports and recalculates on delete',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, 10, 0);
      final yesterday = today.subtract(const Duration(days: 1));
      final twoDaysAgo = today.subtract(const Duration(days: 2));

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'p1',
          title: 'Valid Parentheses',
          platform: 'LeetCode',
          topic: 'Stack',
          difficulty: 'Easy',
          completionDate: today,
          slug: const Value('valid-parentheses'),
          canonicalKey: const Value('leetcode::valid-parentheses'),
        ),
      );
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'p2',
          title: 'Merge Intervals',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Medium',
          completionDate: yesterday,
          slug: const Value('merge-intervals'),
          canonicalKey: const Value('leetcode::merge-intervals'),
        ),
      );

      var persisted = await db.getPersistedStreakState();
      expect(persisted.currentStreak, 2);
      expect(persisted.totalActiveDays, 2);

      // Duplicate re-import must NOT inflate streak or active days.
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'p1_dup',
          title: 'Valid Parentheses',
          platform: 'LeetCode',
          topic: 'Stack',
          difficulty: 'Easy',
          completionDate: today,
          slug: const Value('valid-parentheses'),
          canonicalKey: const Value('leetcode::valid-parentheses'),
        ),
      );

      persisted = await db.getPersistedStreakState();
      expect(persisted.currentStreak, 2);
      expect(persisted.totalActiveDays, 2);

      // Historical solve added afterwards extends streak cleanly to 3.
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'p3',
          title: 'Climbing Stairs',
          platform: 'LeetCode',
          topic: 'DP',
          difficulty: 'Easy',
          completionDate: twoDaysAgo,
          slug: const Value('climbing-stairs'),
          canonicalKey: const Value('leetcode::climbing-stairs'),
        ),
      );

      persisted = await db.getPersistedStreakState();
      expect(persisted.currentStreak, 3);
      expect(persisted.longestStreak, 3);
      expect(persisted.totalActiveDays, 3);

      // Deleting middle day recalculates streak cleanly to 1 today / best 1.
      await db.activityDao.deleteActivity('p2');
      persisted = await db.getPersistedStreakState();
      expect(persisted.currentStreak, 1);
      expect(persisted.longestStreak, 1);
      expect(persisted.totalActiveDays, 2);
    });
  });

  group('StreakCalculator Total Active Days & Historical Summary', () {
    test('tracks totalActiveDays and historical longest run accurately', () {
      final dates = [
        DateTime(2026, 3, 1, 9, 0),
        DateTime(2026, 3, 2, 10, 0),
        DateTime(2026, 3, 3, 11, 0),
        DateTime(2026, 3, 8, 8, 0), // DST spring-forward boundary in US
        DateTime(2026, 3, 9, 23, 30),
      ];
      final res = StreakCalculator.calculateStreak(
        dates: dates,
        now: DateTime(2026, 3, 9, 23, 59),
      );
      expect(res.currentStreak, 2);
      expect(res.bestStreak, 3);
      expect(res.totalActiveDays, 5);

      final summary = StreakCalculator.historicalSummary(dates: dates);
      expect(summary.longestStart, DateTime.utc(2026, 3, 1));
      expect(summary.longestEnd, DateTime.utc(2026, 3, 3));
      expect(summary.lastActive, DateTime.utc(2026, 3, 9));
    });
  });

  group('Manual Platform Profile Linking & Developer Config', () {
    test('CodeChef & HackerRank link honestly without scraping or fake sync',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final engine = SyncEngine(db: db);

      final invalid = await engine.connectManualProfile(
        platform: 'codechef',
        username: '!',
      );
      expect(invalid.success, isFalse);

      final ccRes = await engine.connectManualProfile(
        platform: 'codechef',
        username: 'kamalesh_cc',
      );
      expect(ccRes.success, isTrue);

      final hrRes = await engine.connectManualProfile(
        platform: 'hackerrank',
        username: 'kamalesh_hr',
      );
      expect(hrRes.success, isTrue);

      final ccAcct =
          await db.connectedAccountDao.getAccountByPlatform('codechef');
      expect(ccAcct, isNotNull);
      expect(ccAcct!.mode, 'manual_only');
      expect(ccAcct.status, 'linked');

      // Calling syncAccount skips remote scraping safely without error.
      final syncRes = await engine.syncAccount(platform: 'codechef');
      expect(syncRes.success, isTrue);
      expect(syncRes.importedCount, 0);
      expect(syncRes.error, isNull);
    });

    test('DeveloperConfig exposes verified HTTPS URLs for Kamalesh', () {
      expect(kDeveloperInfo.name, 'Kamalesh');
      expect(UrlValidator.isValidWebUrl(kDeveloperInfo.githubUrl), isTrue);
      expect(UrlValidator.isValidWebUrl(kDeveloperInfo.linkedinUrl), isTrue);
      expect(UrlValidator.isValidWebUrl(kDeveloperInfo.repositoryUrl), isTrue);
      expect(
          UrlValidator.isValidWebUrl(kDeveloperInfo.forkRepositoryUrl), isTrue);
      expect(UrlValidator.isValidWebUrl(kDeveloperInfo.contributeUrl), isTrue);
      expect(
        kDeveloperInfo.repositoryUrl,
        'https://github.com/kamaleshio/code-orbit',
      );
    });
  });
}
