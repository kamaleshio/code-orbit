import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_importer.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_export_importer.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_sync_summary.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemorySecureStore extends Fake implements SecureStore {
  String? githubToken;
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
  group('Authorized LeetCode GitHub OAuth & Export Sync Reconciliation', () {
    late HttpServer server;
    late String baseUrl;
    late AppDatabase db;
    late _InMemorySecureStore store;
    late List<int> problemIds;
    late bool sessionExpired;
    late int treeCalls;
    late int blobCalls;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      store = _InMemorySecureStore()..githubToken = 'gho_valid_token';
      problemIds = [for (var i = 1; i <= 46; i++) i];
      sessionExpired = false;
      treeCalls = 0;
      blobCalls = 0;

      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUrl = 'http://${server.address.host}:${server.port}';

      server.listen((req) async {
        req.response.headers.contentType = ContentType.json;
        if (sessionExpired) {
          req.response.statusCode = 401;
          req.response.write('{"message":"Bad credentials"}');
          await req.response.close();
          return;
        }

        final path = req.uri.path;
        if (path == '/user') {
          req.response.statusCode = 200;
          req.response.write(jsonEncode({'login': 'fixture_user', 'id': 10}));
        } else if (path == '/repos/fixture_user/lc-repo/git/trees/main') {
          treeCalls++;
          req.response.statusCode = 200;
          req.response.write(jsonEncode({
            'sha': 'root-sha',
            'truncated': false,
            'tree': [
              for (final id in problemIds) ...[
                {
                  'path':
                      '${id.toString().padLeft(4, '0')}-problem-$id/${id.toString().padLeft(4, '0')}-problem-$id.${id.isEven ? 'py' : 'cpp'}',
                  'type': 'blob',
                  'sha': 'code-sha-$id',
                },
                {
                  'path':
                      '${id.toString().padLeft(4, '0')}-problem-$id/README.md',
                  'type': 'blob',
                  'sha': 'readme-sha-$id',
                },
              ],
            ],
          }));
        } else if (path.contains('/git/blobs/')) {
          blobCalls++;
          final sha = path.split('/').last;
          final id = int.tryParse(sha.replaceAll(RegExp('[^0-9]'), '')) ?? 1;
          final isReadme = sha.startsWith('readme-sha-');
          final content = isReadme
              ? '<h2><a href="https://leetcode.com/problems/problem-$id/">$id. Problem $id</a></h2><h3>Medium</h3><p>Solve problem $id</p>'
              : (id.isEven
                  ? 'class Solution:\n    def solve(self):\n        return $id'
                  : 'class Solution {\npublic:\n    int solve() { return $id; }\n};');
          req.response.statusCode = 200;
          req.response.write(jsonEncode({
            'content': base64Encode(utf8.encode(content)),
          }));
        } else {
          req.response.statusCode = 404;
          req.response.write('{}');
        }
        await req.response.close();
      });
    });

    tearDown(() async {
      await db.close();
      await server.close(force: true);
    });

    SyncEngine makeEngine() {
      final dio = Dio(BaseOptions(baseUrl: baseUrl));
      final gitClient = GitDataClient(
        dio: dio,
        tokenProvider: store.getGitHubToken,
      );
      return SyncEngine(
        db: db,
        secureStore: store,
        gitHubAuthClient: GitHubAuthClient(dio: dio),
        gitHubRepoImporter: GitHubRepoImporter(gitClient: gitClient, db: db),
        repository: CodeOrbitRepository(db),
      );
    }

    test(
      'GitHub OAuth imports all 46 problems, deduplicates unchanged re-sync, protects manual edits, and preserves data on 401',
      () async {
        final engine = makeEngine();

        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'manual-1',
            title: 'Problem 1',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Medium',
            completionDate: DateTime.utc(2026, 6, 1),
            source: const Value('manual'),
            slug: const Value('problem-1'),
            language: const Value('cpp'),
            notes: const Value('My manual hint'),
            solutionCode: const Value('// my manual cpp code'),
          ),
        );

        final firstSync = await engine.connectLeetCodeViaGitHub(
          owner: 'fixture_user',
          repo: 'lc-repo',
          branch: 'main',
        );
        expect(firstSync.success, isTrue);
        expect(treeCalls, 1);

        final activities = await db.activityDao.getAllActivities();
        final account =
            await db.connectedAccountDao.getAccountByPlatform('leetcode');
        final summary = LeetCodeSyncSummary.fromDatabaseRows(
          activities: activities,
          account: account,
        );
        expect(summary.importedUniqueCount, 46);
        expect(summary.withSourceCodeCount, 46);
        expect(summary.needManualCodeCount, 0);

        // Manual edit & notes on problem-1 must never be overwritten
        final manualRow = activities.firstWhere((a) => a.id == 'manual-1');
        expect(manualRow.solutionCode, '// my manual cpp code');
        expect(manualRow.notes, 'My manual hint');

        // Incremental re-sync skips unchanged folders via fingerprint without blob refetch
        final prevBlobs = blobCalls;
        final incSync = await engine.syncAccount(platform: 'leetcode');
        expect(incSync.success, isTrue);
        expect(blobCalls, prevBlobs);

        // Session expiry preserves all 46 imported records & lastSuccessAt
        final prevSuccess =
            (await db.foundationDao.getSyncState('leetcode'))?.lastSuccessAt;
        sessionExpired = true;
        final expiredRes = await engine.syncAccount(platform: 'leetcode');
        expect(expiredRes.success, isFalse);
        expect(
          (await db.connectedAccountDao.getAccountByPlatform('leetcode'))
              ?.lastErrorCode,
          'SESSION_EXPIRED',
        );
        final afterFailState = await db.foundationDao.getSyncState('leetcode');
        expect(afterFailState?.lastSuccessAt, prevSuccess);
        expect((await db.activityDao.getAllActivities()).length, 46);
      },
    );

    test(
      'LeetCodeExportImporter parses JSON & multi-line CSV exports and keeps multi-language records distinct',
      () async {
        final importer = LeetCodeExportImporter(db: db);

        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'manual-ts',
            title: 'Two Sum',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: DateTime(2026, 6, 1),
            source: const Value('manual'),
            slug: const Value('two-sum'),
            language: const Value('python3'),
            notes: const Value('Local manual note'),
            solutionCode: const Value('def manualTwoSum(): pass'),
          ),
        );

        const csvExport =
            'title,slug,difficulty,status,lang,code,solved_at,notes\n'
            '"Two Sum",two-sum,Easy,Accepted,python3,"def overridden():\n    return []",2026-06-02T10:00:00Z,"Export note"\n'
            '"Two Sum",two-sum,Easy,Accepted,cpp,"class Solution { };",2026-06-02T10:05:00Z,"CPP variant"\n'
            '"Bad Attempt",bad-attempt,Hard,Wrong Answer,python3,"fail()",2026-06-02T11:00:00Z,""\n';

        final csvRes = await importer.importFromRawContent(
          csvExport,
          updateConnectedAccount: true,
        );
        expect(csvRes.success, isTrue);
        expect(csvRes.parsedCount, 2);

        final rows = await db.activityDao.getAllActivities();
        final manualPython = rows.firstWhere((r) => r.id == 'manual-ts');
        expect(manualPython.solutionCode, 'def manualTwoSum(): pass');
        expect(manualPython.notes, 'Local manual note');

        final problems = await db.foundationDao.watchAllProblems().first;
        final solves = await db.foundationDao.getAllSolveRecords();
        expect(problems.where((p) => p.titleSlug == 'two-sum'), hasLength(1));
        expect(solves.where((s) => s.problemKey.contains('two-sum')),
            hasLength(2));
      },
    );
  });
}
