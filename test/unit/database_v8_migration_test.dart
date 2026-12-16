import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Database v8 Migration & CodeOrbitRepository', () {
    test(
      'migrates v5 DB (with raw tombstones, activities, notes, sketches) to v8 preserving all rows',
      () async {
        final tempDir =
            await Directory.systemTemp.createTemp('codeorbit_v8_mig_');
        final dbFile = File('${tempDir.path}/legacy_v5.db');
        addTearDown(() async {
          if (tempDir.existsSync()) {
            await tempDir.delete(recursive: true);
          }
        });

        var seeded = false;
        final executor = NativeDatabase(
          dbFile,
          setup: (rawDb) {
            if (seeded) return;
            seeded = true;
            // Replicate v5 schema including raw-SQL tombstones table found in backups
            rawDb.execute('''
              CREATE TABLE activities (
                id TEXT PRIMARY KEY NOT NULL,
                title TEXT NOT NULL,
                platform TEXT NOT NULL,
                topic TEXT NOT NULL,
                difficulty TEXT NOT NULL,
                problem_url TEXT,
                completion_date INTEGER NOT NULL,
                notes TEXT,
                time_spent_minutes INTEGER,
                created_at INTEGER NOT NULL DEFAULT 0,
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
                last_pushed_content_hash TEXT
              );
            ''');
            rawDb.execute('''
              CREATE TABLE reminder_settings (
                id TEXT PRIMARY KEY NOT NULL,
                is_enabled INTEGER NOT NULL DEFAULT 1,
                hour INTEGER NOT NULL DEFAULT 20,
                minute INTEGER NOT NULL DEFAULT 0,
                days_of_week TEXT NOT NULL DEFAULT '1,2,3,4,5,6,7',
                streak_reminder_enabled INTEGER NOT NULL DEFAULT 1,
                weekly_goal INTEGER NOT NULL DEFAULT 5,
                updated_at INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              CREATE TABLE connected_accounts (
                id TEXT PRIMARY KEY NOT NULL,
                platform TEXT NOT NULL,
                username TEXT NOT NULL,
                mode TEXT NOT NULL DEFAULT 'public',
                status TEXT NOT NULL DEFAULT 'connected',
                last_sync_at INTEGER,
                last_error_code TEXT,
                last_error_message TEXT,
                imported_count INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT 0,
                platform_total_solved INTEGER,
                platform_easy_count INTEGER,
                platform_medium_count INTEGER,
                platform_hard_count INTEGER,
                platform_streak INTEGER,
                platform_active_days INTEGER
              );
            ''');
            rawDb.execute('''
              CREATE TABLE scratchpad_notes (
                problem_slug TEXT PRIMARY KEY NOT NULL,
                content TEXT NOT NULL,
                updated_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute('''
              CREATE TABLE sketches (
                id TEXT PRIMARY KEY NOT NULL,
                problem_slug TEXT NOT NULL,
                name TEXT NOT NULL,
                strokes_json TEXT NOT NULL,
                thumbnail_path TEXT,
                created_at INTEGER NOT NULL,
                updated_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute('''
              CREATE TABLE topic_notes (
                topic TEXT PRIMARY KEY NOT NULL,
                content TEXT NOT NULL,
                updated_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute('''
              CREATE TABLE user_templates (
                id TEXT PRIMARY KEY NOT NULL,
                name TEXT NOT NULL,
                topic TEXT NOT NULL,
                language TEXT NOT NULL,
                code TEXT NOT NULL,
                is_default INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL,
                updated_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute('''
              CREATE TABLE repo_settings (
                id TEXT PRIMARY KEY NOT NULL,
                repo_owner TEXT NOT NULL DEFAULT '',
                repo_name TEXT NOT NULL DEFAULT '',
                default_branch TEXT NOT NULL DEFAULT 'main',
                sync_folder TEXT NOT NULL DEFAULT 'solutions',
                use_difficulty_folders INTEGER NOT NULL DEFAULT 1,
                use_language_folders INTEGER NOT NULL DEFAULT 0,
                use_timestamp_filenames INTEGER NOT NULL DEFAULT 0,
                commit_message_template TEXT NOT NULL DEFAULT '{platform} {number} {problem} - Code Orbit',
                repeat_solve_policy TEXT NOT NULL DEFAULT 'update_all',
                sync_readme INTEGER NOT NULL DEFAULT 1,
                sync_notes_and_sketches INTEGER NOT NULL DEFAULT 1,
                updated_at INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              CREATE TABLE tombstones (
                id TEXT PRIMARY KEY NOT NULL,
                entity_type TEXT NOT NULL,
                entity_id TEXT NOT NULL,
                title TEXT NOT NULL,
                payload TEXT NOT NULL,
                deleted_at INTEGER NOT NULL,
                platform TEXT,
                external_id TEXT,
                slug TEXT,
                is_permanent INTEGER NOT NULL DEFAULT 0
              );
            ''');

            final ts =
                DateTime.utc(2026, 5, 1, 10).millisecondsSinceEpoch ~/ 1000;
            rawDb.execute('''
              INSERT INTO activities (
                id, title, platform, topic, difficulty, problem_url,
                completion_date, notes, created_at,
                source, external_id, slug, solved_at, language, solution_code,
                github_sync_state, github_commit_sha, last_pushed_content_hash
              ) VALUES (
                'act-1', 'Two Sum', 'LeetCode', 'Array', 'Easy',
                'https://leetcode.com/problems/two-sum/', $ts, 'Use map', $ts,
                'manual', '1', 'two-sum', $ts, 'python3', 'def twoSum(): pass',
                'pushed', 'sha123', 'hash123'
              );
            ''');
            rawDb.execute('''
              INSERT INTO activities (
                id, title, platform, topic, difficulty, problem_url,
                completion_date, notes, created_at,
                source, external_id, slug, solved_at, language, solution_code
              ) VALUES (
                'act-2', 'Valid Anagram', 'LeetCode', 'String', 'Easy',
                'https://leetcode.com/problems/valid-anagram/', $ts, '', $ts,
                'leetcode', '242', 'valid-anagram', $ts, 'dart', NULL
              );
            ''');
            rawDb.execute('''
              INSERT INTO scratchpad_notes (problem_slug, content, updated_at)
              VALUES ('valid-anagram', 'Count frequencies', $ts);
            ''');
            rawDb.execute('''
              INSERT INTO sketches (id, problem_slug, name, strokes_json, created_at, updated_at)
              VALUES ('sk-1', 'valid-anagram', 'diagram', '[{"points":[]}]', $ts, $ts);
            ''');
            rawDb.execute('''
              INSERT INTO connected_accounts (id, platform, username, last_sync_at, created_at, updated_at)
              VALUES ('ca-1', 'leetcode', 'tester', $ts, $ts, $ts);
            ''');
            rawDb.execute('PRAGMA user_version = 5;');
          },
        );

        final db = AppDatabase.forTesting(executor);
        addTearDown(db.close);

        // Verify legacy rows survived untouched
        final legacyActivities = await db.activityDao.getAllActivities();
        expect(legacyActivities, hasLength(2));

        // Verify normalized v8 tables were created and backfilled cleanly
        final problems = await db.foundationDao.watchAllProblems().first;
        expect(problems, hasLength(2));

        final solves = await db.foundationDao.getAllSolveRecords();
        expect(solves, hasLength(2));

        final twoSum =
            await db.foundationDao.getSolveRecord('leetcode::1', 'python3');
        expect(twoSum, isNotNull);
        expect(twoSum!.code, 'def twoSum(): pass');
        expect(twoSum.codeSource, 'manual');

        final twoSumPush = await db.foundationDao.getGitHubPushState(twoSum.id);
        expect(twoSumPush?.status, 'pushed');
        expect(twoSumPush?.lastPushedSha, 'sha123');

        final anagram =
            await db.foundationDao.getSolveRecord('leetcode::242', 'dart');
        expect(anagram, isNotNull);
        expect(anagram!.code, isNull);
        expect(anagram.codeSource, 'none');
        expect(anagram.notes, 'Count frequencies');
        expect(anagram.sketch, '[{"points":[]}]');

        final syncState = await db.foundationDao.getSyncState('leetcode');
        expect(syncState?.lastSuccessAt, isNotNull);

        // Verify raw tombstones table survived and gained `reason` column
        final tombstoneCols =
            await db.customSelect('PRAGMA table_info(tombstones);').get();
        expect(
          tombstoneCols.any((r) => r.data['name'] == 'reason'),
          isTrue,
        );
      },
    );

    test(
      'CodeOrbitRepository enforces unique keys and preserves manual/non-empty local code & notes on empty remote update',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = CodeOrbitRepository(db);

        // 1. User writes manual solution + note
        await repo.upsertProblemAndSolve(
          platform: 'LeetCode',
          platformProblemId: '1',
          titleSlug: 'two-sum',
          title: 'Two Sum',
          difficulty: 'Easy',
          topics: const ['Array', 'Hash Table'],
          solvedAt: DateTime.utc(2026, 6, 1, 12),
          language: 'python3',
          code: 'class Solution:\n  def twoSum(self): return [0, 1]',
          notes: 'O(n) hash map',
          isManualEdit: true,
        );

        // 2. Subsequent remote Tier-1 sync lacks code and notes
        await repo.upsertProblemAndSolve(
          platform: 'leetcode',
          platformProblemId: '1',
          titleSlug: 'two-sum',
          title: 'Two Sum',
          difficulty: 'Easy',
          solvedAt: DateTime.utc(2026, 6, 2, 12),
          language: 'python3',
          code: null,
          codeSource: 'none',
          notes: null,
          isManualEdit: false,
        );

        final problems = await db.foundationDao.watchAllProblems().first;
        final solves = await db.foundationDao.getAllSolveRecords();
        expect(problems, hasLength(1));
        expect(solves, hasLength(1));
        expect(
          solves.first.code,
          'class Solution:\n  def twoSum(self): return [0, 1]',
        );
        expect(solves.first.codeSource, 'manual');
        expect(solves.first.notes, 'O(n) hash map');

        // 3. Even if remote returns a different snippet later, manual edit wins
        await repo.upsertProblemAndSolve(
          platform: 'leetcode',
          platformProblemId: '1',
          titleSlug: 'two-sum',
          title: 'Two Sum',
          solvedAt: DateTime.utc(2026, 6, 3, 12),
          language: 'python3',
          code: '# remote overwrite attempt',
          codeSource: 'remote',
          isManualEdit: false,
        );
        final afterRemote = await db.foundationDao.getAllSolveRecords();
        expect(
          afterRemote.first.code,
          'class Solution:\n  def twoSum(self): return [0, 1]',
        );

        // 4. Separate language creates distinct solve record without colliding
        await repo.upsertProblemAndSolve(
          platform: 'leetcode',
          platformProblemId: '1',
          titleSlug: 'two-sum',
          title: 'Two Sum',
          solvedAt: DateTime.utc(2026, 6, 4, 12),
          language: 'cpp',
          code: 'class Solution {};',
          codeSource: 'remote',
        );
        final bothLangs = await db.foundationDao.getAllSolveRecords();
        expect(bothLangs, hasLength(2));
      },
    );
  });
}
