import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Database v8 -> v9 Migration & Duplicate Reconciliation', () {
    test(
      'migrates v8 DB with duplicate LeetCode rows, merges best code/notes/timestamps, preserves practice events and legacy reminders',
      () async {
        final tempDir =
            await Directory.systemTemp.createTemp('codeorbit_v9_mig_');
        final dbFile = File('${tempDir.path}/legacy_v8.db');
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
                first_accepted_at INTEGER,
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
                github_commit_url TEXT,
                last_pushed_content_hash TEXT
              );
            ''');
            rawDb.execute('''
              CREATE TABLE reminder_settings (
                id TEXT PRIMARY KEY NOT NULL,
                is_enabled INTEGER NOT NULL DEFAULT 1,
                hour INTEGER NOT NULL DEFAULT 20,
                minute INTEGER NOT NULL DEFAULT 30,
                days_of_week TEXT NOT NULL DEFAULT '1,2,3,4,5',
                streak_reminder_enabled INTEGER NOT NULL DEFAULT 1,
                weekly_goal INTEGER NOT NULL DEFAULT 5,
                custom_message TEXT,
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
                last_synced_submission_id TEXT,
                last_sync_added_count INTEGER NOT NULL DEFAULT 0,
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
                content TEXT NOT NULL DEFAULT '',
                updated_at INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              CREATE TABLE sketches (
                id TEXT PRIMARY KEY NOT NULL,
                problem_slug TEXT NOT NULL DEFAULT '',
                name TEXT NOT NULL DEFAULT 'Sketch 1',
                sort_order INTEGER NOT NULL DEFAULT 0,
                svg_data TEXT NOT NULL DEFAULT '',
                updated_at INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              CREATE TABLE repo_settings (
                id TEXT PRIMARY KEY NOT NULL,
                repo_owner TEXT NOT NULL DEFAULT '',
                repo_name TEXT NOT NULL DEFAULT '',
                default_branch TEXT NOT NULL DEFAULT 'main',
                is_private INTEGER NOT NULL DEFAULT 0,
                auto_push_on_solve INTEGER NOT NULL DEFAULT 1,
                sync_folder TEXT NOT NULL DEFAULT 'solutions',
                use_difficulty_folders INTEGER NOT NULL DEFAULT 1,
                use_language_folders INTEGER NOT NULL DEFAULT 0,
                sync_readme INTEGER NOT NULL DEFAULT 1,
                use_timestamp_filenames INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              CREATE TABLE topic_notes (
                topic TEXT PRIMARY KEY NOT NULL,
                content TEXT NOT NULL DEFAULT '',
                updated_at INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              CREATE TABLE user_templates (
                id TEXT PRIMARY KEY NOT NULL,
                topic TEXT NOT NULL,
                language TEXT NOT NULL,
                template_name TEXT NOT NULL,
                code TEXT NOT NULL DEFAULT '',
                is_default INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              CREATE TABLE stone_states (
                stone_id TEXT PRIMARY KEY NOT NULL,
                is_unlocked INTEGER NOT NULL DEFAULT 0,
                is_equipped INTEGER NOT NULL DEFAULT 0,
                unlocked_at INTEGER
              );
            ''');
            rawDb.execute('''
              CREATE TABLE badge_states (
                badge_id TEXT PRIMARY KEY NOT NULL,
                is_earned INTEGER NOT NULL DEFAULT 0,
                earned_at INTEGER
              );
            ''');
            rawDb.execute('''
              CREATE TABLE exo_states (
                exo_id TEXT PRIMARY KEY NOT NULL,
                is_unlocked INTEGER NOT NULL DEFAULT 0,
                unlocked_at INTEGER
              );
            ''');
            rawDb.execute('''
              CREATE TABLE problems (
                id TEXT PRIMARY KEY NOT NULL,
                platform TEXT NOT NULL,
                platform_problem_id TEXT NOT NULL,
                title_slug TEXT NOT NULL,
                title TEXT NOT NULL,
                difficulty TEXT NOT NULL DEFAULT 'Unknown',
                topics TEXT NOT NULL DEFAULT '[]',
                url TEXT,
                metadata_synced_at INTEGER
              );
            ''');
            rawDb.execute('''
              CREATE UNIQUE INDEX idx_problems_platform_pid
              ON problems (platform, platform_problem_id);
            ''');
            rawDb.execute('''
              CREATE TABLE solve_records (
                id TEXT PRIMARY KEY NOT NULL,
                problem_id TEXT NOT NULL,
                problem_key TEXT NOT NULL,
                solved_at INTEGER NOT NULL,
                first_accepted_at INTEGER,
                language TEXT NOT NULL DEFAULT 'unknown',
                code TEXT,
                code_source TEXT NOT NULL DEFAULT 'none',
                code_locally_edited_at INTEGER,
                notes TEXT,
                sketch TEXT,
                runtime_ms INTEGER,
                memory_bytes INTEGER,
                updated_at INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              CREATE UNIQUE INDEX idx_solve_records_problem_lang
              ON solve_records (problem_key, language);
            ''');
            rawDb.execute('''
              CREATE TABLE github_push_state (
                solve_record_id TEXT PRIMARY KEY NOT NULL,
                last_pushed_sha TEXT,
                last_pushed_content_hash TEXT,
                last_pushed_at INTEGER,
                status TEXT NOT NULL DEFAULT 'pending',
                last_error TEXT
              );
            ''');
            rawDb.execute('''
              CREATE TABLE sync_state (
                source TEXT PRIMARY KEY NOT NULL,
                last_attempt_at INTEGER,
                last_success_at INTEGER,
                cursor TEXT,
                status TEXT NOT NULL DEFAULT 'idle',
                last_error_class TEXT,
                last_error_message TEXT
              );
            ''');
            rawDb.execute('''
              CREATE TABLE retry_queue (
                id TEXT PRIMARY KEY NOT NULL,
                operation_type TEXT NOT NULL,
                target_id TEXT NOT NULL,
                payload_json TEXT NOT NULL,
                attempt_count INTEGER NOT NULL DEFAULT 0,
                next_retry_at INTEGER NOT NULL,
                last_error TEXT,
                created_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute('''
              CREATE TABLE problem_catalog (
                slug TEXT PRIMARY KEY NOT NULL,
                problem_number TEXT,
                title TEXT NOT NULL,
                difficulty TEXT NOT NULL DEFAULT 'Medium',
                topics TEXT NOT NULL DEFAULT '[]',
                cached_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute('''
              CREATE TABLE recommendation_history (
                id TEXT PRIMARY KEY NOT NULL,
                slug TEXT NOT NULL,
                title TEXT NOT NULL,
                reason TEXT NOT NULL,
                topic TEXT NOT NULL,
                shown_at INTEGER NOT NULL,
                completed INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              CREATE TABLE user_preferences (
                key TEXT PRIMARY KEY NOT NULL,
                value TEXT NOT NULL,
                updated_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute('''
              CREATE TABLE stones_owned (
                stone_id TEXT PRIMARY KEY NOT NULL,
                acquired_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute('''
              CREATE TABLE stones_equipped (
                slot_index INTEGER PRIMARY KEY NOT NULL,
                stone_id TEXT NOT NULL,
                equipped_at INTEGER NOT NULL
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
                reason TEXT,
                is_permanent INTEGER NOT NULL DEFAULT 0
              );
            ''');

            // Duplicate Length of Last Word rows across manual, lowercase leetcode public, and GitHub import:
            rawDb.execute('''
              INSERT INTO activities (
                id, title, platform, topic, difficulty, problem_url, completion_date,
                notes, source, slug, solved_at
              ) VALUES (
                'dup-manual', '58. Length of Last Word', 'LeetCode', 'Strings', 'Easy',
                'https://leetcode.com/problems/length-of-last-word/', 1730000000,
                'Manual note must survive', 'manual', '58-length-of-last-word', 1730000000
              );
            ''');
            rawDb.execute('''
              INSERT INTO activities (
                id, title, platform, topic, difficulty, problem_url, completion_date,
                source, external_id, slug, language, solution_code, github_sync_state,
                github_commit_sha, github_path, solved_at
              ) VALUES (
                'dup-gh', 'Length of Last Word', 'leetcode', 'Strings', 'Easy',
                'https://leetcode.com/problems/length-of-last-word/', 1730100000,
                'leetcode_github', '100058', '0058-length-of-last-word', 'python3',
                'class Solution: pass', 'synced', 'abc1234', 'Easy/0058-length-of-last-word', 1730100000
              );
            ''');
            rawDb.execute('''
              INSERT INTO activities (
                id, title, platform, topic, difficulty, problem_url, completion_date,
                source, external_id, slug, language, solved_at
              ) VALUES (
                'dup-public', 'Length of Last Word', 'LeetCode', 'General', 'Unknown',
                NULL, 1730200000,
                'synced', '100059', 'length-of-last-word', 'cpp', 1730200000
              );
            ''');

            rawDb.execute('''
              INSERT INTO reminder_settings (
                id, is_enabled, hour, minute, days_of_week, custom_message, updated_at
              ) VALUES (
                'default', 1, 19, 45, '1,3,5', 'Evening grind reminder', 1730000000
              );
            ''');

            rawDb.execute('PRAGMA user_version = 8;');
          },
        );

        final db = AppDatabase.forTesting(executor);
        addTearDown(db.close);

        // Trigger schema v8 -> v9 migration
        final activities = await db.activityDao.getAllActivities();
        expect(activities.length, 1);
        final survivor = activities.single;
        expect(survivor.canonicalKey, 'leetcode::length-of-last-word');
        expect(survivor.platform, 'LeetCode');
        expect(survivor.notes, 'Manual note must survive');
        expect(survivor.solutionCode, 'class Solution: pass');
        expect(survivor.githubSyncState, 'synced');
        expect(survivor.githubCommitSha, 'abc1234');

        // Repeated practice submissions are preserved separately in practice_events
        final events = await db.foundationDao.getPracticeEvents();
        expect(events.length, 3);
        expect(
          events
              .every((e) => e.canonicalKey == 'leetcode::length-of-last-word'),
          isTrue,
        );

        // Legacy reminder migrated cleanly
        final reminders = await db.foundationDao.getReminders();
        expect(reminders.length, 1);
        expect(reminders.first.hour, 19);
        expect(reminders.first.minute, 45);
        expect(reminders.first.customMessage, 'Evening grind reminder');
      },
    );
  });
}
