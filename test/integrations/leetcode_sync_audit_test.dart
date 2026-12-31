import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_importer.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/leetcode_uri_validator.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AuditInMemorySecureStore extends Fake implements SecureStore {
  String? githubToken;
  bool scrubbedLeetCode = false;

  @override
  Future<String?> getGitHubToken() async => githubToken;

  @override
  Future<void> saveGitHubToken(String token) async => githubToken = token;

  @override
  Future<void> deleteGitHubToken() async => githubToken = null;

  @override
  Future<void> scrubLegacyLeetCodeSession() async {
    scrubbedLeetCode = true;
  }

  @override
  Future<void> deleteLeetCodeSession() => scrubLegacyLeetCodeSession();
}

void main() {
  group('LeetCode Sync, Data Integrity & Security Audit Regressions', () {
    late AppDatabase db;
    late _AuditInMemorySecureStore store;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      AppLogger.instance.clearBuffer();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      store = _AuditInMemorySecureStore()..githubToken = 'gho_audit_token_123';
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'transient 500 on one GitHub blob continues sync, saves partial progress, and preserves prior solves',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));

        server.listen((req) async {
          final path = req.uri.path;
          if (path.endsWith('/git/blobs/broken-sha')) {
            req.response.statusCode = 500;
            req.response.write('Internal Server Error');
            await req.response.close();
            return;
          }
          req.response.statusCode = 200;
          req.response.headers.contentType = ContentType.json;
          if (path == '/user') {
            req.response.write(jsonEncode({'login': 'auth_user', 'id': 1}));
          } else if (path == '/repos/auth_user/lc-repo/git/trees/main') {
            req.response.write(jsonEncode({
              'sha': 'root',
              'truncated': false,
              'tree': [
                {
                  'path': '0501-broken-detail/0501-broken-detail.cpp',
                  'type': 'blob',
                  'sha': 'broken-sha',
                },
                {
                  'path': '0502-healthy-problem/0502-healthy-problem.py',
                  'type': 'blob',
                  'sha': 'healthy-sha',
                },
              ],
            }));
          } else if (path.endsWith('/git/blobs/healthy-sha')) {
            req.response.write(jsonEncode({
              'content': base64Encode(utf8.encode('class Solution: pass')),
            }));
          } else {
            req.response.statusCode = 404;
            req.response.write('{}');
          }
          await req.response.close();
        });

        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'prior-1',
            title: 'Prior Synced',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: DateTime(2026, 5, 1),
            source: const Value('synced'),
            externalId: const Value('400'),
            slug: const Value('prior-synced'),
          ),
        );

        final dio = Dio(BaseOptions(
          baseUrl: 'http://${server.address.host}:${server.port}',
        ));
        final gitClient = GitDataClient(
          dio: dio,
          tokenProvider: store.getGitHubToken,
        );
        final engine = SyncEngine(
          db: db,
          secureStore: store,
          gitHubAuthClient: GitHubAuthClient(dio: dio),
          gitHubRepoImporter: GitHubRepoImporter(gitClient: gitClient, db: db),
          repository: CodeOrbitRepository(db),
        );

        final res = await engine.connectLeetCodeViaGitHub(
          owner: 'auth_user',
          repo: 'lc-repo',
        );

        expect(res.success, isTrue);
        final rows = await db.activityDao.getAllActivities();
        final healthy = rows.firstWhere((r) => r.slug == 'healthy-problem');
        expect(healthy.solutionCode, 'class Solution: pass');
        expect(rows.any((r) => r.slug == 'prior-synced'), isTrue);

        final acct =
            await db.connectedAccountDao.getAccountByPlatform('leetcode');
        expect(acct?.status, 'partial_sync');
        expect(acct?.lastErrorCode, 'PARTIAL_SYNC');
      },
    );

    test(
      'syncAccount safely transitions legacy cookie/public LeetCode account without deleting solves',
      () async {
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'legacy-1',
            title: 'Two Sum',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: DateTime(2026, 5, 1),
            source: const Value('synced'),
            slug: const Value('two-sum'),
          ),
        );
        await db.connectedAccountDao.upsertAccount(
          ConnectedAccountsCompanion.insert(
            id: 'leetcode',
            platform: 'leetcode',
            username: 'legacy_user',
            mode: const Value('authenticated'),
            status: const Value('session_expired'),
            lastErrorCode: const Value('SESSION_EXPIRED'),
            importedCount: const Value(1),
          ),
        );

        final engine = SyncEngine(db: db, secureStore: store);
        final res = await engine.syncAccount(platform: 'leetcode');
        expect(res.success, isTrue);
        expect(store.scrubbedLeetCode, isTrue);

        final acct =
            await db.connectedAccountDao.getAccountByPlatform('leetcode');
        expect(acct?.mode, 'manual_only');
        expect(acct?.lastErrorCode, isNull);
        expect(await db.activityDao.getAllActivities(), hasLength(1));
      },
    );

    test(
      'recordPracticeEvent deduplicates concurrent external IDs and repeated manual events without inflation',
      () async {
        final occurred = DateTime.utc(2026, 8, 1, 9, 30);

        await Future.wait([
          for (var i = 0; i < 5; i++)
            db.foundationDao.recordPracticeEvent(
              PracticeEventsCompanion.insert(
                id: 'evt-$i',
                canonicalKey: 'leetcode::two-sum',
                platform: 'LeetCode',
                externalSubmissionId: const Value('sub-777'),
                occurredAt: occurred,
                source: const Value('github_oauth'),
              ),
            ),
        ]);

        for (var i = 0; i < 3; i++) {
          await db.foundationDao.recordPracticeEvent(
            PracticeEventsCompanion.insert(
              id: 'man-evt-$i',
              canonicalKey: 'leetcode::two-sum',
              platform: 'leetcode',
              externalSubmissionId: const Value(null),
              occurredAt: occurred,
              source: const Value('manual'),
            ),
          );
        }

        final events =
            await db.foundationDao.getPracticeEvents(platform: 'leetcode');
        expect(events.length, 2);
      },
    );

    test(
      'tombstone check ignores empty slugs and disconnectAccount cleans prefs/syncState while preserving manual data',
      () async {
        await db.into(db.tombstones).insert(
              TombstonesCompanion.insert(
                id: 't1',
                entityType: 'activity',
                entityId: 'deleted-act-1',
                title: 'Deleted Activity',
                payload: '{}',
                deletedAt: 1700000000,
                platform: const Value('codeforces'),
                externalId: const Value('deleted-ext'),
                slug: const Value(''),
                reason: const Value('user deleted'),
                isPermanent: const Value(1),
              ),
            );

        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'manual-stay',
            title: 'Manual Stay',
            platform: 'Codeforces',
            topic: 'Math',
            difficulty: 'Easy',
            completionDate: DateTime(2026, 8, 2),
            source: const Value('manual'),
            notes: const Value('Keep my manual notes'),
          ),
        );

        final fake = _SluglessProvider([
          PlatformSubmission(
            id: 'keep-sub-1',
            platform: 'Codeforces',
            problemTitle: 'Slugless Problem',
            problemSlug: '',
            difficulty: 'Medium',
            solvedAt: DateTime.utc(2026, 8, 3, 10),
          ),
        ]);

        final engine = SyncEngine(
          db: db,
          codeforcesClient: fake,
          secureStore: store,
          undoService: UndoService(db),
          repository: CodeOrbitRepository(db),
        );

        await engine.connectAndInitialImport(
          platform: 'codeforces',
          username: 'tester',
        );

        var rows = await db.activityDao.getAllActivities();
        expect(rows.any((r) => r.externalId == 'keep-sub-1'), isTrue,
            reason: 'Empty slug must not match unrelated tombstone empty slug');

        await engine.disconnectAccount(
          platform: 'codeforces',
          deleteImportedData: true,
        );

        expect(await db.foundationDao.getSyncState('codeforces'), isNull);
        rows = await db.activityDao.getAllActivities();
        expect(rows.length, 1);
        expect(rows.first.id, 'manual-stay');
        expect(rows.first.notes, 'Keep my manual notes');

        await engine.disconnectAccount(
          platform: 'leetcode',
          deleteImportedData: false,
        );
        expect(store.scrubbedLeetCode, isTrue);
      },
    );

    test(
      'AppLogger redacts secrets inside DioException errors and LeetCodeUriValidator blocks unsafe schemes/hosts',
      () {
        final dioErr = DioException(
          requestOptions: RequestOptions(
            path: '/graphql?csrftoken=leak_query_csrf',
            headers: {
              'Cookie': 'LEETCODE_SESSION=super_secret_sess; csrftoken=csrf123',
              'Authorization': 'Bearer gho_secret_gh_token_999999',
            },
          ),
          message:
              'Cookie: LEETCODE_SESSION=super_secret_sess token=ghp_1234567890abcdef user@example.com',
        );

        AppLogger.instance.error(
          'audit_err',
          feature: 'sync_engine',
          error: dioErr,
        );

        final rec = AppLogger.instance.recentLogs.last;
        final jsonStr = rec.toJsonString();
        expect(jsonStr, isNot(contains('super_secret_sess')));
        expect(jsonStr, isNot(contains('gho_secret_gh_token_999999')));
        expect(jsonStr, isNot(contains('ghp_1234567890abcdef')));
        expect(jsonStr, isNot(contains('user@example.com')));
        expect(jsonStr, contains('[REDACTED]'));

        expect(
          LeetCodeUriValidator.isTrustedLeetCodeUri(
            Uri.parse('https://leetcode.com/problems/two-sum/'),
          ),
          isTrue,
        );
        expect(
          LeetCodeUriValidator.isTrustedLeetCodeUri(
            Uri.parse('http://leetcode.com/accounts/login/'),
          ),
          isFalse,
        );
        expect(
          LeetCodeUriValidator.isTrustedLeetCodeUri(
            Uri.parse('javascript:alert(1)'),
          ),
          isFalse,
        );
        expect(
          LeetCodeUriValidator.isTrustedLeetCodeUri(
            Uri.parse('file:///etc/passwd'),
          ),
          isFalse,
        );
        expect(
          LeetCodeUriValidator.isTrustedLeetCodeUri(
            Uri.parse('https://attacker@leetcode.com/login'),
          ),
          isFalse,
        );
        expect(
          LeetCodeUriValidator.isTrustedLeetCodeUri(
            Uri.parse('https://evil-leetcode.com/problems/two-sum/'),
          ),
          isFalse,
        );
      },
    );
  });
}

class _SluglessProvider implements PlatformProvider {
  _SluglessProvider(this._subs);
  final List<PlatformSubmission> _subs;

  @override
  String get platformId => 'codeforces';

  @override
  Future<bool> validateUser(String username, {String? operationId}) async =>
      true;

  @override
  Future<PlatformUserStats> fetchUserStats(
    String username, {
    String? operationId,
  }) async =>
      PlatformUserStats(
        username: username,
        platform: 'Codeforces',
        totalSolved: _subs.length,
        easySolved: 0,
        mediumSolved: _subs.length,
        hardSolved: 0,
        currentStreak: 1,
        totalActiveDays: 1,
      );

  @override
  Future<Map<DateTime, int>> fetchSubmissionCalendar(
    String username, {
    String? operationId,
  }) async =>
      {};

  @override
  Future<List<PlatformSubmission>> fetchRecentAcceptedSubmissions(
    String username, {
    int limit = 20,
    DateTime? since,
    String? operationId,
  }) async =>
      _subs;

  @override
  Future<PlatformProblemDetail?> fetchProblemDetail(
    String problemSlugOrId, {
    String? operationId,
  }) async =>
      null;
}
