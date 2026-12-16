import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/path_builder.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemSecureStore extends Fake implements SecureStore {
  String? token;
  String? scope;

  @override
  Future<String?> getGitHubToken() async => token;

  @override
  Future<void> saveGitHubToken(String value) async {
    token = value;
  }

  @override
  Future<void> deleteGitHubToken() async {
    token = null;
    scope = null;
  }

  @override
  Future<String?> getGitHubScope() async => scope;

  @override
  Future<void> saveGitHubScope(String value) async {
    scope = value;
  }
}

void main() {
  group('Phase 4: Fake GitHub Server End-to-End Suite', () {
    late HttpServer server;
    late String baseUrl;
    late _MemSecureStore store;
    late AppDatabase db;

    // Fake GitHub server mutable state
    late bool tokenRevoked;
    late String oauthScope;
    late String defaultBranch;
    late int createRepoStatus;
    late bool createRepoVerifiedViaGet;
    late Map<String, ({String sha, String content})> repoFiles;
    late int putConflictOnceRemaining;
    late int rateLimitOnceRemaining;
    late int failTreeOnSlugCounter;
    late int blobCreateCalls;
    late String headSha;
    late int pollCount;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      store = _MemSecureStore()
        ..token = 'gho_valid_test_token'
        ..scope = 'public_repo';

      tokenRevoked = false;
      oauthScope = 'public_repo';
      defaultBranch = 'develop';
      createRepoStatus = 201;
      createRepoVerifiedViaGet = false;
      repoFiles = {
        'README.md': (sha: 'readme_sha_1', content: '# Repo\n'),
      };
      putConflictOnceRemaining = 0;
      rateLimitOnceRemaining = 0;
      failTreeOnSlugCounter = 0;
      blobCreateCalls = 0;
      headSha = 'commit_head_001';
      pollCount = 0;

      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUrl = 'http://${server.address.host}:${server.port}';

      server.listen((req) async {
        final path = req.uri.path;
        final method = req.method;
        final rawBody = await utf8.decodeStream(req);
        final trimmedBody = rawBody.trim();
        final body = trimmedBody.startsWith('{')
            ? jsonDecode(trimmedBody) as Map<String, dynamic>
            : (trimmedBody.isNotEmpty
                ? Uri.splitQueryString(trimmedBody)
                : <String, dynamic>{});

        void sendJson(int status, Object data, {Map<String, String>? headers}) {
          req.response.statusCode = status;
          req.response.headers.contentType = ContentType.json;
          headers?.forEach((k, v) => req.response.headers.set(k, v));
          req.response.write(jsonEncode(data));
        }

        if (method == 'POST' && path == '/login/device/code') {
          sendJson(200, {
            'device_code': 'dev_123',
            'user_code': 'ABCD-1234',
            'verification_uri': 'https://github.com/login/device',
            'expires_in': 900,
            'interval': 1,
          });
        } else if (method == 'POST' && path == '/login/oauth/access_token') {
          pollCount++;
          if (pollCount == 1) {
            sendJson(200, {'error': 'authorization_pending'});
          } else {
            sendJson(200, {
              'access_token': 'gho_fresh_device_token',
              'token_type': 'bearer',
              'scope': oauthScope,
            });
          }
        } else if (method == 'GET' && path == '/user') {
          if (tokenRevoked) {
            sendJson(401, {'message': 'Bad credentials'});
          } else {
            sendJson(
              200,
              {'login': 'test_octocat', 'id': 42, 'name': 'Test Octocat'},
              headers: {
                'x-oauth-scopes': oauthScope,
                'x-ratelimit-remaining': '4999',
                'x-ratelimit-limit': '5000',
              },
            );
          }
        } else if (method == 'POST' && path == '/user/repos') {
          if (createRepoStatus == 422) {
            sendJson(422, {
              'message': 'Repository creation failed.',
              'errors': [
                {'message': 'name already exists on this account'},
              ],
            });
          } else {
            expect(body['auto_init'], isTrue);
            sendJson(201, {
              'id': 77,
              'name': body['name'],
              'full_name': 'test_octocat/${body['name']}',
              'private': body['private'] ?? false,
              'default_branch': defaultBranch,
              'permissions': {'push': true},
            });
          }
        } else if (method == 'GET' && path == '/repos/test_octocat/my-sols') {
          createRepoVerifiedViaGet = true;
          sendJson(200, {
            'id': 77,
            'name': 'my-sols',
            'full_name': 'test_octocat/my-sols',
            'private': false,
            'default_branch': defaultBranch,
            'permissions': {'push': true},
            'size': 10,
          });
        } else if (path.startsWith('/repos/test_octocat/my-sols/contents/')) {
          final repoRel = Uri.decodeComponent(
            path.substring('/repos/test_octocat/my-sols/contents/'.length),
          );
          if (method == 'GET') {
            final existing = repoFiles[repoRel];
            if (existing == null) {
              sendJson(404, {'message': 'Not Found'});
            } else {
              sendJson(200, {
                'sha': existing.sha,
                'content': base64Encode(utf8.encode(existing.content)),
              });
            }
          } else if (method == 'PUT') {
            if (putConflictOnceRemaining > 0) {
              putConflictOnceRemaining--;
              sendJson(409, {'message': 'SHA mismatch'});
            } else {
              final decoded = utf8.decode(
                base64Decode((body['content'] as String).replaceAll('\n', '')),
              );
              final newSha = 'file_sha_${repoFiles.length + 10}';
              repoFiles[repoRel] = (sha: newSha, content: decoded);
              sendJson(200, {
                'content': {'sha': newSha},
                'commit': {
                  'sha': 'c_$newSha',
                  'html_url': '$baseUrl/c/$newSha'
                },
              });
            }
          }
        } else if (method == 'GET' &&
            path.startsWith('/repos/test_octocat/my-sols/git/ref/heads/')) {
          sendJson(200, {
            'object': {'sha': headSha},
          });
        } else if (method == 'GET' &&
            path.startsWith('/repos/test_octocat/my-sols/git/commits/')) {
          sendJson(200, {
            'tree': {'sha': 'base_tree_001'},
          });
        } else if (method == 'POST' &&
            path == '/repos/test_octocat/my-sols/git/blobs') {
          if (rateLimitOnceRemaining > 0) {
            rateLimitOnceRemaining--;
            sendJson(
              403,
              {'message': 'You have exceeded a secondary rate limit.'},
              headers: {'retry-after': '1'},
            );
          } else {
            blobCreateCalls++;
            final contentStr = body['content'] as String? ?? '';
            if (failTreeOnSlugCounter > 0 &&
                utf8.decode(base64Decode(contentStr)).contains('FAIL_ME')) {
              failTreeOnSlugCounter--;
              sendJson(422, {'message': 'Simulated validation error'});
            } else {
              sendJson(201, {'sha': 'blob_$blobCreateCalls'});
            }
          }
        } else if (method == 'POST' &&
            path == '/repos/test_octocat/my-sols/git/trees') {
          sendJson(201, {'sha': 'tree_new_$blobCreateCalls'});
        } else if (method == 'POST' &&
            path == '/repos/test_octocat/my-sols/git/commits') {
          sendJson(201, {'sha': 'commit_new_$blobCreateCalls'});
        } else if (method == 'PATCH' &&
            path.startsWith('/repos/test_octocat/my-sols/git/refs/heads/')) {
          headSha = body['sha'] as String;
          sendJson(200, {
            'object': {'sha': headSha},
          });
        } else {
          sendJson(404, {'message': 'Unhandled $method $path'});
        }

        await req.response.close();
      });
    });

    tearDown(() async {
      await db.close();
      await server.close(force: true);
    });

    GitHubAuthClient makeAuthClient() {
      final authDio = Dio(BaseOptions(baseUrl: baseUrl));
      authDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final uri = options.uri;
            final target = Uri.parse(baseUrl).replace(
              path: uri.path,
              queryParameters:
                  uri.queryParameters.isEmpty ? null : uri.queryParameters,
            );
            options.path = target.toString();
            handler.next(options);
          },
        ),
      );
      return GitHubAuthClient(
        dio: authDio,
        delayFn: (_) async {},
      );
    }

    GitDataClient makeGitClient() => GitDataClient(
          dio: Dio(BaseOptions(baseUrl: baseUrl)),
          tokenProvider: store.getGitHubToken,
          circuitBreaker: CircuitBreaker(
            serviceName: 'test_gh',
            failureThreshold: 10,
          ),
          delayFn: (_) async {},
        );

    test('Device Flow, /user scope validation, and 401 revoked token',
        () async {
      final auth = makeAuthClient();
      final dev = await auth.requestDeviceCode(clientId: 'Ov23liTestClient');
      expect(dev.userCode, 'ABCD-1234');

      final tok = await auth.pollForAccessTokenWithScope(
        deviceCode: dev.deviceCode,
        interval: 0,
        expiresIn: 60,
        clientId: 'Ov23liTestClient',
      );
      expect(tok.accessToken, 'gho_fresh_device_token');
      expect(tok.scope, 'public_repo');

      final user = await auth.fetchAuthenticatedUser(tok.accessToken);
      expect(user.login, 'test_octocat');
      expect(user.hasPublicAccess, isTrue);
      expect(user.hasPrivateAccess, isFalse);

      tokenRevoked = true;
      await expectLater(
        () => auth.fetchAuthenticatedUser(tok.accessToken),
        throwsA(isA<GitHubAuthException>()),
      );
    });

    test(
      'Repository creation uses auto_init + verifying GET, detects non-main branch, and maps 422 already exists',
      () async {
        final git = makeGitClient();
        final created = await git.createRepository(
          name: 'my-sols',
          isPrivate: false,
          initReadme: true,
        );
        expect(createRepoVerifiedViaGet, isTrue);
        expect(created.defaultBranch, 'develop');

        final checks = await git.testConnectionChecks(
          owner: 'test_octocat',
          repo: 'my-sols',
          branch: created.defaultBranch,
        );
        expect(checks.every((c) => c.passed), isTrue);

        createRepoStatus = 422;
        await expectLater(
          () => git.createRepository(name: 'my-sols', isPrivate: false),
          throwsA(isA<GitHubRepoAlreadyExistsException>()),
        );
      },
    );

    test(
      'Contents API create, SHA update, 409 SHA conflict retry, and Unicode NFC normalization',
      () async {
        final git = makeGitClient();

        // Decomposed Unicode NFD `Caf\u0065\u0301` normalizes cleanly to composed NFC
        final nfcPath = GitHubPathBuilder.validateAndNormalizeRepoPath(
          'solutions/Easy/0001-cafe\u0301/README.md',
          requiredPrefix: 'solutions',
        );
        expect(nfcPath, 'solutions/Easy/0001-caf\u00e9/README.md');

        final createRes = await git.putFileContent(
          owner: 'test_octocat',
          repo: 'my-sols',
          branch: 'develop',
          path: nfcPath,
          content: '# First\n',
          message: 'Add README',
        );
        expect(createRes.commitSha, isNotEmpty);

        // Existing-file update with stale SHA triggers 409 -> refetch SHA -> retry PUT once
        putConflictOnceRemaining = 1;
        final updateRes = await git.putFileContent(
          owner: 'test_octocat',
          repo: 'my-sols',
          branch: 'develop',
          path: nfcPath,
          content: '# Updated\n',
          message: 'Update README',
          sha: 'stale_sha',
        );
        expect(updateRes.commitSha, isNotEmpty);
        expect(repoFiles[nfcPath]?.content, '# Updated\n');
      },
    );

    test(
      'GitHubSyncPipeline handles rate-limit retry, unchanged skip, partial failures, pushOnlyFailed, and 20-file batch',
      () async {
        final auth = makeAuthClient();
        final git = makeGitClient();
        final pipeline = GitHubSyncPipeline(
          db: db,
          gitDataClient: git,
          secureStore: store,
          authClient: auth,
          delayFn: (_) async {},
        );

        await db.repoSettingsDao.updateSettings(
          const RepoSettingsCompanion(
            repoOwner: Value('test_octocat'),
            repoName: Value('my-sols'),
            defaultBranch: Value('develop'),
            syncFolder: Value('solutions'),
          ),
        );

        // Seed 3 solves: 2 valid, 1 failing on first try due to 422 simulation
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'a-1',
            title: 'Two Sum',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: DateTime.utc(2026, 6, 1),
            externalId: const Value('1'),
            problemNumber: const Value('1'),
            slug: const Value('two-sum'),
            language: const Value('python3'),
            solutionCode: const Value('def twoSum(): pass'),
            githubSyncState: const Value('pending'),
          ),
        );
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'a-2',
            title: 'Valid Palindrome',
            platform: 'LeetCode',
            topic: 'String',
            difficulty: 'Easy',
            completionDate: DateTime.utc(2026, 6, 2),
            externalId: const Value('125'),
            problemNumber: const Value('125'),
            slug: const Value('valid-palindrome'),
            language: const Value('python3'),
            solutionCode: const Value('# FAIL_ME first try'),
            githubSyncState: const Value('pending'),
          ),
        );
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'a-3',
            title: 'Missing Code Prob',
            platform: 'LeetCode',
            topic: 'DP',
            difficulty: 'Hard',
            completionDate: DateTime.utc(2026, 6, 3),
            slug: const Value('missing-code'),
            githubSyncState: const Value('pending'),
          ),
        );

        rateLimitOnceRemaining = 1; // Triggers 403 Retry-After backoff recovery
        failTreeOnSlugCounter = 1; // Causes a-2 to fail once

        final res1 = await pipeline.pushAllPending();
        expect(res1.pushed, 1);
        expect(res1.failed, 1);
        expect(res1.codeMissingCount, 1);

        // Retry ONLY failed (`a-2`), leaving `a-1` untouched
        final prevBlobs = blobCreateCalls;
        final retryRes = await pipeline.pushOnlyFailed();
        expect(retryRes.pushed, 1);
        expect(retryRes.failed, 0);
        expect(blobCreateCalls, greaterThan(prevBlobs));

        final pushStateA2 = await db.foundationDao.getGitHubPushState('a-2');
        expect(pushStateA2?.status, 'pushed');
        expect(pushStateA2?.lastPushedSha, isNotEmpty);

        // Re-running pushAllPending skips already synced items (0 new commits)
        final blobsBeforeUnchanged = blobCreateCalls;
        final resUnchanged = await pipeline.pushAllPending();
        expect(resUnchanged.pushed, 0);
        expect(blobCreateCalls, blobsBeforeUnchanged);

        // Now push a 20-file batch in one atomic commit
        for (var i = 10; i < 30; i++) {
          await db.activityDao.insertActivity(
            ActivitiesCompanion.insert(
              id: 'b-$i',
              title: 'Batch Problem $i',
              platform: 'LeetCode',
              topic: 'Graph',
              difficulty: 'Medium',
              completionDate: DateTime.utc(2026, 6, 5),
              problemNumber: Value('$i'),
              slug: Value('batch-$i'),
              language: const Value('cpp'),
              solutionCode: Value('int s$i() { return $i; }'),
              githubSyncState: const Value('pending'),
            ),
          );
        }
        final batchRes = await pipeline.pushAllPending();
        expect(batchRes.pushed, 20);
        expect(batchRes.failed, 0);
        expect(batchRes.remaining, 0);
      },
    );
  });
}
