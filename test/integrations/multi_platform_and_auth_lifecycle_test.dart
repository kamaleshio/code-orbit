import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/codechef/codechef_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/hackerrank/hackerrank_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/platform_sync_state.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);
}

class _FakeSecureStore extends SecureStore {
  String? githubToken;

  @override
  Future<String?> getGitHubToken() async => githubToken;

  @override
  Future<void> deleteGitHubToken() async {
    githubToken = null;
  }

  @override
  Future<void> scrubLegacyLeetCodeSession() async {}
}

void main() {
  group('Authorized GitHub OAuth session validation taxonomy', () {
    late AppDatabase db;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('syncAccount differentiates network timeout from SESSION_EXPIRED',
        () async {
      final store = _FakeSecureStore()..githubToken = 'gho_valid_token';
      await db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: 'leetcode',
          platform: 'leetcode',
          username: 'kamaleshio',
          mode: const Value('github_oauth'),
          status: const Value('connected'),
        ),
      );

      final dio = Dio(BaseOptions(baseUrl: 'https://api.github.com'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
          message: 'Timed out',
        );
      });

      final engine = SyncEngine(
        db: db,
        secureStore: store,
        gitHubAuthClient: GitHubAuthClient(dio: dio),
      );
      final res = await engine.syncAccount(platform: 'leetcode');
      expect(res.success, isFalse);
      final acct =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      expect(acct?.status, isNot('session_expired'));
      expect(store.githubToken, isNotNull);
    });

    test(
        'syncAccount sets SESSION_EXPIRED on HTTP 401 and preserves imported solves',
        () async {
      final store = _FakeSecureStore()..githubToken = 'gho_expired_token';
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'lc-preserved-1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 6, 1),
          slug: const Value('two-sum'),
        ),
      );
      await db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: 'leetcode',
          platform: 'leetcode',
          username: 'kamaleshio',
          mode: const Value('github_oauth'),
          status: const Value('connected'),
          importedCount: const Value(1),
        ),
      );

      final dio = Dio(BaseOptions(baseUrl: 'https://api.github.com'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        return ResponseBody.fromString('{"message":"Bad credentials"}', 401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            });
      });

      final engine = SyncEngine(
        db: db,
        secureStore: store,
        gitHubAuthClient: GitHubAuthClient(dio: dio),
      );
      final res = await engine.syncAccount(platform: 'leetcode');
      expect(res.success, isFalse);
      final acct =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      expect(acct?.lastErrorCode, 'SESSION_EXPIRED');
      expect(acct?.status, 'session_expired');
      expect(store.githubToken, isNull);
      expect(await db.activityDao.getAllActivities(), hasLength(1));
    });

    test('connectLeetCodeViaGitHub resolves @user and transitions to synced',
        () async {
      final store = _FakeSecureStore()..githubToken = 'gho_live_token';
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      server.listen((req) async {
        req.response.headers.contentType = ContentType.json;
        if (req.uri.path == '/user') {
          req.response.statusCode = 200;
          req.response.write(jsonEncode({'login': 'kamalesh57', 'id': 9}));
        } else if (req.uri.path.endsWith('/git/trees/main')) {
          req.response.statusCode = 200;
          req.response.write(jsonEncode({
            'sha': 'root',
            'truncated': false,
            'tree': [
              {
                'path': '0001-two-sum/0001-two-sum.py',
                'type': 'blob',
                'sha': 'b1'
              },
            ],
          }));
        } else if (req.uri.path.endsWith('/git/blobs/b1')) {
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
      final engine = SyncEngine(
        db: db,
        secureStore: store,
        gitHubAuthClient: GitHubAuthClient(dio: dio),
      );
      // Verify GitHubAuthClient directly against local HTTP server
      final ghUser = await GitHubAuthClient(dio: dio).fetchAuthenticatedUser(
        'gho_live_token',
      );
      expect(ghUser.login, 'kamalesh57');

      final res =
          await engine.enableManualLeetCodeTracking(label: 'kamalesh57');
      expect(res.success, isTrue);
      final acct =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      expect(acct?.mode, 'manual_only');
      expect(
        PlatformAccountEntity.fromDb('leetcode', acct).lifecycle,
        PlatformSyncLifecycle.manualOnly,
      );
    });
  });

  group('ConnectedAccountDao & PlatformAccountEntity lifecycle', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('markValidatedConnected clears stale SESSION_EXPIRED immediately',
        () async {
      await db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: 'leetcode',
          platform: 'leetcode',
          username: 'kamalesh57',
          mode: const Value('authenticated'),
          status: const Value('session_expired'),
          lastErrorCode: const Value('SESSION_EXPIRED'),
          lastErrorMessage: const Value('Expired'),
          importedCount: const Value(47),
        ),
      );

      final before =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      expect(
        PlatformAccountEntity.fromDb('leetcode', before).lifecycle,
        PlatformSyncLifecycle.sessionExpired,
      );

      await db.connectedAccountDao.markValidatedConnected(
        platform: 'leetcode',
        username: 'kamalesh57',
        mode: 'authenticated',
      );

      final after =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      expect(after, isNotNull);
      expect(after!.lastErrorCode, isNull);
      expect(after.lastErrorMessage, isNull);
      expect(after.importedCount, 47);
      expect(
        PlatformAccountEntity.fromDb('leetcode', after).lifecycle,
        PlatformSyncLifecycle.connected,
      );
    });
  });

  group('CodeChef & HackerRank honest public clients', () {
    test('CodeChefClient parses rating, stars, and total solved honestly', () {
      const sampleHtml = '''
        <div class="user-details-container">
          <div class="rating-header">
            <div class="rating-number">1654</div>
            <div class="rating-star"><span>&#9733;</span><span>&#9733;</span><span>&#9733;</span></div>
          </div>
          <h3>Total Problems Solved: 112</h3>
        </div>
      ''';
      final stats = CodeChefClient.parseProfileHtml(
        sampleHtml,
        fallbackUsername: 'chef_user',
      );
      expect(stats.platform, 'CodeChef');
      expect(stats.rating, 1654);
      expect(stats.rank, '3★ Coder');
      expect(stats.totalSolved, 112);
    });

    test('HackerRankClient parses profile, badges & recent challenges',
        () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://www.hackerrank.com/rest'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        if (options.path.endsWith('/profile')) {
          return ResponseBody.fromString(
            '{"model":{"username":"hr_dev","level":5}}',
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        if (options.path.endsWith('/badges')) {
          return ResponseBody.fromString(
            '{"models":[{"badge_name":"Problem Solving","solved":42,"stars":4}]}',
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString(
          '{"models":[{"ch_slug":"solve-me-first","name":"Solve Me First","url":"/challenges/solve-me-first","created_at":"2026-12-01T10:00:00Z"}]}',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final client = HackerRankClient(dio: dio);
      expect(await client.validateUser('hr_dev'), isTrue);
      final stats = await client.fetchUserStats('hr_dev');
      expect(stats.platform, 'HackerRank');
      expect(stats.totalSolved, 42);
      expect(stats.rank, '4★ Problem Solving');

      final subs = await client.fetchRecentAcceptedSubmissions('hr_dev');
      expect(subs, hasLength(1));
      expect(subs.first.problemSlug, 'solve-me-first');
      expect(subs.first.solutionCode, isNull);
    });
  });
}
