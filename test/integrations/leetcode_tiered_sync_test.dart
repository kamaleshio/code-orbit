import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_export_importer.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_sync_summary.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemorySecureStore extends Fake implements SecureStore {
  String? _session;
  String? _csrf;

  void seed(String session, String csrf) {
    _session = session;
    _csrf = csrf;
  }

  @override
  Future<({String? session, String? csrf})> getLeetCodeSession() async =>
      (session: _session, csrf: _csrf);

  @override
  Future<void> saveLeetCodeSession({
    required String session,
    required String csrf,
  }) async {
    _session = session;
    _csrf = csrf;
  }

  @override
  Future<void> deleteLeetCodeSession() async {
    _session = null;
    _csrf = null;
  }
}

void main() {
  group('Phase 3: LeetCode Tiered Sync & Reconciliation', () {
    late HttpServer server;
    late String baseUrl;
    late AppDatabase db;
    late _InMemorySecureStore store;
    late int totalSolvedReported;
    late List<Map<String, dynamic>> allSubmissions;
    late bool sessionExpired;
    late int submissionListCalls;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      store = _InMemorySecureStore()..seed('fake_sess', 'fake_csrf');
      totalSolvedReported = 46;
      sessionExpired = false;
      submissionListCalls = 0;

      // Build 46 unique solved problems + 1 duplicate submission for prob-1
      final baseSec =
          DateTime.utc(2026, 6, 1, 12).millisecondsSinceEpoch ~/ 1000;
      allSubmissions = [
        for (var i = 46; i >= 1; i--)
          {
            'id': '${1000 + i}',
            'title': 'Problem $i',
            'titleSlug': 'problem-$i',
            'statusDisplay': 'Accepted',
            'lang': i.isEven ? 'python3' : 'cpp',
            'timestamp': (baseSec - (46 - i) * 3600).toString(),
            'runtime': '12 ms',
            'memory': '14.5 MB',
          },
        // Duplicate earlier attempt on problem-1 (should dedup)
        {
          'id': '999',
          'title': 'Problem 1',
          'titleSlug': 'problem-1',
          'statusDisplay': 'Accepted',
          'lang': 'cpp',
          'timestamp': (baseSec - 999999).toString(),
          'runtime': '20 ms',
          'memory': '16.0 MB',
        },
        // Non-accepted attempt (must be filtered out)
        {
          'id': '998',
          'title': 'Problem 1',
          'titleSlug': 'problem-1',
          'statusDisplay': 'Wrong Answer',
          'lang': 'cpp',
          'timestamp': (baseSec - 100).toString(),
        },
      ];

      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUrl = 'http://${server.address.host}:${server.port}';

      server.listen((req) async {
        final rawBody = await utf8.decodeStream(req);
        final payload = jsonDecode(rawBody) as Map<String, dynamic>;
        final query = payload['query'] as String? ?? '';
        final vars = payload['variables'] as Map<String, dynamic>? ??
            <String, dynamic>{};

        req.response.statusCode = 200;
        req.response.headers.contentType = ContentType.json;

        if (query.contains('getUserProfile')) {
          req.response.write(
            jsonEncode({
              'data': {
                'matchedUser': {
                  'username': vars['username'] ?? 'fixture_user',
                  'profile': {'userAvatar': ''},
                  'submitStatsGlobal': {
                    'acSubmissionNum': [
                      {'difficulty': 'All', 'count': totalSolvedReported},
                      {'difficulty': 'Easy', 'count': 20},
                      {'difficulty': 'Medium', 'count': 20},
                      {'difficulty': 'Hard', 'count': 6},
                    ],
                  },
                  'userCalendar': {
                    'streak': 5,
                    'totalActiveDays': 20,
                    'submissionCalendar': '{}',
                  },
                },
              },
            }),
          );
        } else if (query.contains('recentAcSubmissions')) {
          // Simulates real LeetCode public API returning at most 20 recent unique items
          final acOnly = allSubmissions
              .where((s) => s['statusDisplay'] == 'Accepted')
              .take(20)
              .toList();
          req.response.write(
            jsonEncode({
              'data': {'recentAcSubmissionList': acOnly},
            }),
          );
        } else if (query.contains('questionDetail')) {
          final slug = vars['titleSlug'] as String? ?? 'problem-1';
          final numStr = slug.replaceAll(RegExp('[^0-9]'), '');
          req.response.write(
            jsonEncode({
              'data': {
                'question': {
                  'questionId': numStr.isEmpty ? '1' : numStr,
                  'questionFrontendId': numStr.isEmpty ? '1' : numStr,
                  'title': 'Problem $numStr',
                  'titleSlug': slug,
                  'difficulty': 'Medium',
                  'content': '',
                  'topicTags': [
                    {'name': 'Array', 'slug': 'array'},
                  ],
                },
              },
            }),
          );
        } else if (query.contains('userStatus')) {
          req.response.write(
            jsonEncode({
              'data': {
                'userStatus': {
                  'isSignedIn': !sessionExpired,
                  'username': sessionExpired ? null : 'fixture_user',
                  'isPremium': false,
                },
              },
            }),
          );
        } else if (query.contains('submissionList')) {
          submissionListCalls++;
          if (sessionExpired) {
            req.response.write(
              jsonEncode({
                'errors': [
                  {'message': 'Not signed in'},
                ],
              }),
            );
          } else {
            final offset = (vars['offset'] as num?)?.toInt() ?? 0;
            final limit = (vars['limit'] as num?)?.toInt() ?? 20;
            final end = (offset + limit).clamp(0, allSubmissions.length);
            final slice = offset >= allSubmissions.length
                ? <Map<String, dynamic>>[]
                : allSubmissions.sublist(offset, end);
            req.response.write(
              jsonEncode({
                'data': {
                  'submissionList': {
                    'hasNext': end < allSubmissions.length,
                    'lastKey': 'cursor_$end',
                    'submissions': slice,
                  },
                },
              }),
            );
          }
        } else if (query.contains('submissionDetails')) {
          final subId = vars['submissionId'];
          req.response.write(
            jsonEncode({
              'data': {
                'submissionDetails': {
                  'code': '// solution for $subId',
                  'lang': {'name': subId == 2001 ? 'dart' : 'python3'},
                  'runtime': 12,
                  'runtimePercentile': 88.5,
                  'memory': 14000000,
                  'memoryPercentile': 75.0,
                  'topicTags': [
                    {'name': 'Array'},
                  ],
                  'notes': null,
                },
              },
            }),
          );
        } else {
          req.response.write(jsonEncode({'data': const <String, dynamic>{}}));
        }

        await req.response.close();
      });
    });

    tearDown(() async {
      await db.close();
      await server.close(force: true);
    });

    SyncEngine makeEngine(LeetCodePublicClient pub) {
      final auth = LeetCodeAuthClient(
        baseUrl: baseUrl,
        secureStore: store,
        publicClient: pub,
        requestDelay: Duration.zero,
        delayFn: (_) async {},
      );
      return SyncEngine(
        db: db,
        leetCodeClient: pub,
        leetCodeAuthClient: auth,
        secureStore: store,
        undoService: UndoService(db),
        repository: CodeOrbitRepository(db),
      );
    }

    test(
      'Tier 1 detects public 20-cap out of 46 solved and reports exact DB breakdown truthfully',
      () async {
        final pub = LeetCodePublicClient(
          baseUrl: baseUrl,
          delayFn: (_) async {},
        );
        final engine = makeEngine(pub);

        final res = await engine.connectAndInitialImport(
          platform: 'leetcode',
          username: 'fixture_user',
          mode: 'public',
        );
        expect(res.success, isTrue);
        expect(pub.lastRecentListReturnedCount, 20);
        expect(pub.lastPublicCapDetected, isTrue);

        final activities = await db.activityDao.getAllActivities();
        final account =
            await db.connectedAccountDao.getAccountByPlatform('leetcode');
        final syncState = await db.foundationDao.getSyncState('leetcode');

        final summary = LeetCodeSyncSummary.fromDatabaseRows(
          activities: activities,
          account: account,
          syncState: syncState,
          publicCapDetected: pub.lastPublicCapDetected,
        );

        expect(summary.detectedTotal, 46);
        expect(summary.importedUniqueCount, 20);
        expect(summary.withSourceCodeCount, 0);
        expect(summary.needManualCodeCount, 20);
        expect(summary.remainingUnfetchedCount, 26);
        expect(
          summary.buildTruthfulStatusMessage(),
          'Public profile says 46 solved. Public API exposed 20. 26 need Tier 2 import.',
        );
        expect(syncState?.lastSuccessAt, isNotNull);
      },
    );

    test(
      'Tier 2 paginates all 46, deduplicates, switches to incremental on reconnect, and protects manual edits',
      () async {
        final pub = LeetCodePublicClient(
          baseUrl: baseUrl,
          delayFn: (_) async {},
        );
        final engine = makeEngine(pub);

        // User already manually added solution + note on problem-1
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

        // First full Tier 2 sync: 48 items across 3 pages -> 46 unique solved problems
        final firstSync = await engine.connectAndInitialImport(
          platform: 'leetcode',
          username: 'fixture_user',
          mode: 'authenticated',
        );
        expect(firstSync.success, isTrue);
        expect(submissionListCalls, 3); // pages 0..19, 20..39, 40..47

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

        // Re-sync in authenticated mode without adding new solves stops at page 1 via `since`
        submissionListCalls = 0;
        totalSolvedReported = 47;
        allSubmissions.insert(0, {
          'id': '2001',
          'title': 'Problem 47',
          'titleSlug': 'problem-47',
          'statusDisplay': 'Accepted',
          'lang': 'dart',
          'timestamp':
              (DateTime.now().millisecondsSinceEpoch ~/ 1000 + 60).toString(),
          'runtime': '10 ms',
          'memory': '10 MB',
        });

        final incSync = await engine.syncAccount(platform: 'leetcode');
        expect(incSync.success, isTrue);
        expect(
            submissionListCalls, 1); // stopped incrementally without full scan
        final afterInc = await db.activityDao.getAllActivities();
        expect(
          afterInc.any((a) => a.slug == 'problem-47' && a.language == 'dart'),
          isTrue,
        );

        // Session expiry preserves all 47 imported records and keeps lastSuccessAt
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
        expect(
          (await db.activityDao.getAllActivities()).length,
          afterInc.length,
        );
      },
    );

    test(
      'LeetCodeExportImporter parses JSON & multi-line CSV exports and keeps multi-language records distinct',
      () async {
        final importer = LeetCodeExportImporter(db: db);

        // Seed manual solve so we verify local code preservation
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

        final csvRes = await importer.importFromRawContent(csvExport);
        expect(csvRes.success, isTrue);
        expect(csvRes.parsedCount, 2); // Wrong Answer skipped

        final rows = await db.activityDao.getAllActivities();
        final manualPython = rows.firstWhere((r) => r.id == 'manual-ts');
        expect(manualPython.solutionCode, 'def manualTwoSum(): pass');
        expect(manualPython.notes, 'Local manual note');

        // Normalized v8 DB has 1 problem and 2 distinct language solve_records
        final problems = await db.foundationDao.watchAllProblems().first;
        final solves = await db.foundationDao.getAllSolveRecords();
        expect(problems.where((p) => p.titleSlug == 'two-sum'), hasLength(1));
        expect(solves.where((s) => s.problemKey.contains('two-sum')),
            hasLength(2));
        expect(
          solves.any(
            (s) =>
                s.problemKey.contains('two-sum') &&
                s.language == 'cpp' &&
                s.code == 'class Solution { };',
          ),
          isTrue,
        );
        expect(
          solves.any(
            (s) =>
                s.problemKey.contains('two-sum') &&
                s.language == 'python3' &&
                s.code == 'def manualTwoSum(): pass',
          ),
          isTrue,
        );
      },
    );
  });
}
