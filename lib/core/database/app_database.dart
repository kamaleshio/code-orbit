import 'package:codeorbit/core/database/daos/activity_dao.dart';
import 'package:codeorbit/core/database/daos/connected_account_dao.dart';
import 'package:codeorbit/core/database/daos/reminder_settings_dao.dart';
import 'package:codeorbit/core/database/daos/repo_settings_dao.dart';
import 'package:codeorbit/core/database/daos/scratchpad_dao.dart';
import 'package:codeorbit/core/database/daos/stone_dao.dart';
import 'package:codeorbit/core/database/daos/study_workspace_dao.dart';
import 'package:codeorbit/core/database/migration_manager.dart';
import 'package:codeorbit/core/database/tables/activities_table.dart';
import 'package:codeorbit/core/database/tables/connected_accounts_table.dart';
import 'package:codeorbit/core/database/tables/reminder_settings_table.dart';
import 'package:codeorbit/core/database/tables/repo_settings_table.dart';
import 'package:codeorbit/core/database/tables/scratchpad_notes_table.dart';
import 'package:codeorbit/core/database/tables/sketches_table.dart';
import 'package:codeorbit/core/database/tables/stone_tables.dart';
import 'package:codeorbit/core/database/tables/topic_notes_table.dart';
import 'package:codeorbit/core/database/tables/user_templates_table.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Activities,
    ReminderSettings,
    ConnectedAccounts,
    ScratchpadNotes,
    Sketches,
    TopicNotes,
    UserTemplates,
    RepoSettings,
    StoneStates,
    BadgeStates,
    ExoStates,
  ],
  daos: [
    ActivityDao,
    ReminderSettingsDao,
    ConnectedAccountDao,
    ScratchpadDao,
    StudyWorkspaceDao,
    RepoSettingsDao,
    StoneDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(
          executor ??
              driftDatabase(
                name: 'code_orbit',
                native: _nativeOptions(),
              ),
        );

  AppDatabase.forTesting(super.e);

  static DriftNativeOptions _nativeOptions() {
    return DriftNativeOptions(
      shareAcrossIsolates: true,
      setup: (rawDb) {
        rawDb.execute('PRAGMA busy_timeout = 5000;');
        rawDb.execute('PRAGMA journal_mode = WAL;');
        rawDb.execute('PRAGMA synchronous = NORMAL;');
      },
    );
  }

  @override
  int get schemaVersion => 7;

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
              if (from < 3) {
                // 1. Extend activities table with integration columns
                await customStatement(
                  "ALTER TABLE activities ADD COLUMN source TEXT NOT NULL DEFAULT 'manual';",
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN external_id TEXT;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN problem_number TEXT;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN slug TEXT;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN solved_at INTEGER;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN language TEXT;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN runtime_ms INTEGER;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN runtime_percentile REAL;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN memory_bytes INTEGER;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN memory_percentile REAL;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN tags TEXT;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN solution_code TEXT;',
                );
                await customStatement(
                  "ALTER TABLE activities ADD COLUMN github_sync_state TEXT NOT NULL DEFAULT 'none';",
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN github_path TEXT;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN github_commit_sha TEXT;',
                );
                await customStatement(
                  'ALTER TABLE activities ADD COLUMN last_pushed_content_hash TEXT;',
                );

                // 2. Indexes for activities table
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_activities_external '
                  'ON activities (platform, external_id);',
                );
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_activities_source '
                  'ON activities (source);',
                );
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_activities_sync_state '
                  'ON activities (github_sync_state);',
                );

                // 3. Create new tables
                await m.createTable(connectedAccounts);
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_connected_accounts_platform '
                  'ON connected_accounts (platform);',
                );

                await m.createTable(scratchpadNotes);

                await m.createTable(sketches);
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_sketches_slug '
                  'ON sketches (problem_slug);',
                );

                await m.createTable(topicNotes);

                await m.createTable(userTemplates);
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_templates_topic_lang '
                  'ON user_templates (topic, language);',
                );

                await m.createTable(repoSettings);
              }
              if (from < 4) {
                // Extend connected_accounts with platform-reported totals
                await customStatement(
                  'ALTER TABLE connected_accounts ADD COLUMN platform_total_solved INTEGER;',
                );
                await customStatement(
                  'ALTER TABLE connected_accounts ADD COLUMN platform_easy_count INTEGER;',
                );
                await customStatement(
                  'ALTER TABLE connected_accounts ADD COLUMN platform_medium_count INTEGER;',
                );
                await customStatement(
                  'ALTER TABLE connected_accounts ADD COLUMN platform_hard_count INTEGER;',
                );
                await customStatement(
                  'ALTER TABLE connected_accounts ADD COLUMN platform_streak INTEGER;',
                );
                await customStatement(
                  'ALTER TABLE connected_accounts ADD COLUMN platform_active_days INTEGER;',
                );
              }
              if (from < 5 && to >= 5) {
                // Remove only rows provably inserted by the template seeder.
                await customStatement(
                  'DELETE FROM user_templates WHERE is_default = 1;',
                );
              }
              if (from < 6 && to >= 6) {
                await _addColumnIfMissing(
                  'activities',
                  'first_accepted_at',
                  'INTEGER',
                );
                await _addColumnIfMissing(
                  'activities',
                  'github_commit_url',
                  'TEXT',
                );
                await _addColumnIfMissing(
                  'connected_accounts',
                  'last_synced_submission_id',
                  'TEXT',
                );
                await _addColumnIfMissing(
                  'connected_accounts',
                  'last_sync_added_count',
                  'INTEGER NOT NULL DEFAULT 0',
                );
              }
              if (from < 7 && to >= 7) {
                await m.createTable(stoneStates);
                await m.createTable(badgeStates);
                await m.createTable(exoStates);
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

  /// Reversible downgrade hook for v7 additive tables (`stone_state`, `badge_state`, `exo_state`).
  Future<void> revertV7Tables() async {
    await customStatement('DROP TABLE IF EXISTS stone_state;');
    await customStatement('DROP TABLE IF EXISTS badge_state;');
    await customStatement('DROP TABLE IF EXISTS exo_state;');
  }

  Future<void> _addColumnIfMissing(
    String table,
    String column,
    String definition,
  ) async {
    final rows = await customSelect('PRAGMA table_info($table);').get();
    final exists = rows.any(
      (r) => (r.data['name'] as String?)?.toLowerCase() == column.toLowerCase(),
    );
    if (!exists) {
      await customStatement(
        'ALTER TABLE $table ADD COLUMN $column $definition;',
      );
    }
  }
}
