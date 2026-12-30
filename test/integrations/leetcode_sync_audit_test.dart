import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:codeorbit/features/integrations/domain/webview_security_policy.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AuditInMemorySecureStore extends Fake implements SecureStore {
  String? session;
  String? csrf;
  bool deletedLeetCode = false;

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
    deletedLeetCode = true;
    session = null;
    csrf = null;
  }
}

void main() {
  group('LeetCode Sync, Data Integrity & Security Audit Regressions', () {
    late AppDatabase db;
    late _AuditInMemorySecureStore store;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      AppLogger.instance.clearBuffer();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      store = _AuditInMemorySecureStore()
        ..session = 'audit_sess_123'
        ..csrf = 'audit_csrf_456';
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'fetchAllAcceptedSubmissions deduplicates page-shift overlap and marks incomplete on stall or maxPages',
      () async {
        var step = 0;
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));

        server.listen((req) async {
          await utf8.decodeStream(req);
          req.response.statusCode = 200;
          req.response.headers.contentType = ContentType.json;
          step++;
          if (step == 1) {
            req.response.write(jsonEncode({
              'data': {
                'submissionList': {
                  'hasNext': true,
                  'lastKey': 'c1',
                  'submissions': [
                    {
                      'id': '101',
                      'title': 'Two Sum',
                      'titleSlug': 'two-sum',
                      'statusDisplay': 'Accepted',
                      'lang': 'python3',
                      'timestamp': '1700000200',
                    },
                    {
                      'id': '102',
                      'title': 'Add Two Numbers',
                      'titleSlug': 'add-two-numbers',
                      'statusDisplay': 'Accepted',
                      'lang': 'python3',
                      'timestamp': '1700000100',
                    },
                  ],
                },
              },
            }));
          } else if (step == 2) {
            // Simulates page boundary shift returning duplicate id '102' plus stalled empty third page test next
            req.response.write(jsonEncode({
              'data': {
                'submissionList': {
                  'hasNext': true,
                  'lastKey': 'c2',
                  'submissions': [
                    {
                      'id': '102',
                      'title': 'Add Two Numbers',
                      'titleSlug': 'add-two-numbers',
                      'statusDisplay': 'Accepted',
                      'lang': 'python3',
                      'timestamp': '1700000100',
                    },
                    {
                      'id': '103',
                      'title': 'Valid Parentheses',
                      'titleSlug': 'valid-parentheses',
                      'statusDisplay': 'Accepted',
                      'lang': 'python3',
                      'timestamp': '1700000050',
                    },
                  ],
                },
              },
            }));
          } else {
            // Server claims hasNext=true but returns empty page (stalled cursor)
            req.response.write(jsonEncode({
              'data': {
                'submissionList': {
                  'hasNext': true,
                  'lastKey': null,
                  'submissions': <Map<String, dynamic>>[],
                },
              },
            }));
          }
          await req.response.close();
        });

        final client = LeetCodeAuthClient(
          baseUrl: 'http://${server.address.host}:${server.port}',
          secureStore: store,
          delayFn: (_) async {},
          requestDelay: Duration.zero,
          circuitBreaker: CircuitBreaker(
            serviceName: 'audit_stall_${DateTime.now().microsecondsSinceEpoch}',
          ),
        );

        final subs = await client.fetchAllAcceptedSubmissions(pageSize: 2);
        expect(subs.map((s) => s.id).toList(), ['101', '102', '103']);
        expect(client.lastFetchWasCompleteHistory, isFalse,
            reason:
                'Stalled hasNext=true must never mark full history complete');

        // Also verify maxPages cutoff prevents false completeness
        step = 0;
        final truncated = await client.fetchAllAcceptedSubmissions(
          pageSize: 2,
          maxPages: 1,
        );
        expect(truncated.length, 2);
        expect(client.lastFetchWasCompleteHistory, isFalse);
      },
    );

    test(
      'username switch in public 20-cap mode never soft-deletes existing unmatched synced solves',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));

        final nowSec = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
        final recentTwenty = [
          for (var i = 1; i <= 20; i++)
            {
              'id': 'pub-$i',
              'title': 'Public Problem $i',
              'titleSlug': 'public-problem-$i',
              'timestamp': (nowSec - i * 60).toString(),
            },
        ];

        server.listen((req) async {
          final raw = await utf8.decodeStream(req);
          final body = jsonDecode(raw) as Map<String, dynamic>;
          final q = body['query'] as String? ?? '';
          req.response.statusCode = 200;
          req.response.headers.contentType = ContentType.json;

          if (q.contains('getUserProfile')) {
            req.response.write(jsonEncode({
              'data': {
                'matchedUser': {
                  'username': 'new_public_user',
                  'submitStatsGlobal': {
                    'acSubmissionNum': [
                      {'difficulty': 'All', 'count': 46},
                      {'difficulty': 'Easy', 'count': 20},
                      {'difficulty': 'Medium', 'count': 20},
                      {'difficulty': 'Hard', 'count': 6},
                    ],
                  },
                  'userCalendar': {
                    'streak': 3,
                    'totalActiveDays': 10,
                    'submissionCalendar': '{}',
                  },
                },
              },
            }));
          } else if (q.contains('recentAcSubmissions')) {
            req.response.write(jsonEncode({
              'data': {'recentAcSubmissionList': recentTwenty},
            }));
          } else {
            req.response.write(jsonEncode({'data': const <String, dynamic>{}}));
          }
          await req.response.close();
        });

        // Pre-seed old account and older synced solve that would NOT fit in top 20
        await db.connectedAccountDao.upsertAccount(
          ConnectedAccountsCompanion.insert(
            id: 'leetcode',
            platform: 'leetcode',
            username: 'old_user',
            mode: const Value('public'),
          ),
        );
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'older-synced-1',
            title: 'Older Synced Problem',
            platform: 'LeetCode',
            topic: 'DP',
            difficulty: 'Hard',
            completionDate: DateTime(2025, 1, 10),
            source: const Value('synced'),
            externalId: const Value('legacy-999'),
            slug: const Value('older-synced-problem'),
          ),
        );

        final pubClient = LeetCodePublicClient(
          baseUrl: 'http://${server.address.host}:${server.port}',
          delayFn: (_) async {},
        );
        final engine = SyncEngine(
          db: db,
          leetCodeClient: pubClient,
          secureStore: store,
          undoService: UndoService(db),
          repository: CodeOrbitRepository(db),
        );

        final res = await engine.connectAndInitialImport(
          platform: 'leetcode',
          username: 'new_public_user',
          mode: 'public',
        );

        expect(res.success, isTrue);
        expect(pubClient.lastPublicCapDetected, isTrue);
        final all = await db.activityDao.getAllActivities();
        expect(
          all.any((a) => a.slug == 'older-synced-problem'),
          isTrue,
          reason:
              'Capped 20-item public switch must NOT delete older synced solves',
        );
        final tombstones = await UndoService(db).getRecentlyDeleted();
        expect(tombstones, isEmpty);
      },
    );

    test(
      'transient 500 on one submissionDetail continues sync without losing other solves and skips fullDoneKey',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));

        final baseSec =
            DateTime.utc(2026, 7, 1, 12).millisecondsSinceEpoch ~/ 1000;
        server.listen((req) async {
          final raw = await utf8.decodeStream(req);
          final body = jsonDecode(raw) as Map<String, dynamic>;
          final q = body['query'] as String? ?? '';
          final vars = body['variables'] as Map<String, dynamic>? ?? {};

          if (q.contains('submissionDetails') && vars['submissionId'] == 501) {
            req.response.statusCode = 500;
            req.response.write('Internal Server Error');
            await req.response.close();
            return;
          }

          req.response.statusCode = 200;
          req.response.headers.contentType = ContentType.json;

          if (q.contains('getUserProfile')) {
            req.response.write(jsonEncode({
              'data': {
                'matchedUser': {
                  'username': 'auth_user',
                  'submitStatsGlobal': {
                    'acSubmissionNum': [
                      {'difficulty': 'All', 'count': 2},
                    ],
                  },
                  'userCalendar': {
                    'streak': 1,
                    'totalActiveDays': 1,
                    'submissionCalendar': '{}',
                  },
                },
              },
            }));
          } else if (q.contains('userStatus')) {
            req.response.write(jsonEncode({
              'data': {
                'userStatus': {
                  'isSignedIn': true,
                  'username': 'auth_user',
                  'isPremium': false,
                },
              },
            }));
          } else if (q.contains('submissionList')) {
            req.response.write(jsonEncode({
              'data': {
                'submissionList': {
                  'hasNext': false,
                  'lastKey': null,
                  'submissions': [
                    {
                      'id': '501',
                      'title': 'Broken Detail Problem',
                      'titleSlug': 'broken-detail-problem',
                      'statusDisplay': 'Accepted',
                      'lang': 'cpp',
                      'timestamp': baseSec.toString(),
                    },
                    {
                      'id': '502',
                      'title': 'Healthy Problem',
                      'titleSlug': 'healthy-problem',
                      'statusDisplay': 'Accepted',
                      'lang': 'python3',
                      'timestamp': (baseSec + 60).toString(),
                    },
                  ],
                },
              },
            }));
          } else if (q.contains('submissionDetails')) {
            req.response.write(jsonEncode({
              'data': {
                'submissionDetails': {
                  'code': 'class Solution: pass',
                  'lang': {'name': 'python3'},
                  'runtime': 5,
                  'memory': 12000000,
                  'topicTags': [
                    {'name': 'Hash Table'}
                  ],
                  'notes': 'Clean note',
                },
              },
            }));
          } else {
            req.response.write(jsonEncode({'data': const <String, dynamic>{}}));
          }
          await req.response.close();
        });

        final baseUrl = 'http://${server.address.host}:${server.port}';
        final pub =
            LeetCodePublicClient(baseUrl: baseUrl, delayFn: (_) async {});
        final auth = LeetCodeAuthClient(
          baseUrl: baseUrl,
          secureStore: store,
          publicClient: pub,
          delayFn: (_) async {},
          requestDelay: Duration.zero,
        );
        final engine = SyncEngine(
          db: db,
          leetCodeClient: pub,
          leetCodeAuthClient: auth,
          secureStore: store,
          undoService: UndoService(db),
          repository: CodeOrbitRepository(db),
        );

        // Existing synced problem from prior history should also be safe when detail fails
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

        final res = await engine.connectAndInitialImport(
          platform: 'leetcode',
          username: 'auth_user',
          mode: 'authenticated',
        );

        expect(res.success, isTrue);
        final rows = await db.activityDao.getAllActivities();
        expect(rows.any((r) => r.slug == 'broken-detail-problem'), isTrue);
        final healthy = rows.firstWhere((r) => r.slug == 'healthy-problem');
        expect(healthy.solutionCode, 'class Solution: pass');
        expect(rows.any((r) => r.slug == 'prior-synced'), isTrue,
            reason:
                'Partial detail failure must disable destructive unmatched cleanup');

        final fullDone = await db.foundationDao
            .getPreference('lc_full_history_done_auth_user');
        expect(fullDone, isNull,
            reason:
                'Incomplete detail run must keep full-history retry pending');
      },
    );

    test(
      'recordPracticeEvent deduplicates concurrent external IDs and repeated manual events without inflation',
      () async {
        final occurred = DateTime.utc(2026, 8, 1, 9, 30);

        // Concurrent inserts with same external submission ID
        await Future.wait([
          for (var i = 0; i < 5; i++)
            db.foundationDao.recordPracticeEvent(
              PracticeEventsCompanion.insert(
                id: 'evt-$i',
                canonicalKey: 'leetcode::two-sum',
                platform: 'LeetCode',
                externalSubmissionId: const Value('sub-777'),
                occurredAt: occurred,
                source: const Value('leetcode_auth'),
              ),
            ),
        ]);

        // Repeated manual/null-externalId events at identical timestamp/source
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
        expect(events.length, 2); // 1 external + 1 manual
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
                platform: const Value('leetcode'),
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
            platform: 'LeetCode',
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
            platform: 'LeetCode',
            problemTitle: 'Slugless Problem',
            problemSlug: '',
            difficulty: 'Medium',
            solvedAt: DateTime.utc(2026, 8, 3, 10),
          ),
        ]);

        final engine = SyncEngine(
          db: db,
          leetCodeClient: fake,
          secureStore: store,
          undoService: UndoService(db),
          repository: CodeOrbitRepository(db),
        );

        await engine.connectAndInitialImport(
          platform: 'leetcode',
          username: 'tester',
        );

        var rows = await db.activityDao.getAllActivities();
        expect(rows.any((r) => r.externalId == 'keep-sub-1'), isTrue,
            reason: 'Empty slug must not match unrelated tombstone empty slug');

        await db.foundationDao
            .setPreference('lc_full_history_done_tester', 'true');
        await engine.disconnectAccount(
          platform: 'leetcode',
          deleteImportedData: true,
        );

        expect(store.deletedLeetCode, isTrue);
        expect(
          await db.foundationDao.getPreference('lc_full_history_done_tester'),
          isNull,
        );
        expect(await db.foundationDao.getSyncState('leetcode'), isNull);
        rows = await db.activityDao.getAllActivities();
        expect(rows.length, 1);
        expect(rows.first.id, 'manual-stay');
        expect(rows.first.notes, 'Keep my manual notes');
      },
    );

    test(
      'AppLogger redacts secrets inside DioException errors and WebViewSecurityPolicy blocks unsafe schemes/hosts',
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
          WebViewSecurityPolicy.isAllowedLoginNavigationUri(
            Uri.parse('https://leetcode.com/accounts/login/'),
          ),
          isTrue,
        );
        expect(
          WebViewSecurityPolicy.isAllowedLoginNavigationUri(
            Uri.parse('http://leetcode.com/accounts/login/'),
          ),
          isFalse,
        );
        expect(
          WebViewSecurityPolicy.isAllowedLoginNavigationUri(
            Uri.parse('javascript:alert(1)'),
          ),
          isFalse,
        );
        expect(
          WebViewSecurityPolicy.isAllowedLoginNavigationUri(
            Uri.parse('file:///etc/passwd'),
          ),
          isFalse,
        );
        expect(
          WebViewSecurityPolicy.isAllowedLoginNavigationUri(
            Uri.parse('https://attacker@leetcode.com/login'),
          ),
          isFalse,
        );
        expect(
          WebViewSecurityPolicy.isAllowedSolveNavigationUri(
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
  String get platformId => 'leetcode';

  @override
  Future<bool> validateUser(String username, {String? operationId}) async =>
      true;

  @override
  Future<PlatformUserStats> fetchUserStats(
    String username, {
    String? operationId,
  }) async {
    return PlatformUserStats(
      username: username,
      platform: 'LeetCode',
      totalSolved: _subs.length,
      easySolved: 0,
      mediumSolved: _subs.length,
      hardSolved: 0,
      currentStreak: 1,
      totalActiveDays: 1,
    );
  }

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
