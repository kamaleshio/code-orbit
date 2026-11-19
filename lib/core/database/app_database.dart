import 'package:codeorbit/core/database/daos/activity_dao.dart';
import 'package:codeorbit/core/database/daos/reminder_settings_dao.dart';
import 'package:codeorbit/core/database/migration_manager.dart';
import 'package:codeorbit/core/database/tables/activities_table.dart';
import 'package:codeorbit/core/database/tables/reminder_settings_table.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Activities, ReminderSettings],
  daos: [ActivityDao, ReminderSettingsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'code_orbit'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          await MigrationManager.migrateWithRollback(
            db: this,
            fromVersion: from,
            toVersion: to,
            performMigration: () async {
              if (from < 2) {
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_activities_completion_date '
                  'ON activities (completion_date);',
                );
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_activities_platform '
                  'ON activities (platform);',
                );
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_activities_topic '
                  'ON activities (topic);',
                );
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_activities_difficulty '
                  'ON activities (difficulty);',
                );
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_activities_filter '
                  'ON activities (platform, difficulty, completion_date);',
                );
              }
            },
          );
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
          await customStatement('PRAGMA journal_mode = WAL;');
          await customStatement('PRAGMA synchronous = NORMAL;');
        },
      );
}
