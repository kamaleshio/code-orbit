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
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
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
    PracticeEvents,
    PolicyVersions,
    ConsentRecords,
    Reminders,
    ReminderPreferences,
    SecurityAuditLogs,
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
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _ensureV9UniqueIndexes();
          await _ensureV11StreakStateTable();
          await recalculateAndPersistStreak();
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
              if (from < 9 && to >= 9) {
                await _upgradeToV9(m);
              }
              if (from < 10 && to >= 10) {
                await _upgradeToV10(m);
              }
              if (from < 11 && to >= 11) {
                await _upgradeToV11();
              }
              if (from < 12 && to >= 12) {
                await _upgradeToV12();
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

  Future<void> _ensureV9UniqueIndexes() async {
    if (await _tableExists('activities')) {
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_activities_canonical_key '
        'ON activities (canonical_key) WHERE canonical_key IS NOT NULL;',
      );
    }
    if (await _tableExists('practice_events')) {
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_practice_events_submission '
        'ON practice_events (platform, external_submission_id) '
        'WHERE external_submission_id IS NOT NULL;',
      );
    }
  }

  Future<void> _upgradeToV9(Migrator m) async {
    await _addColumnIfMissing('activities', 'canonical_key', 'TEXT');

    if (!await _tableExists('practice_events')) {
      await m.createTable(practiceEvents);
    }
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_practice_events_canonical '
      'ON practice_events (canonical_key, occurred_at);',
    );

    if (!await _tableExists('policy_versions')) {
      await m.createTable(policyVersions);
    }
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_policy_versions_doc_ver '
      'ON policy_versions (document_type, version);',
    );

    if (!await _tableExists('consent_records')) {
      await m.createTable(consentRecords);
    }
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_consent_records_doc '
      'ON consent_records (document_type, document_version, accepted_at_utc);',
    );

    if (!await _tableExists('reminders')) {
      await m.createTable(reminders);
    }
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_reminders_notif_id '
      'ON reminders (notification_id);',
    );

    if (!await _tableExists('security_audit_logs')) {
      await m.createTable(securityAuditLogs);
    }
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_security_audit_occurred '
      'ON security_audit_logs (occurred_at_utc, event_type);',
    );

    await _reconcileAndDeduplicateV9();
    await _migrateLegacyReminderSettingsV9();
    await _ensureV9UniqueIndexes();
  }

  Future<void> _upgradeToV10(Migrator m) async {
    if (!await _tableExists('reminder_preferences')) {
      await m.createTable(reminderPreferences);
    }

    final existing = await customSelect(
      "SELECT COUNT(*) AS c FROM reminder_preferences WHERE id = 'default';",
    ).getSingle();
    if (((existing.data['c'] as int?) ?? 0) > 0) return;

    var dailyEnabled = 1;
    var dailyHour = 9;
    var dailyMinute = 0;
    var quietEnabled = 1;
    var quietStartHour = 22;
    var quietStartMinute = 0;
    var quietEndHour = 7;
    var quietEndMinute = 0;
    var tzName = 'UTC';

    if (await _tableExists('reminders')) {
      final rows = await customSelect(
        "SELECT * FROM reminders ORDER BY CASE WHEN id = 'rem-migrated-1' THEN 0 ELSE 1 END, created_at ASC LIMIT 1;",
      ).get();
      if (rows.isNotEmpty) {
        final r = rows.first.data;
        dailyEnabled = (r['is_enabled'] as int? ?? 1) == 1 ? 1 : 0;
        dailyHour = (r['hour'] as int? ?? 9).clamp(0, 23);
        dailyMinute = (r['minute'] as int? ?? 0).clamp(0, 59);
        if ((r['quiet_hours_enabled'] as int? ?? 0) == 1) {
          quietStartHour = (r['quiet_start_hour'] as int? ?? 22).clamp(0, 23);
          quietStartMinute =
              (r['quiet_start_minute'] as int? ?? 0).clamp(0, 59);
          quietEndHour = (r['quiet_end_hour'] as int? ?? 7).clamp(0, 23);
          quietEndMinute = (r['quiet_end_minute'] as int? ?? 0).clamp(0, 59);
        }
        final rawTz = (r['timezone_name'] as String?)?.trim();
        if (rawTz != null && rawTz.isNotEmpty) {
          tzName = rawTz;
        }
      }
    }

    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await customStatement(
      '''
      INSERT OR IGNORE INTO reminder_preferences (
        id, daily_focus_enabled, daily_focus_hour, daily_focus_minute,
        motivation_enabled, motivation_frequency, quiet_hours_enabled,
        quiet_start_hour, quiet_start_minute, quiet_end_hour, quiet_end_minute,
        sms_enabled, sms_consent_granted, timezone_name, last_motivation_index,
        updated_at
      ) VALUES ('default', ?, ?, ?, 1, 'every_2_hours', ?, ?, ?, ?, ?, 0, 0, ?, 0, ?);
      ''',
      [
        dailyEnabled,
        dailyHour,
        dailyMinute,
        quietEnabled,
        quietStartHour,
        quietStartMinute,
        quietEndHour,
        quietEndMinute,
        tzName,
        nowSec,
      ],
    );
  }

  Future<void> _reconcileAndDeduplicateV9() async {
    if (!await _tableExists('activities')) return;
    final rows = await customSelect('SELECT * FROM activities;').get();
    if (rows.isEmpty) return;

    final grouped = <String, List<Map<String, Object?>>>{};
    for (final r in rows) {
      final key = CanonicalProblemIdentity.computeKeyFromRow(r.data);
      grouped.putIfAbsent(key, () => []).add(r.data);
    }

    int syncRank(String? state) {
      return switch ((state ?? '').trim().toLowerCase()) {
        'synced' => 6,
        'pushed' => 6,
        'pending' => 5,
        'pending_push' => 4,
        'failed' => 3,
        'code_missing' => 2,
        'skipped_no_code' => 2,
        'no_code' => 2,
        _ => 1,
      };
    }

    bool nonEmpty(Object? val) => val is String && val.trim().isNotEmpty;

    int? validEpochSeconds(Object? rawVal) {
      if (rawVal is! int) return null;
      final sec = _toEpochSeconds(rawVal);
      return sec > 86400 ? sec : null;
    }

    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final hasPracticeEvents = await _tableExists('practice_events');

    for (final entry in grouped.entries) {
      final canonicalKey = entry.key;
      final group = entry.value;

      // Record every existing submission/solve in practice_events first so no
      // legitimate repeated practice date or submission attempt is lost.
      if (hasPracticeEvents) {
        for (final row in group) {
          final id = (row['id'] as String?) ?? '';
          if (id.isEmpty) continue;
          final platform = CanonicalProblemIdentity.normalizePlatformId(
              row['platform'] as String?);
          final extId = (row['external_id'] as String?)?.trim();
          final extSubId =
              (extId != null && extId.isNotEmpty) ? extId : 'row::$id';
          final rawOccurred = (row['solved_at'] as int?) ??
              (row['completion_date'] as int?) ??
              (row['created_at'] as int?) ??
              nowSec;
          final occurredSec = _toEpochSeconds(rawOccurred);
          final rawLang = (row['language'] as String?)?.trim() ?? '';
          final lang = rawLang.isNotEmpty ? rawLang.toLowerCase() : 'unknown';
          final rawSource = (row['source'] as String?)?.trim() ?? '';
          final source =
              rawSource.isNotEmpty ? rawSource.toLowerCase() : 'manual';

          await customStatement(
            '''
            INSERT OR IGNORE INTO practice_events (
              id, canonical_key, platform, external_submission_id, occurred_at,
              language, status, runtime_ms, memory_bytes, source, created_at
            ) VALUES (?, ?, ?, ?, ?, ?, 'accepted', ?, ?, ?, ?)
            ON CONFLICT DO NOTHING;
            ''',
            [
              'pe_$id',
              canonicalKey,
              platform,
              extSubId,
              occurredSec,
              lang,
              row['runtime_ms'],
              row['memory_bytes'],
              source,
              nowSec,
            ],
          );
        }
      }

      if (group.length == 1) {
        final sole = group.first;
        final soleId = sole['id'] as String?;
        if (soleId == null || soleId.isEmpty) continue;
        final displayPlatform = CanonicalProblemIdentity.displayPlatformName(
          sole['platform'] as String?,
        );
        final resolvedSlug = CanonicalProblemIdentity.resolveSlug(
          platform: displayPlatform,
          slug: sole['slug'] as String?,
          url: sole['problem_url'] as String?,
          title: sole['title'] as String?,
          externalId: sole['external_id'] as String?,
          problemNumber: sole['problem_number'] as String?,
        );
        final slugArg = resolvedSlug.isNotEmpty ? resolvedSlug : null;
        await customStatement(
          '''
          UPDATE activities
          SET canonical_key = ?,
              platform = ?,
              slug = COALESCE(NULLIF(slug, ''), ?)
          WHERE id = ?;
          ''',
          [
            canonicalKey,
            displayPlatform,
            slugArg,
            soleId,
          ],
        );
        continue;
      }

      // Deterministic survivor selection: prefer rows with code, higher sync rank,
      // manual source preservation, and richer metadata.
      int scoreRow(Map<String, Object?> r) {
        var score = 0;
        if (nonEmpty(r['solution_code'])) score += 100;
        if ((r['source'] as String?)?.trim().toLowerCase() == 'manual') {
          score += 40;
        }
        score += syncRank(r['github_sync_state'] as String?) * 10;
        if (nonEmpty(r['notes'])) score += 20;
        if (nonEmpty(r['problem_number'])) score += 8;
        if ((r['difficulty'] as String?)?.toLowerCase() != 'unknown') {
          score += 5;
        }
        return score;
      }

      final sorted = [...group]
        ..sort((a, b) => scoreRow(b).compareTo(scoreRow(a)));
      final survivor = sorted.first;
      final survivorId = survivor['id'] as String?;
      if (survivorId == null || survivorId.isEmpty) continue;

      String? bestTitle = survivor['title'] as String?;
      String? bestDifficulty = survivor['difficulty'] as String?;
      String? bestTopic = survivor['topic'] as String?;
      String? bestUrl = survivor['problem_url'] as String?;
      String? bestNotes;
      String? bestCode;
      String? bestNumber = survivor['problem_number'] as String?;
      String? bestSlug = survivor['slug'] as String?;
      String? bestLang = survivor['language'] as String?;
      String? bestTags = survivor['tags'] as String?;
      String? bestExtId = survivor['external_id'] as String?;
      int? earliestFirst;
      int? latestSolved;
      int? earliestCompletion;
      var bestSyncRank = syncRank(survivor['github_sync_state'] as String?);
      var bestSyncState = survivor['github_sync_state'] as String?;
      var bestGhPath = survivor['github_path'] as String?;
      var bestGhSha = survivor['github_commit_sha'] as String?;
      var bestGhUrl = survivor['github_commit_url'] as String?;
      var bestGhHash = survivor['last_pushed_content_hash'] as String?;

      for (final row in sorted) {
        final src =
            (row['source'] as String?)?.trim().toLowerCase() ?? 'manual';
        if (nonEmpty(row['notes'])) {
          if (bestNotes == null || src == 'manual') {
            bestNotes ??= row['notes'] as String?;
            if (src == 'manual') bestNotes = row['notes'] as String?;
          }
        }
        if (nonEmpty(row['solution_code'])) {
          if (bestCode == null || src == 'manual') {
            bestCode = row['solution_code'] as String?;
          }
        }
        if (!nonEmpty(bestNumber) && nonEmpty(row['problem_number'])) {
          bestNumber = row['problem_number'] as String?;
        }
        if (!nonEmpty(bestSlug) && nonEmpty(row['slug'])) {
          bestSlug = row['slug'] as String?;
        }
        if (!nonEmpty(bestUrl) && nonEmpty(row['problem_url'])) {
          bestUrl = row['problem_url'] as String?;
        }
        if (!nonEmpty(bestLang) && nonEmpty(row['language'])) {
          bestLang = row['language'] as String?;
        }
        if (!nonEmpty(bestTags) && nonEmpty(row['tags'])) {
          bestTags = row['tags'] as String?;
        }
        if (!nonEmpty(bestExtId) && nonEmpty(row['external_id'])) {
          bestExtId = row['external_id'] as String?;
        }
        final rowDiff = (row['difficulty'] as String?)?.trim() ?? '';
        if ((bestDifficulty ?? 'Unknown').toLowerCase() == 'unknown' &&
            rowDiff.isNotEmpty &&
            rowDiff.toLowerCase() != 'unknown') {
          bestDifficulty = rowDiff;
        }
        if ((bestTopic ?? 'General') == 'General' &&
            nonEmpty(row['topic']) &&
            row['topic'] != 'General') {
          bestTopic = row['topic'] as String?;
        }
        final rowTitle = (row['title'] as String?)?.trim() ?? '';
        if (rowTitle.isNotEmpty &&
            (!nonEmpty(bestTitle) ||
                ((bestTitle ?? '').contains('-') && !rowTitle.contains('-')))) {
          bestTitle = row['title'] as String?;
        }

        final fa = validEpochSeconds(row['first_accepted_at']) ??
            validEpochSeconds(row['completion_date']);
        if (fa != null && (earliestFirst == null || fa < earliestFirst)) {
          earliestFirst = fa;
        }
        final sa = validEpochSeconds(row['solved_at']) ??
            validEpochSeconds(row['completion_date']);
        if (sa != null && (latestSolved == null || sa > latestSolved)) {
          latestSolved = sa;
        }
        final cd = validEpochSeconds(row['completion_date']);
        if (cd != null &&
            (earliestCompletion == null || cd < earliestCompletion)) {
          earliestCompletion = cd;
        }

        final rRank = syncRank(row['github_sync_state'] as String?);
        if (rRank > bestSyncRank) {
          bestSyncRank = rRank;
          bestSyncState = row['github_sync_state'] as String?;
          bestGhPath = (row['github_path'] as String?) ?? bestGhPath;
          bestGhSha = (row['github_commit_sha'] as String?) ?? bestGhSha;
          bestGhUrl = (row['github_commit_url'] as String?) ?? bestGhUrl;
          bestGhHash =
              (row['last_pushed_content_hash'] as String?) ?? bestGhHash;
        }
      }

      final displayPlatform = CanonicalProblemIdentity.displayPlatformName(
        survivor['platform'] as String?,
      );
      final resolvedSlug = CanonicalProblemIdentity.resolveSlug(
        platform: displayPlatform,
        slug: bestSlug,
        url: bestUrl,
        title: bestTitle,
        externalId: bestExtId,
        problemNumber: bestNumber,
      );
      final hasAllManual = sorted.every(
        (r) =>
            ((r['source'] as String?)?.trim().toLowerCase() ?? '') == 'manual',
      );
      final mergedSource = hasAllManual ? 'manual' : 'synced';

      final mergedSlugArg = resolvedSlug.isNotEmpty ? resolvedSlug : bestSlug;
      await customStatement(
        '''
        UPDATE activities SET
          canonical_key = ?,
          platform = ?,
          title = ?,
          difficulty = ?,
          topic = ?,
          problem_url = ?,
          notes = ?,
          solution_code = ?,
          problem_number = ?,
          slug = ?,
          language = ?,
          tags = ?,
          external_id = ?,
          source = ?,
          first_accepted_at = COALESCE(?, first_accepted_at),
          solved_at = COALESCE(?, solved_at),
          completion_date = COALESCE(?, completion_date),
          github_sync_state = ?,
          github_path = ?,
          github_commit_sha = ?,
          github_commit_url = ?,
          last_pushed_content_hash = ?
        WHERE id = ?;
        ''',
        [
          canonicalKey,
          displayPlatform,
          bestTitle ?? survivor['title'],
          bestDifficulty ?? 'Unknown',
          bestTopic ?? 'General',
          bestUrl,
          bestNotes ?? survivor['notes'],
          bestCode ?? survivor['solution_code'],
          bestNumber,
          mergedSlugArg,
          bestLang,
          bestTags,
          bestExtId,
          mergedSource,
          earliestFirst,
          latestSolved,
          earliestCompletion,
          bestSyncState ?? 'none',
          bestGhPath,
          bestGhSha,
          bestGhUrl,
          bestGhHash,
          survivorId,
        ],
      );

      for (final dup in sorted.skip(1)) {
        final dupId = dup['id'] as String?;
        if (dupId == null || dupId == survivorId) continue;
        final dupSlug = (dup['slug'] as String?)?.trim();
        if (dupSlug != null &&
            dupSlug.isNotEmpty &&
            mergedSlugArg != null &&
            mergedSlugArg.isNotEmpty &&
            dupSlug != mergedSlugArg &&
            await _tableExists('scratchpad_notes')) {
          final dupNotes = await customSelect(
            'SELECT content, updated_at FROM scratchpad_notes WHERE problem_slug = ?;',
            variables: [Variable.withString(dupSlug)],
          ).get();
          for (final n in dupNotes) {
            final content = (n.data['content'] as String?)?.trim() ?? '';
            if (content.isNotEmpty) {
              await customStatement(
                '''
                INSERT INTO scratchpad_notes (problem_slug, content, updated_at)
                VALUES (?, ?, ?)
                ON CONFLICT(problem_slug) DO UPDATE SET
                  content = CASE
                    WHEN NULLIF(TRIM(scratchpad_notes.content), '') IS NULL THEN excluded.content
                    ELSE scratchpad_notes.content
                  END;
                ''',
                [mergedSlugArg, content, n.data['updated_at'] ?? 0],
              );
            }
          }
          await customStatement(
            'DELETE FROM scratchpad_notes WHERE problem_slug = ?;',
            [dupSlug],
          );
        }
        await customStatement(
          'DELETE FROM activities WHERE id = ?;',
          [dupId],
        );
      }
    }
  }

  Future<void> _migrateLegacyReminderSettingsV9() async {
    if (!await _tableExists('reminder_settings') ||
        !await _tableExists('reminders')) {
      return;
    }
    final existing =
        await customSelect('SELECT COUNT(*) AS c FROM reminders;').getSingle();
    if (((existing.data['c'] as int?) ?? 0) > 0) return;

    final legacyRows =
        await customSelect('SELECT * FROM reminder_settings LIMIT 1;').get();
    if (legacyRows.isEmpty) return;

    final row = legacyRows.first.data;
    final enabled = (row['is_enabled'] as int? ?? 0) == 1;
    final hour = (row['hour'] as int? ?? 20).clamp(0, 23);
    final minute = (row['minute'] as int? ?? 0).clamp(0, 59);
    final repeatDaysRaw = (row['repeat_days'] as String?) ?? '1,2,3,4,5,6,7';
    final days = repeatDaysRaw
        .split(',')
        .map((s) => int.tryParse(s.trim()))
        .whereType<int>()
        .where((d) => d >= 1 && d <= 7)
        .toList();
    final weekdaysJson =
        days.isEmpty ? '[1,2,3,4,5,6,7]' : '[${days.join(',')}]';
    final customMsg = (row['custom_message'] as String?)?.trim();
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final resolvedMsg = (customMsg != null && customMsg.isNotEmpty)
        ? customMsg
        : 'Your CodeOrbit session is waiting. Solve one problem today and keep your progress moving.';
    final enabledInt = enabled ? 1 : 0;
    final freqVal = days.length == 7 ? 'daily' : 'custom';

    await customStatement(
      '''
      INSERT OR IGNORE INTO reminders (
        id, notification_id, title, reminder_type, custom_message, is_enabled,
        hour, minute, weekdays_json, frequency, timezone_name,
        quiet_hours_enabled, quiet_start_hour, quiet_start_minute,
        quiet_end_hour, quiet_end_minute, created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, 22, 0, 7, 0, ?, ?);
      ''',
      [
        'rem-migrated-1',
        1001,
        'Daily coding practice',
        'daily_practice',
        resolvedMsg,
        enabledInt,
        hour,
        minute,
        weekdaysJson,
        freqVal,
        'UTC',
        nowSec,
        nowSec,
      ],
    );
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

  Future<void> _ensureV11StreakStateTable() async {
    await customStatement(
      '''
      CREATE TABLE IF NOT EXISTS streak_state (
        id TEXT PRIMARY KEY NOT NULL DEFAULT 'default',
        current_streak INTEGER NOT NULL DEFAULT 0,
        longest_streak INTEGER NOT NULL DEFAULT 0,
        total_active_days INTEGER NOT NULL DEFAULT 0,
        last_active_date TEXT,
        solved_today INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL DEFAULT 0
      );
      ''',
    );
  }

  Future<void> _upgradeToV11() async {
    await _ensureV11StreakStateTable();
    await recalculateAndPersistStreak();
  }

  /// v12 migration: retires legacy LeetCode username-only (`public`) and session
  /// cookie (`authenticated`) modes cleanly without deleting any solves, notes,
  /// or source code; deduplicates canonical keys; and refreshes streak state.
  Future<void> _upgradeToV12() async {
    await _ensureV9UniqueIndexes();
    await _reconcileAndDeduplicateV9();
    await _ensureV11StreakStateTable();

    if (await _tableExists('connected_accounts')) {
      final lcRows = await customSelect(
        "SELECT id, mode, status FROM connected_accounts WHERE lower(platform) = 'leetcode';",
      ).get();

      if (lcRows.isNotEmpty) {
        final row = lcRows.first;
        final mode = (row.data['mode'] as String? ?? '').trim().toLowerCase();
        var hasGitHubRepo = false;
        if (await _tableExists('repo_settings')) {
          final repoRows = await customSelect(
            "SELECT repo_owner, repo_name FROM repo_settings WHERE id = 'default' LIMIT 1;",
          ).get();
          if (repoRows.isNotEmpty) {
            final owner =
                (repoRows.first.data['repo_owner'] as String? ?? '').trim();
            final name =
                (repoRows.first.data['repo_name'] as String? ?? '').trim();
            hasGitHubRepo = owner.isNotEmpty && name.isNotEmpty;
          }
        }

        int actualUniqueLeetCodeCount = 0;
        if (await _tableExists('activities')) {
          final countRows = await customSelect(
            "SELECT COUNT(DISTINCT COALESCE(canonical_key, id)) AS cnt FROM activities WHERE lower(platform) = 'leetcode';",
          ).get();
          if (countRows.isNotEmpty) {
            actualUniqueLeetCodeCount =
                (countRows.first.data['cnt'] as int?) ?? 0;
          }
        }

        final nowEpochSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        if (mode == 'public' || mode == 'authenticated') {
          if (hasGitHubRepo) {
            await customStatement(
              '''
              UPDATE connected_accounts
              SET mode = 'github_oauth',
                  status = 'connected',
                  imported_count = ?,
                  last_error_code = NULL,
                  last_error_message = NULL,
                  updated_at = ?
              WHERE lower(platform) = 'leetcode';
              ''',
              [actualUniqueLeetCodeCount, nowEpochSec],
            );
          } else {
            await customStatement(
              '''
              UPDATE connected_accounts
              SET mode = 'manual_only',
                  status = 'manual_only',
                  imported_count = ?,
                  last_error_code = NULL,
                  last_error_message = 'Legacy LeetCode username/cookie sync was retired. Connect GitHub OAuth or import a file export; your existing solves are preserved.',
                  updated_at = ?
              WHERE lower(platform) = 'leetcode';
              ''',
              [actualUniqueLeetCodeCount, nowEpochSec],
            );
          }
        } else {
          await customStatement(
            '''
            UPDATE connected_accounts
            SET imported_count = ?,
                updated_at = ?
            WHERE lower(platform) = 'leetcode';
            ''',
            [actualUniqueLeetCodeCount, nowEpochSec],
          );
        }
      }
    }

    if (await _tableExists('sync_state')) {
      await customStatement(
        '''
        UPDATE sync_state
        SET status = 'idle',
            last_error_class = NULL,
            last_error_message = NULL
        WHERE lower(source) = 'leetcode'
          AND (last_error_class = 'AuthFailure' OR status = 'error');
        ''',
      );
    }

    if (await _tableExists('retry_queue')) {
      await customStatement(
        "DELETE FROM retry_queue WHERE id = 'sync_leetcode';",
      );
    }

    await recalculateAndPersistStreak();
  }

  /// Recalculates streak metrics deterministically from stored completed solves
  /// and persists the snapshot into `streak_state` inside a transaction.
  Future<PersistedStreakState> recalculateAndPersistStreak({
    DateTime? now,
  }) async {
    await _ensureV11StreakStateTable();
    final knownDates = <DateTime>[];
    if (await _tableExists('activities')) {
      final rows = await customSelect(
        'SELECT completion_date, solved_at FROM activities;',
      ).get();

      for (final row in rows) {
        final rawCompletion = row.data['completion_date'];
        final rawSolved = row.data['solved_at'];
        final completionDt = _parseSqliteDate(rawCompletion);
        final solvedDt = _parseSqliteDate(rawSolved);
        if (completionDt == null && solvedDt == null) continue;
        final effective = StreakCalculator.effectiveSolveDate(
          solvedAt: solvedDt,
          completionDate: completionDt ??
              DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        );
        if (effective != null) {
          knownDates.add(effective);
        }
      }
    }

    final result =
        StreakCalculator.calculateStreak(dates: knownDates, now: now);
    final summary = StreakCalculator.historicalSummary(dates: knownDates);
    final lastActiveIso = summary.lastActive != null
        ? '${summary.lastActive!.year.toString().padLeft(4, '0')}-'
            '${summary.lastActive!.month.toString().padLeft(2, '0')}-'
            '${summary.lastActive!.day.toString().padLeft(2, '0')}'
        : null;
    final updatedSec = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    final solvedTodayInt = result.solvedToday ? 1 : 0;

    await customStatement(
      '''
      INSERT OR REPLACE INTO streak_state (
        id, current_streak, longest_streak, total_active_days,
        last_active_date, solved_today, updated_at
      ) VALUES ('default', ?, ?, ?, ?, ?, ?);
      ''',
      [
        result.currentStreak,
        result.bestStreak,
        result.totalActiveDays,
        lastActiveIso,
        solvedTodayInt,
        updatedSec,
      ],
    );

    return PersistedStreakState(
      currentStreak: result.currentStreak,
      longestStreak: result.bestStreak,
      totalActiveDays: result.totalActiveDays,
      lastActiveDate: lastActiveIso,
      solvedToday: result.solvedToday,
      updatedAtEpochSec: updatedSec,
    );
  }

  /// Reads the latest persisted coding streak state from SQLite.
  Future<PersistedStreakState> getPersistedStreakState() async {
    await _ensureV11StreakStateTable();
    final rows = await customSelect(
      "SELECT * FROM streak_state WHERE id = 'default' LIMIT 1;",
    ).get();
    if (rows.isEmpty) {
      return PersistedStreakState.empty;
    }
    return _mapStreakStateRow(rows.first.data);
  }

  /// Watches the persisted coding streak snapshot, re-emitting on activity writes.
  Stream<PersistedStreakState> watchPersistedStreakState() {
    return customSelect(
      "SELECT * FROM streak_state WHERE id = 'default' LIMIT 1;",
      readsFrom: {activities},
    ).watchSingleOrNull().map((row) {
      if (row == null) return PersistedStreakState.empty;
      return _mapStreakStateRow(row.data);
    });
  }

  static PersistedStreakState _mapStreakStateRow(Map<String, Object?> data) {
    return PersistedStreakState(
      currentStreak: (data['current_streak'] as int?) ?? 0,
      longestStreak: (data['longest_streak'] as int?) ?? 0,
      totalActiveDays: (data['total_active_days'] as int?) ?? 0,
      lastActiveDate: data['last_active_date'] as String?,
      solvedToday: ((data['solved_today'] as int?) ?? 0) == 1,
      updatedAtEpochSec: (data['updated_at'] as int?) ?? 0,
    );
  }

  static DateTime? _parseSqliteDate(Object? raw) {
    if (raw == null) return null;
    if (raw is int) {
      // Drift stores DateTime columns as Unix seconds by default when using integer timestamps.
      final isMillis = raw.abs() > 100000000000;
      return DateTime.fromMillisecondsSinceEpoch(
        isMillis ? raw : raw * 1000,
        isUtc: true,
      );
    }
    if (raw is String) {
      return DateTime.tryParse(raw);
    }
    return null;
  }

  static final RegExp _sqlIdentifierRegex = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$');

  Future<void> _addColumnIfMissing(
    String table,
    String column,
    String definition,
  ) async {
    if (!_sqlIdentifierRegex.hasMatch(table) ||
        !_sqlIdentifierRegex.hasMatch(column) ||
        definition.contains(';') ||
        definition.contains('--')) {
      throw ArgumentError('Unsafe SQL identifier or column definition.');
    }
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
