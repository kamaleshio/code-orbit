import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_importer.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestSecureStore extends Fake implements SecureStore {
  String? githubToken = 'gho_test_token';
  bool scrubbed = false;

  @override
  Future<String?> getGitHubToken() async => githubToken;

  @override
  Future<void> saveGitHubToken(String token) async => githubToken = token;

  @override
  Future<void> deleteGitHubToken() async => githubToken = null;

  @override
  Future<void> scrubLegacyLeetCodeSession() async {
    scrubbed = true;
  }

  @override
  Future<void> deleteLeetCodeSession() => scrubLegacyLeetCodeSession();
}

void main() {
  group('LeetCode Rebuild v12 Migration, Partial Sync & UI State Coverage', () {
    test(
      'v11 -> v12 migration preserves all 46 solves, deduplicates repeats, retires cookie mode, and recalculates streak',
      () async {
        final now = DateTime.now();
        final todaySec =
            DateTime(now.year, now.month, now.day, 10).millisecondsSinceEpoch ~/
                1000;
        final yesterdaySec = todaySec - 86400;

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
                completion_date INTEGER NOT NULL,
                notes TEXT,
                time_spent_minutes INTEGER,
                created_at INTEGER NOT NULL DEFAULT (strftime('%s','now')),
                source TEXT NOT NULL DEFAULT 'manual',
                external_id TEXT,
                canonical_key TEXT,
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
              CREATE TABLE connected_accounts (
                id TEXT PRIMARY KEY NOT NULL,
                platform TEXT NOT NULL UNIQUE,
                username TEXT NOT NULL,
                status TEXT NOT NULL DEFAULT 'connected',
                mode TEXT NOT NULL DEFAULT 'public',
                last_sync_at INTEGER,
                last_synced_submission_id TEXT,
                last_sync_added_count INTEGER NOT NULL DEFAULT 0,
                imported_count INTEGER NOT NULL DEFAULT 0,
                platform_total_solved INTEGER,
                platform_easy_count INTEGER,
                platform_medium_count INTEGER,
                platform_hard_count INTEGER,
                platform_streak INTEGER,
                platform_active_days INTEGER,
                last_error_code TEXT,
                last_error_message TEXT,
                created_at INTEGER NOT NULL DEFAULT (strftime('%s','now')),
                updated_at INTEGER NOT NULL DEFAULT (strftime('%s','now'))
              );
            ''');
            rawDb.execute('''
              CREATE TABLE repo_settings (
                id TEXT PRIMARY KEY NOT NULL DEFAULT 'default',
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
                updated_at INTEGER NOT NULL DEFAULT (strftime('%s','now'))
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
                task_type TEXT NOT NULL,
                payload_json TEXT NOT NULL,
                attempts INTEGER NOT NULL DEFAULT 0,
                next_retry_at INTEGER NOT NULL,
                last_error_class TEXT,
                created_at INTEGER NOT NULL DEFAULT (strftime('%s','now'))
              );
            ''');

            // Seed 46 unique solved LeetCode problems (including manual notes on one)
            for (var i = 1; i <= 46; i++) {
              final slug = i == 1
                  ? 'length-of-last-word'
                  : (i == 2 ? 'ransom-note' : 'problem-$i');
              final title = i == 1
                  ? 'Length of Last Word'
                  : (i == 2 ? 'Ransom Note' : 'Problem $i');
              final sec = i == 1 ? todaySec : yesterdaySec - i * 86400;
              rawDb.execute('''
                INSERT INTO activities (id, title, platform, topic, difficulty, completion_date, source, slug, notes, solution_code)
                VALUES (
                  'lc-$i', '$title', 'LeetCode', 'Array', 'Easy', $sec,
                  '${i == 1 ? 'manual' : 'synced'}', '$slug',
                  '${i == 1 ? 'Keep my note' : ''}', 'class Solution { }'
                );
              ''');
            }
            // Add legacy duplicate row for Length of Last Word & Ransom Note
            rawDb.execute('''
              INSERT INTO activities (id, title, platform, topic, difficulty, completion_date, source, slug)
              VALUES
                ('lc-dup-1', 'Length of Last Word', 'LeetCode', 'Array', 'Easy', $yesterdaySec, 'synced', 'length-of-last-word'),
                ('lc-dup-2', 'Ransom Note', 'LeetCode', 'Hash Table', 'Easy', $yesterdaySec, 'synced', 'ransom-note');
            ''');

            rawDb.execute('''
              INSERT INTO connected_accounts (id, platform, username, status, mode, imported_count, platform_total_solved, last_error_code)
              VALUES ('leetcode', 'leetcode', 'kamalesh57', 'session_expired', 'authenticated', 20, 46, 'SESSION_EXPIRED');
            ''');
            rawDb.execute('''
              INSERT INTO repo_settings (id, repo_owner, repo_name, default_branch)
              VALUES ('default', 'kamaleshio', 'code-orbit-solutionog', 'main');
            ''');
            rawDb.execute('''
              INSERT INTO sync_state (source, status, last_error_class, last_error_message)
              VALUES ('leetcode', 'error', 'AuthFailure', 'Expired session');
            ''');
            rawDb.execute('''
              INSERT INTO retry_queue (id, task_type, payload_json, next_retry_at)
              VALUES ('sync_leetcode', 'platform_sync', '{}', $todaySec);
            ''');
            rawDb.execute('PRAGMA user_version = 11;');
          },
        );

        final db = AppDatabase.forTesting(executor);
        addTearDown(db.close);

        expect(db.schemaVersion, 12);
        final rows = await db.activityDao.getAllActivities();
        // 48 raw rows deduplicated cleanly to 46 unique canonical problems
        expect(rows, hasLength(46));
        final keptManual =
            rows.firstWhere((r) => r.slug == 'length-of-last-word');
        expect(keptManual.notes, 'Keep my note');
        expect(keptManual.solutionCode, 'class Solution { }');

        final acct =
            await db.connectedAccountDao.getAccountByPlatform('leetcode');
        expect(acct?.mode, 'github_oauth');
        expect(acct?.status, 'connected');
        expect(acct?.importedCount, 46);
        expect(acct?.lastErrorCode, isNull);

        final syncState = await db.foundationDao.getSyncState('leetcode');
        expect(syncState?.status, 'idle');
        expect(syncState?.lastErrorClass, isNull);

        final retries =
            await db.customSelect('SELECT * FROM retry_queue;').get();
        expect(retries, isEmpty);

        final streak = await db.getPersistedStreakState();
        expect(streak.currentStreak, greaterThanOrEqualTo(2));
      },
    );

    test(
      'GitHubRepoImporter cancellation saves partial progress and SyncEngine enqueues RetryQueue on 429',
      () async {
        SharedPreferences.setMockInitialValues({});
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final store = _TestSecureStore();

        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));

        var forceRateLimit = false;
        var cancelRequested = false;

        server.listen((req) async {
          req.response.headers.contentType = ContentType.json;
          if (forceRateLimit) {
            req.response.statusCode = 429;
            req.response.write('{"message":"API rate limit exceeded"}');
            await req.response.close();
            return;
          }
          final path = req.uri.path;
          if (path == '/user') {
            req.response.statusCode = 200;
            req.response.write(jsonEncode({'login': 'kamaleshio', 'id': 1}));
          } else if (path == '/repos/kamaleshio/lc/git/trees/main') {
            req.response.statusCode = 200;
            req.response.write(jsonEncode({
              'sha': 'root',
              'truncated': false,
              'tree': [
                for (var i = 1; i <= 5; i++)
                  {
                    'path': '000$i-prob-$i/solution.py',
                    'type': 'blob',
                    'sha': 'b$i',
                  },
              ],
            }));
          } else if (path.contains('/git/blobs/')) {
            req.response.statusCode = 200;
            req.response.write(jsonEncode({
              'content': base64Encode(utf8.encode('class Solution: pass')),
            }));
          } else {
            req.response.statusCode = 404;
            req.response.write('{}');
          }
          await req.response.close();
        });

        final dio = Dio(BaseOptions(
          baseUrl: 'http://${server.address.host}:${server.port}',
        ));
        final importer = GitHubRepoImporter(
          gitClient: GitDataClient(
            dio: dio,
            tokenProvider: store.getGitHubToken,
          ),
          db: db,
        );

        final cancelledRes = await importer.importFromRepository(
          owner: 'kamaleshio',
          repo: 'lc',
          isCancelled: () => cancelRequested,
          onProgress: (msg, cur, tot) {
            if (cur >= 2) cancelRequested = true;
          },
        );

        expect(cancelledRes.cancelled, isTrue);
        expect(cancelledRes.importedCount, lessThan(5));
        expect(await db.activityDao.getAllActivities(), isNotEmpty);

        // Rate limit during SyncEngine.syncAccount -> marks rate_limited & enqueues RetryQueue
        forceRateLimit = true;
        await db.repoSettingsDao.updateSettings(
          const RepoSettingsCompanion(
            repoOwner: Value('kamaleshio'),
            repoName: Value('lc'),
            defaultBranch: Value('main'),
          ),
        );
        await db.connectedAccountDao.markValidatedConnected(
          platform: 'leetcode',
          username: 'kamaleshio',
          mode: 'github_oauth',
        );

        final engine = SyncEngine(
          db: db,
          secureStore: store,
          gitHubAuthClient: GitHubAuthClient(dio: dio),
          gitHubRepoImporter: importer,
        );
        final rateRes = await engine.syncAccount(platform: 'leetcode');
        expect(rateRes.success, isFalse);

        final retryRows = await db.foundationDao.getDueRetries(
          now: DateTime.now().add(const Duration(minutes: 10)),
        );
        expect(retryRows.any((r) => r.id == 'sync_leetcode'), isTrue);
      },
    );

    test(
      'Compliance check: lib/ contains zero unofficial LeetCode scrapers, WebView cookie capture, or embedded client secrets',
      () {
        final dartFiles = Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .toList();

        for (final file in dartFiles) {
          final content = file.readAsStringSync();
          expect(
            content.contains('flutter_inappwebview'),
            isFalse,
            reason: '${file.path} must not import flutter_inappwebview',
          );
          expect(
            content.contains('LeetCodeAuthClient'),
            isFalse,
            reason:
                '${file.path} must not reference deleted LeetCodeAuthClient',
          );
          expect(
            content.contains('LeetCodePublicClient'),
            isFalse,
            reason:
                '${file.path} must not reference deleted LeetCodePublicClient',
          );
          expect(
            content.contains('recentAcSubmissionList'),
            isFalse,
            reason:
                '${file.path} must not query unofficial recentAcSubmissionList',
          );
          expect(
            RegExp(r'''client_secret\s*[:=]\s*['"]''').hasMatch(content),
            isFalse,
            reason: '${file.path} must never contain an OAuth client_secret',
          );
        }
      },
    );
  });
}
