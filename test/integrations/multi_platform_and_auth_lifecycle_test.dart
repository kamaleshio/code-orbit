import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/codechef/codechef_client.dart';
import 'package:codeorbit/features/integrations/data/hackerrank/hackerrank_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/platform_sync_state.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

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
  String? session;
  String? csrf;

  @override
  Future<({String? session, String? csrf})> getLeetCodeSession() async =>
      (session: session, csrf: csrf);

  @override
  Future<void> saveLeetCodeSession({
    required String session,
    required String csrf,
  }) async {
    this.session = session;
    this.csrf = csrf;
  }

  @override
  Future<void> deleteLeetCodeSession() async {
    session = null;
    csrf = null;
  }
}

void main() {
  group('LeetCode session validation taxonomy', () {
    test('validateSession differentiates network timeout from SESSION_EXPIRED',
        () async {
      final store = _FakeSecureStore()
        ..session = 'valid_session_token'
        ..csrf = 'valid_csrf';

      final dio = Dio(BaseOptions(baseUrl: 'https://leetcode.com'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
          message: 'Timed out',
        );
      });

      final client = LeetCodeAuthClient(
        dio: dio,
        secureStore: store,
        delayFn: (_) async {},
      );
      final res = await client.validateSession();
      expect(res.isValid, isFalse);
      expect(res.errorCode, 'NETWORK_ERROR');
      expect(store.session, isNotNull);
    });

    test('validateSession returns SESSION_EXPIRED on HTTP 401', () async {
      final store = _FakeSecureStore()
        ..session = 'expired_session'
        ..csrf = 'csrf';

      final dio = Dio(BaseOptions(baseUrl: 'https://leetcode.com'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        return ResponseBody.fromString('{"error":"unauthorized"}', 401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            });
      });

      final client = LeetCodeAuthClient(
        dio: dio,
        secureStore: store,
        delayFn: (_) async {},
      );
      final res = await client.validateSession();
      expect(res.isValid, isFalse);
      expect(res.errorCode, 'SESSION_EXPIRED');
    });

    test('validateSession returns RATE_LIMITED on HTTP 429', () async {
      final store = _FakeSecureStore()
        ..session = 'active_session'
        ..csrf = 'csrf';

      final dio = Dio(BaseOptions(baseUrl: 'https://leetcode.com'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        return ResponseBody.fromString('{"error":"rate limit"}', 429, headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
          'retry-after': ['1'],
        });
      });

      final client = LeetCodeAuthClient(
        dio: dio,
        secureStore: store,
        delayFn: (_) async {},
      );
      final res = await client.validateSession();
      expect(res.isValid, isFalse);
      expect(res.errorCode, 'RATE_LIMITED');
    });

    test('validateSession resolves signed-in username cleanly', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://leetcode.com'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        return ResponseBody.fromString(
          '{"data":{"userStatus":{"isSignedIn":true,"username":"kamalesh57"}}}',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final client = LeetCodeAuthClient(
        dio: dio,
        secureStore: _FakeSecureStore(),
        delayFn: (_) async {},
      );
      final res = await client.validateSession(
        sessionCookie: 'fresh_cookie',
        csrfToken: 'fresh_csrf',
      );
      expect(res.isValid, isTrue);
      expect(res.username, 'kamalesh57');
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
