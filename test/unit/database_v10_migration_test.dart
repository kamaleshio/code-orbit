import 'package:codeorbit/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Database v9 -> v10 ReminderPreferences Migration', () {
    test(
        'migrates existing v9 reminder settings into reminder_preferences preserving values',
        () async {
      final executor = NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE activities (
              id TEXT PRIMARY KEY NOT NULL,
              title TEXT NOT NULL,
              platform TEXT NOT NULL,
              topic TEXT NOT NULL,
              difficulty TEXT NOT NULL,
              problem_url TEXT,
              time_spent_minutes INTEGER,
              notes TEXT,
              solution_code TEXT,
              completion_date INTEGER NOT NULL,
              created_at INTEGER NOT NULL DEFAULT (strftime('%s','now')),
              is_deleted INTEGER NOT NULL DEFAULT 0,
              deleted_at INTEGER,
              github_sync_state TEXT NOT NULL DEFAULT 'none',
              github_commit_sha TEXT,
              github_path TEXT,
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
              first_accepted_at INTEGER,
              github_commit_url TEXT,
              canonical_key TEXT
            );
          ''');
          rawDb.execute('''
            CREATE TABLE reminders (
              id TEXT PRIMARY KEY NOT NULL,
              notification_id INTEGER NOT NULL,
              title TEXT NOT NULL,
              reminder_type TEXT NOT NULL DEFAULT 'daily_practice',
              custom_message TEXT NOT NULL,
              is_enabled INTEGER NOT NULL DEFAULT 1,
              hour INTEGER NOT NULL DEFAULT 20,
              minute INTEGER NOT NULL DEFAULT 0,
              weekdays_json TEXT NOT NULL DEFAULT '[1,2,3,4,5,6,7]',
              frequency TEXT NOT NULL DEFAULT 'daily',
              timezone_name TEXT NOT NULL DEFAULT 'UTC',
              quiet_hours_enabled INTEGER NOT NULL DEFAULT 0,
              quiet_start_hour INTEGER NOT NULL DEFAULT 22,
              quiet_start_minute INTEGER NOT NULL DEFAULT 0,
              quiet_end_hour INTEGER NOT NULL DEFAULT 7,
              quiet_end_minute INTEGER NOT NULL DEFAULT 0,
              last_scheduled_at INTEGER,
              created_at INTEGER NOT NULL DEFAULT (strftime('%s','now')),
              updated_at INTEGER NOT NULL DEFAULT (strftime('%s','now'))
            );
          ''');
          rawDb.execute('''
            INSERT INTO reminders (
              id, notification_id, title, reminder_type, custom_message,
              is_enabled, hour, minute, timezone_name, quiet_hours_enabled,
              quiet_start_hour, quiet_start_minute, quiet_end_hour, quiet_end_minute
            ) VALUES (
              'rem-migrated-1', 1001, 'Daily coding practice', 'daily_practice',
              'Keep going', 1, 19, 30, 'Asia/Kolkata', 1, 23, 0, 6, 30
            );
          ''');
          rawDb.execute('PRAGMA user_version = 9;');
        },
      );

      final db = AppDatabase.forTesting(executor);
      addTearDown(db.close);

      expect(db.schemaVersion, 10);
      final pref = await db.foundationDao.getReminderPreferences();
      expect(pref, isNotNull);
      expect(pref!.dailyFocusEnabled, isTrue);
      expect(pref.dailyFocusHour, 19);
      expect(pref.dailyFocusMinute, 30);
      expect(pref.motivationEnabled, isTrue);
      expect(pref.motivationFrequency, 'every_2_hours');
      expect(pref.quietHoursEnabled, isTrue);
      expect(pref.quietStartHour, 23);
      expect(pref.quietEndHour, 6);
      expect(pref.quietEndMinute, 30);
      expect(pref.timezoneName, 'Asia/Kolkata');
    });

    test(
        'v9 -> v10 migration initializes clean defaults when no reminders exist',
        () async {
      final executor = NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE reminders (
              id TEXT PRIMARY KEY NOT NULL,
              notification_id INTEGER NOT NULL,
              title TEXT NOT NULL,
              reminder_type TEXT NOT NULL DEFAULT 'daily_practice',
              custom_message TEXT NOT NULL,
              is_enabled INTEGER NOT NULL DEFAULT 1,
              hour INTEGER NOT NULL DEFAULT 20,
              minute INTEGER NOT NULL DEFAULT 0,
              weekdays_json TEXT NOT NULL DEFAULT '[1,2,3,4,5,6,7]',
              frequency TEXT NOT NULL DEFAULT 'daily',
              timezone_name TEXT NOT NULL DEFAULT 'UTC',
              quiet_hours_enabled INTEGER NOT NULL DEFAULT 0,
              quiet_start_hour INTEGER NOT NULL DEFAULT 22,
              quiet_start_minute INTEGER NOT NULL DEFAULT 0,
              quiet_end_hour INTEGER NOT NULL DEFAULT 7,
              quiet_end_minute INTEGER NOT NULL DEFAULT 0,
              last_scheduled_at INTEGER,
              created_at INTEGER NOT NULL DEFAULT (strftime('%s','now')),
              updated_at INTEGER NOT NULL DEFAULT (strftime('%s','now'))
            );
          ''');
          rawDb.execute('PRAGMA user_version = 9;');
        },
      );

      final db = AppDatabase.forTesting(executor);
      addTearDown(db.close);

      final pref = await db.foundationDao.getReminderPreferences();
      expect(pref, isNotNull);
      expect(pref!.dailyFocusEnabled, isTrue);
      expect(pref.dailyFocusHour, 9);
      expect(pref.dailyFocusMinute, 0);
      expect(pref.motivationFrequency, 'every_2_hours');
      expect(pref.quietStartHour, 22);
      expect(pref.quietEndHour, 7);
      expect(pref.smsEnabled, isFalse);
      expect(pref.smsConsentGranted, isFalse);
    });
  });
}
