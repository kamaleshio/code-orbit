import 'package:codeorbit/core/database/daos/activity_dao.dart';
import 'package:codeorbit/core/database/daos/connected_account_dao.dart';
import 'package:codeorbit/core/database/daos/foundation_dao.dart';
import 'package:codeorbit/core/database/daos/reminder_settings_dao.dart';
import 'package:codeorbit/core/database/daos/repo_settings_dao.dart';
import 'package:codeorbit/core/database/daos/scratchpad_dao.dart';
import 'package:codeorbit/core/database/daos/stone_dao.dart';
import 'package:codeorbit/core/database/daos/study_workspace_dao.dart';
import 'package:codeorbit/core/database/migration_manager.dart';
import 'package:codeorbit/core/database/tables/activities_table.dart';
import 'package:codeorbit/core/database/tables/connected_accounts_table.dart';
import 'package:codeorbit/core/database/tables/normalized_tables.dart';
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
    Problems,
    SolveRecords,
    GitHubPushStates,
    SyncStates,
    RetryQueueEntries,
    ProblemCatalogItems,
    RecommendationHistories,
    UserPreferences,
    StonesOwned,
    StonesEquipped,
    Tombstones,
  ],
  daos: [
    ActivityDao,
    ReminderSettingsDao,
    ConnectedAccountDao,
    ScratchpadDao,
    StudyWorkspaceDao,
    RepoSettingsDao,
    StoneDao,
    FoundationDao,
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
  int get schemaVersion => 8;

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
                await _addColumnIfMissing(
                  'connected_accounts',
                  'platform_total_solved',
                  'INTEGER',
                );
                await _addColumnIfMissing(
                  'connected_accounts',
                  'platform_easy_count',
                  'INTEGER',
                );
                await _addColumnIfMissing(
                  'connected_accounts',
                  'platform_medium_count',
                  'INTEGER',
                );
                await _addColumnIfMissing(
                  'connected_accounts',
                  'platform_hard_count',
                  'INTEGER',
                );
                await _addColumnIfMissing(
                  'connected_accounts',
                  'platform_streak',
                  'INTEGER',
                );
                await _addColumnIfMissing(
                  'connected_accounts',
                  'platform_active_days',
                  'INTEGER',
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
                if (!await _tableExists('stone_state')) {
                  await m.createTable(stoneStates);
                }
                if (!await _tableExists('badge_state')) {
                  await m.createTable(badgeStates);
                }
                if (!await _tableExists('exo_state')) {
                  await m.createTable(exoStates);
                }
              }
              if (from < 8 && to >= 8) {
                await _upgradeToV8(m);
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

  Future<bool> _tableExists(String table) async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?;",
      variables: [Variable.withString(table)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<void> _upgradeToV8(Migrator m) async {
    if (!await _tableExists('problems')) {
      await m.createTable(problems);
    }
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_problems_platform_pid '
      'ON problems (platform, platform_problem_id);',
    );

    if (!await _tableExists('solve_records')) {
      await m.createTable(solveRecords);
    }
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_solve_records_key_lang '
      'ON solve_records (problem_key, language);',
    );

    if (!await _tableExists('github_push_state')) {
      await m.createTable(gitHubPushStates);
    }
    if (!await _tableExists('sync_state')) {
      await m.createTable(syncStates);
    }
    if (!await _tableExists('retry_queue')) {
      await m.createTable(retryQueueEntries);
    }
    if (!await _tableExists('problem_catalog')) {
      await m.createTable(problemCatalogItems);
    }
    if (!await _tableExists('recommendation_history')) {
      await m.createTable(recommendationHistories);
    }
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_rec_history_date_slug '
      'ON recommendation_history (date_key, problem_slug);',
    );

    if (!await _tableExists('user_preferences')) {
      await m.createTable(userPreferences);
    }
    if (!await _tableExists('stones_owned')) {
      await m.createTable(stonesOwned);
    }
    if (!await _tableExists('stones_equipped')) {
      await m.createTable(stonesEquipped);
    }

    if (!await _tableExists('tombstones')) {
      await m.createTable(tombstones);
    } else {
      await _addColumnIfMissing('tombstones', 'reason', 'TEXT');
      await _addColumnIfMissing(
        'tombstones',
        'is_permanent',
        'INTEGER NOT NULL DEFAULT 0',
      );
    }
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tombstones_lookup '
      'ON tombstones (platform, external_id, slug);',
    );

    await _backfillNormalizedV8Data();
  }

  Future<void> _backfillNormalizedV8Data() async {
    final scratchBySlug = <String, String>{};
    if (await _tableExists('scratchpad_notes')) {
      final noteRows = await customSelect(
        'SELECT problem_slug, content FROM scratchpad_notes;',
      ).get();
      for (final row in noteRows) {
        final slug =
            (row.data['problem_slug'] as String?)?.trim().toLowerCase();
        final content = row.data['content'] as String?;
        if (slug != null &&
            slug.isNotEmpty &&
            content != null &&
            content.trim().isNotEmpty) {
          scratchBySlug[slug] = content;
        }
      }
    }

    final sketchBySlug = <String, String>{};
    if (await _tableExists('sketches')) {
      final sketchRows = await customSelect(
        'SELECT problem_slug, strokes_json FROM sketches '
        'ORDER BY updated_at DESC;',
      ).get();
      for (final row in sketchRows) {
        final slug =
            (row.data['problem_slug'] as String?)?.trim().toLowerCase();
        final strokes = row.data['strokes_json'] as String?;
        if (slug != null &&
            slug.isNotEmpty &&
            !sketchBySlug.containsKey(slug) &&
            strokes != null &&
            strokes.trim().isNotEmpty) {
          sketchBySlug[slug] = strokes;
        }
      }
    }

    if (await _tableExists('activities')) {
      final actRows = await customSelect('SELECT * FROM activities;').get();
      for (final row in actRows) {
        final data = row.data;
        final id = (data['id'] as String?) ?? '';
        if (id.isEmpty) continue;

        final rawPlatform =
            (data['platform'] as String?)?.trim().toLowerCase() ?? 'manual';
        final platform = rawPlatform.isEmpty ? 'manual' : rawPlatform;
        final externalId = (data['external_id'] as String?)?.trim();
        final rawSlug = (data['slug'] as String?)?.trim().toLowerCase();
        final pid = (externalId != null && externalId.isNotEmpty)
            ? externalId
            : ((rawSlug != null && rawSlug.isNotEmpty) ? rawSlug : id);
        final slug = (rawSlug != null && rawSlug.isNotEmpty)
            ? rawSlug
            : pid.toLowerCase();

        final title = (data['title'] as String?)?.trim() ??
            (data['problem_name'] as String?)?.trim();
        final difficulty = (data['difficulty'] as String?)?.trim();
        final tags = (data['tags'] as String?)?.trim();
        final topic = (data['topic'] as String?)?.trim();
        final topicsJson = (tags != null && tags.isNotEmpty)
            ? tags
            : ((topic != null && topic.isNotEmpty && topic != 'General')
                ? '["$topic"]'
                : '[]');
        final link = (data['problem_url'] as String?)?.trim() ??
            (data['problem_link'] as String?)?.trim();

        final problemId = 'prob::$platform::$pid';
        final problemKey = '$platform::$pid';

        final effectiveTitle = (title == null || title.isEmpty) ? pid : title;
        final effectiveDiff =
            (difficulty == null || difficulty.isEmpty) ? 'Unknown' : difficulty;
        await customStatement(
          '''
          INSERT INTO problems (
            id, platform, platform_problem_id, title_slug, title,
            difficulty, topics, url, metadata_synced_at
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
          ON CONFLICT(platform, platform_problem_id) DO UPDATE SET
            title_slug = COALESCE(NULLIF(excluded.title_slug, ''), problems.title_slug),
            title = COALESCE(NULLIF(excluded.title, ''), problems.title),
            difficulty = CASE
              WHEN excluded.difficulty != 'Unknown' THEN excluded.difficulty
              ELSE problems.difficulty
            END,
            topics = CASE
              WHEN excluded.topics != '[]' THEN excluded.topics
              ELSE problems.topics
            END,
            url = COALESCE(NULLIF(excluded.url, ''), problems.url);
          ''',
          [
            problemId,
            platform,
            pid,
            slug,
            effectiveTitle,
            effectiveDiff,
            topicsJson,
            link,
            DateTime.now().millisecondsSinceEpoch ~/ 1000,
          ],
        );

        final rawLang =
            (data['language'] as String?)?.trim().toLowerCase() ?? 'unknown';
        final lang = rawLang.isEmpty ? 'unknown' : rawLang;
        final rawSolvedAt = (data['solved_at'] as int?) ??
            (data['completion_date'] as int?) ??
            (DateTime.now().millisecondsSinceEpoch ~/ 1000);
        final firstAccepted =
            (data['first_accepted_at'] as int?) ?? rawSolvedAt;
        final solvedSec = _toEpochSeconds(rawSolvedAt);
        final firstAcceptedSec = _toEpochSeconds(firstAccepted);
        final code = data['solution_code'] as String?;
        final hasCode = code != null && code.trim().isNotEmpty;
        final source = (data['source'] as String?)?.trim().toLowerCase() ?? '';
        final codeSource = hasCode
            ? (source == 'manual'
                ? 'manual'
                : (source == 'github' ? 'github' : 'remote'))
            : 'none';
        final rawNote = (data['notes'] as String?)?.trim();
        final mergedNote = (rawNote != null && rawNote.isNotEmpty)
            ? rawNote
            : scratchBySlug[slug];
        final mergedSketch = sketchBySlug[slug];
        final runtimeMs = data['runtime_ms'] as int?;
        final memoryBytes = data['memory_bytes'] as int?;
        final editedAt = codeSource == 'manual'
            ? DateTime.now().millisecondsSinceEpoch ~/ 1000
            : null;

        await customStatement(
          '''
          INSERT INTO solve_records (
            id, problem_id, problem_key, solved_at, first_accepted_at,
            language, code, code_source, code_locally_edited_at,
            notes, sketch, runtime_ms, memory_bytes, updated_at
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          ON CONFLICT(problem_key, language) DO UPDATE SET
            solved_at = MAX(solve_records.solved_at, excluded.solved_at),
            first_accepted_at = MIN(
              COALESCE(solve_records.first_accepted_at, excluded.first_accepted_at),
              excluded.first_accepted_at
            ),
            code = COALESCE(NULLIF(solve_records.code, ''), excluded.code),
            code_source = CASE
              WHEN NULLIF(solve_records.code, '') IS NOT NULL THEN solve_records.code_source
              ELSE excluded.code_source
            END,
            notes = COALESCE(NULLIF(solve_records.notes, ''), excluded.notes),
            sketch = COALESCE(NULLIF(solve_records.sketch, ''), excluded.sketch),
            runtime_ms = COALESCE(excluded.runtime_ms, solve_records.runtime_ms),
            memory_bytes = COALESCE(excluded.memory_bytes, solve_records.memory_bytes);
          ''',
          [
            id,
            problemId,
            problemKey,
            solvedSec,
            firstAcceptedSec,
            lang,
            code,
            codeSource,
            editedAt,
            mergedNote,
            mergedSketch,
            runtimeMs,
            memoryBytes,
            DateTime.now().millisecondsSinceEpoch ~/ 1000,
          ],
        );

        final ghState =
            (data['github_sync_state'] as String?)?.trim().toLowerCase() ??
                'none';
        final ghSha = data['github_commit_sha'] as String?;
        final ghHash = data['last_pushed_content_hash'] as String?;
        final pushStatus = ghState == 'pushed'
            ? 'pushed'
            : (hasCode ? 'pending' : 'skipped_no_code');

        await customStatement(
          '''
          INSERT OR IGNORE INTO github_push_state (
            solve_record_id, last_pushed_sha, last_pushed_content_hash, status
          ) VALUES (?, ?, ?, ?);
          ''',
          [id, ghSha, ghHash, pushStatus],
        );
      }
    }

    if (await _tableExists('connected_accounts')) {
      final accounts =
          await customSelect('SELECT * FROM connected_accounts;').get();
      for (final row in accounts) {
        final platform =
            (row.data['platform'] as String?)?.trim().toLowerCase();
        if (platform == null || platform.isEmpty) continue;
        final syncedAt = (row.data['last_sync_at'] as int?) ??
            (row.data['last_synced_at'] as int?);
        final syncedSec = syncedAt == null ? null : _toEpochSeconds(syncedAt);
        final syncStatus = syncedAt != null ? 'idle' : 'never';
        final cursor = row.data['last_synced_submission_id'] as String?;
        await customStatement(
          '''
          INSERT OR IGNORE INTO sync_state (
            source, last_attempt_at, last_success_at, cursor, status
          ) VALUES (?, ?, ?, ?, ?);
          ''',
          [
            platform,
            syncedSec,
            syncedSec,
            cursor,
            syncStatus,
          ],
        );
      }
    }

    if (await _tableExists('stone_state')) {
      final stones = await customSelect(
        'SELECT stone_id, stage_seen, unlocked_at, unlock_animation_played '
        'FROM stone_state WHERE unlocked_at IS NOT NULL;',
      ).get();
      for (final row in stones) {
        final stoneId = row.data['stone_id'] as String?;
        if (stoneId == null || stoneId.isEmpty) continue;
        await customStatement(
          '''
          INSERT OR IGNORE INTO stones_owned (
            stone_id, stage, unlocked_at, animation_played
          ) VALUES (?, ?, ?, ?);
          ''',
          [
            stoneId,
            row.data['stage_seen'] ?? 0,
            row.data['unlocked_at'],
            row.data['unlock_animation_played'] ?? 0,
          ],
        );
      }
    }
  }

  static int _toEpochSeconds(int raw) => raw > 10000000000 ? raw ~/ 1000 : raw;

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
