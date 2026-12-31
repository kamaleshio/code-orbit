import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_importer.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_submission_deduplicator.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryGitHubStore extends Fake implements SecureStore {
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
  group('Authorized GitHub OAuth LeetCode Pagination & Tree Sync Tests', () {
    late AppDatabase db;
    late _InMemoryGitHubStore store;
    late HttpServer server;
    late String baseUrl;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      store = _InMemoryGitHubStore()..githubToken = 'gho_valid_oauth_token';
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUrl = 'http://${server.address.host}:${server.port}';
    });

    tearDown(() async {
      await db.close();
      await server.close(force: true);
    });

    test(
        'GitDataClient & GitHubRepoImporter paginate truncated trees and import >20 problems',
        () async {
      // Simulate 25 problem folders across two paginated subtrees under `truncated: true`.
      const problemsCount = 25;
      server.listen((req) async {
        final path = req.uri.path;
        req.response.headers.contentType = ContentType.json;

        if (path == '/user') {
          req.response.statusCode = 200;
          req.response.write(jsonEncode({'login': 'kamaleshio', 'id': 42}));
        } else if (path ==
            '/repos/kamaleshio/leetcode-solutions/git/trees/main') {
          req.response.statusCode = 200;
          req.response.write(jsonEncode({
            'sha': 'root-sha',
            'truncated': true,
            'tree': [
              {
                'path': '0001-two-sum',
                'type': 'tree',
                'sha': 'tree-batch-1',
              },
              {
                'path': 'solutions',
                'type': 'tree',
                'sha': 'tree-batch-2',
              },
            ],
          }));
        } else if (path ==
            '/repos/kamaleshio/leetcode-solutions/git/trees/tree-batch-1') {
          req.response.statusCode = 200;
          req.response.write(jsonEncode({
            'sha': 'tree-batch-1',
            'truncated': false,
            'tree': [
              {
                'path': '0001-two-sum.py',
                'type': 'blob',
                'sha': 'blob-1',
              },
              {
                'path': 'README.md',
                'type': 'blob',
                'sha': 'readme-1',
              },
            ],
          }));
        } else if (path ==
            '/repos/kamaleshio/leetcode-solutions/git/trees/tree-batch-2') {
          req.response.statusCode = 200;
          req.response.write(jsonEncode({
            'sha': 'tree-batch-2',
            'truncated': false,
            'tree': [
              for (var i = 2; i <= problemsCount; i++) ...[
                {
                  'path':
                      '${i.toString().padLeft(4, '0')}-problem-$i/solution.py',
                  'type': 'blob',
                  'sha': 'blob-$i',
                },
                {
                  'path':
                      '${i.toString().padLeft(4, '0')}-problem-$i/README.md',
                  'type': 'blob',
                  'sha': 'readme-$i',
                },
              ],
            ],
          }));
        } else if (path.contains('/git/blobs/')) {
          final sha = path.split('/').last;
          final idx = int.tryParse(sha.replaceAll(RegExp('[^0-9]'), '')) ?? 1;
          final isReadme = sha.startsWith('readme-');
          final content = isReadme
              ? '<h2><a href="https://leetcode.com/problems/${idx == 1 ? 'two-sum' : 'problem-$idx'}/">$idx. ${idx == 1 ? 'Two Sum' : 'Problem $idx'}</a></h2><h3>Easy</h3><p>Statement for problem $idx.</p>'
              : 'class Solution:\n    def solve(self):\n        return $idx';
          req.response.statusCode = 200;
          req.response.write(jsonEncode({
            'content': base64Encode(utf8.encode(content)),
          }));
        } else {
          req.response.statusCode = 404;
          req.response.write('{"message":"Not Found"}');
        }
        await req.response.close();
      });

      final dio = Dio(BaseOptions(baseUrl: baseUrl));
      final gitClient = GitDataClient(
        dio: dio,
        tokenProvider: store.getGitHubToken,
      );
      final importer = GitHubRepoImporter(
        gitClient: gitClient,
        db: db,
      );
      final authClient = GitHubAuthClient(dio: dio);

      final engine = SyncEngine(
        db: db,
        secureStore: store,
        gitHubAuthClient: authClient,
        gitHubRepoImporter: importer,
      );

      final res = await engine.connectLeetCodeViaGitHub(
        owner: 'kamaleshio',
        repo: 'leetcode-solutions',
        branch: 'main',
      );

      expect(res.success, isTrue);
      expect(res.importedCount, problemsCount);
      expect(store.scrubbedLeetCode, isTrue);

      final activities = await db.activityDao.getAllActivities();
      expect(activities, hasLength(problemsCount));
      final twoSum = activities.firstWhere((a) => a.slug == 'two-sum');
      expect(twoSum.solutionCode, contains('return 1'));

      final account =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      expect(account?.mode, 'github_oauth');
      expect(account?.importedCount, problemsCount);
    });

    test(
        'LeetCodeSubmissionDeduplicator keeps latest Accepted per problem+lang and earliest date',
        () {
      final t1 = DateTime.utc(2026, 1, 1);
      final t2 = DateTime.utc(2026, 1, 5);
      final t3 = DateTime.utc(2026, 1, 3);
      final result =
          LeetCodeSubmissionDeduplicator.deduplicateByProblemAndLanguage([
        PlatformSubmission(
          id: '1',
          platform: 'LeetCode',
          problemTitle: 'Two Sum',
          problemSlug: 'two-sum',
          difficulty: 'Easy',
          solvedAt: t1,
          language: 'python3',
        ),
        PlatformSubmission(
          id: '2',
          platform: 'LeetCode',
          problemTitle: 'Two Sum',
          problemSlug: 'two-sum',
          difficulty: 'Easy',
          solvedAt: t2,
          language: 'python3',
        ),
        PlatformSubmission(
          id: '3',
          platform: 'LeetCode',
          problemTitle: 'Two Sum',
          problemSlug: 'two-sum',
          difficulty: 'Easy',
          solvedAt: t3,
          language: 'cpp',
        ),
      ]);

      expect(result.latestPerProblemAndLang.length, 2);
      expect(
          result.latestPerProblemAndLang.map((e) => e.id).toSet(), {'2', '3'});
      expect(result.earliestSolvedAtBySlug['two-sum'], t1);
    });

    test(
        'handles GitHub 403/429 rate-limit cleanly during repository tree fetch',
        () async {
      server.listen((req) async {
        req.response.statusCode = 403;
        req.response.headers.contentType = ContentType.json;
        req.response.headers.set('x-ratelimit-remaining', '0');
        req.response.write('{"message":"API rate limit exceeded"}');
        await req.response.close();
      });

      final dio = Dio(BaseOptions(baseUrl: baseUrl));
      final importer = GitHubRepoImporter(
        gitClient: GitDataClient(
          dio: dio,
          tokenProvider: store.getGitHubToken,
        ),
        db: db,
      );

      final res = await importer.importFromRepository(
        owner: 'kamaleshio',
        repo: 'leetcode-solutions',
      );
      expect(res.success, isFalse);
      expect(res.error?.toLowerCase(), contains('rate limit'));
    });
  });
}
