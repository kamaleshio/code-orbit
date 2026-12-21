import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_file_formatter.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/data/github/path_builder.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  group('GitHubRepoLinkParser', () {
    test('parses HTTPS, HTTP, .git suffix, trailing slash, and user/repo', () {
      expect(
        GitHubRepoLinkParser.parse('https://github.com/octocat/code-orbit'),
        const ParsedGitHubRepo(owner: 'octocat', repo: 'code-orbit'),
      );
      expect(
        GitHubRepoLinkParser.parse('https://github.com/octocat/code-orbit/'),
        const ParsedGitHubRepo(owner: 'octocat', repo: 'code-orbit'),
      );
      expect(
        GitHubRepoLinkParser.parse('https://github.com/octocat/code-orbit.git'),
        const ParsedGitHubRepo(owner: 'octocat', repo: 'code-orbit'),
      );
      expect(
        GitHubRepoLinkParser.parse(
            'http://github.com/octocat/hello.world.git/'),
        const ParsedGitHubRepo(owner: 'octocat', repo: 'hello.world'),
      );
      expect(
        GitHubRepoLinkParser.parse('github.com/octocat/code-orbit'),
        const ParsedGitHubRepo(owner: 'octocat', repo: 'code-orbit'),
      );
      expect(
        GitHubRepoLinkParser.parse('octocat/code-orbit'),
        const ParsedGitHubRepo(owner: 'octocat', repo: 'code-orbit'),
      );
    });

    test('rejects invalid links, non-GitHub hosts, and malformed paths', () {
      expect(GitHubRepoLinkParser.parse(''), isNull);
      expect(GitHubRepoLinkParser.parse('   '), isNull);
      expect(GitHubRepoLinkParser.parse('only-owner'), isNull);
      expect(GitHubRepoLinkParser.parse('https://gitlab.com/a/b'), isNull);
      expect(
        GitHubRepoLinkParser.parse('https://github.com/a/b/tree/main'),
        isNull,
      );
      expect(GitHubRepoLinkParser.parse('owner with space/repo'), isNull);
      expect(GitHubRepoLinkParser.parse('owner/..'), isNull);
    });
  });

  group('GitHubErrorMapper (Step A1)', () {
    test('maps HTTP status codes accurately and never mistakes 404 for offline',
        () {
      final req = RequestOptions(path: '/repos/a/b');
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: req, statusCode: 401),
          ),
        ),
        'Sign in again',
      );
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: req, statusCode: 403),
          ),
        ),
        'No permission or rate limited',
      );
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: req,
              statusCode: 403,
              headers: Headers.fromMap({
                'x-ratelimit-remaining': ['0'],
                'retry-after': ['120'],
              }),
            ),
          ),
        ),
        contains('try again at'),
      );
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: req,
              statusCode: 403,
              data: {
                'message':
                    'Although you appear to have the correct authorization credentials, the `tracegc` organization has enabled OAuth App access restrictions.',
              },
            ),
          ),
        ),
        contains('organization has not approved Code Orbit'),
      );
      final msg404 = GitHubErrorMapper.toFriendlyMessage(
        DioException(
          requestOptions: req,
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: req, statusCode: 404),
        ),
      );
      expect(
        msg404,
        'Repo not found, or this sign-in cannot see it (private repos need private access)',
      );
      expect(msg404, isNot(contains('No internet')));
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: req, statusCode: 422),
          ),
        ),
        'GitHub rejected the file (conflict). Retrying',
      );
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: req, statusCode: 502),
          ),
        ),
        'GitHub is having problems',
      );
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            type: DioExceptionType.connectionError,
            error: const SocketException('Network unreachable'),
          ),
        ),
        'No internet. Will retry',
      );
    });
  });

  group('GitDataClient repo, empty-repo, ref-moved retry & backoff', () {
    late MockDio mockDio;
    late GitDataClient client;

    setUp(() {
      mockDio = MockDio();
      when(() => mockDio.interceptors).thenReturn(Interceptors());
      client = GitDataClient(
        dio: mockDio,
        circuitBreaker: CircuitBreaker(
          serviceName: 'test_repo_verify',
          failureThreshold: 5,
          resetTimeout: const Duration(seconds: 1),
        ),
        tokenProvider: () async => 'gho_test_token',
        delayFn: (_) async {},
      );
    });

    test('verifyRepoAccess rejects repos without push permission', () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            '/repos/octocat/read-only',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'id': 1,
              'name': 'read-only',
              'full_name': 'octocat/read-only',
              'private': false,
              'default_branch': 'main',
              'permissions': {'pull': true, 'push': false},
            },
            statusCode: 200,
            requestOptions: RequestOptions(path: '/repos/octocat/read-only'),
          ));

      expect(
        () => client.verifyRepoAccess('octocat', 'read-only'),
        throwsA(
            isA<GitDataException>().having((e) => e.statusCode, 'code', 403)),
      );
    });

    test('createRepository throws GitHubRepoAlreadyExistsException on 422',
        () async {
      when(() => mockDio.post<Map<String, dynamic>>(
            '/user/repos',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/user/repos'),
          response: Response(
            requestOptions: RequestOptions(path: '/user/repos'),
            statusCode: 422,
            data: {
              'message': 'Repository creation failed.',
              'errors': [
                {'message': 'name already exists on this account'}
              ],
            },
          ),
        ),
      );

      expect(
        () => client.createRepository(name: 'code-orbit-solutions'),
        throwsA(isA<GitHubRepoAlreadyExistsException>()),
      );
    });

    test(
        'commitFilesAtomically initializes empty repo via Contents API first and commits atomically',
        () async {
      var refCalls = 0;
      when(() => mockDio.get<Map<String, dynamic>>(
            '/repos/kamaleshio/empty-repo/git/ref/heads/main',
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        refCalls++;
        if (refCalls == 1) {
          throw DioException(
            requestOptions: RequestOptions(
                path: '/repos/kamaleshio/empty-repo/git/ref/heads/main'),
            response: Response(
              requestOptions: RequestOptions(
                  path: '/repos/kamaleshio/empty-repo/git/ref/heads/main'),
              statusCode: 409,
            ),
          );
        }
        return Response<Map<String, dynamic>>(
          data: {
            'object': {'sha': 'seed_commit_sha'},
          },
          statusCode: 200,
          requestOptions: RequestOptions(
              path: '/repos/kamaleshio/empty-repo/git/ref/heads/main'),
        );
      });

      when(() => mockDio.get<Map<String, dynamic>>(
            '/repos/kamaleshio/empty-repo/contents/README.md',
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(
              path: '/repos/kamaleshio/empty-repo/contents/README.md'),
          response: Response(
            requestOptions: RequestOptions(
                path: '/repos/kamaleshio/empty-repo/contents/README.md'),
            statusCode: 404,
          ),
        ),
      );

      when(() => mockDio.put<Map<String, dynamic>>(
            '/repos/kamaleshio/empty-repo/contents/README.md',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'commit': {'sha': 'seed_commit_sha'},
            },
            statusCode: 201,
            requestOptions: RequestOptions(
                path: '/repos/kamaleshio/empty-repo/contents/README.md'),
          ));

      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/kamaleshio/empty-repo/git/blobs',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'blob_1'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/kamaleshio/empty-repo/git/blobs'),
          ));

      when(() => mockDio.get<Map<String, dynamic>>(
            '/repos/kamaleshio/empty-repo/git/commits/seed_commit_sha',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'tree': {'sha': 'base_tree_1'}
            },
            statusCode: 200,
            requestOptions: RequestOptions(
                path:
                    '/repos/kamaleshio/empty-repo/git/commits/seed_commit_sha'),
          ));

      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/kamaleshio/empty-repo/git/trees',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'new_tree_1'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/kamaleshio/empty-repo/git/trees'),
          ));

      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/kamaleshio/empty-repo/git/commits',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'atomic_commit_1'},
            statusCode: 201,
            requestOptions: RequestOptions(
                path: '/repos/kamaleshio/empty-repo/git/commits'),
          ));

      when(() => mockDio.patch<Map<String, dynamic>>(
            '/repos/kamaleshio/empty-repo/git/refs/heads/main',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'ref': 'refs/heads/main'},
            statusCode: 200,
            requestOptions: RequestOptions(
                path: '/repos/kamaleshio/empty-repo/git/refs/heads/main'),
          ));

      final res = await client.commitFilesAtomically(
        owner: 'kamaleshio',
        repo: 'empty-repo',
        branch: 'main',
        commitMessage: 'Add: 100. Same Tree [Easy] (python3)',
        textFiles: {'solutions/Easy/0100-same-tree/0100-same-tree.py': 'pass'},
      );

      expect(res.commitSha, 'atomic_commit_1');
      verify(() => mockDio.put<Map<String, dynamic>>(
            '/repos/kamaleshio/empty-repo/contents/README.md',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).called(1);
    });

    test('commitFilesAtomically retries once on 409 ref-moved', () async {
      var refFetchCount = 0;
      when(() => mockDio.get<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/ref/heads/main',
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        refFetchCount++;
        return Response<Map<String, dynamic>>(
          data: {
            'object': {'sha': refFetchCount == 1 ? 'old_head' : 'new_head'}
          },
          statusCode: 200,
          requestOptions:
              RequestOptions(path: '/repos/kamaleshio/code/git/ref/heads/main'),
        );
      });

      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/blobs',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'blob_ok'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/kamaleshio/code/git/blobs'),
          ));

      when(() => mockDio.get<Map<String, dynamic>>(
            any(that: startsWith('/repos/kamaleshio/code/git/commits/')),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'tree': {'sha': 'base_tree'}
            },
            statusCode: 200,
            requestOptions:
                RequestOptions(path: '/repos/kamaleshio/code/git/commits/head'),
          ));

      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/trees',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'tree_sha'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/kamaleshio/code/git/trees'),
          ));

      var commitCount = 0;
      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/commits',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        commitCount++;
        return Response<Map<String, dynamic>>(
          data: {'sha': 'commit_$commitCount'},
          statusCode: 201,
          requestOptions:
              RequestOptions(path: '/repos/kamaleshio/code/git/commits'),
        );
      });

      var patchCount = 0;
      when(() => mockDio.patch<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/refs/heads/main',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        patchCount++;
        if (patchCount == 1) {
          throw DioException(
            requestOptions: RequestOptions(
                path: '/repos/kamaleshio/code/git/refs/heads/main'),
            response: Response(
              requestOptions: RequestOptions(
                  path: '/repos/kamaleshio/code/git/refs/heads/main'),
              statusCode: 409,
            ),
          );
        }
        return Response<Map<String, dynamic>>(
          data: {'ref': 'refs/heads/main'},
          statusCode: 200,
          requestOptions: RequestOptions(
              path: '/repos/kamaleshio/code/git/refs/heads/main'),
        );
      });

      final res = await client.commitFilesAtomically(
        owner: 'kamaleshio',
        repo: 'code',
        branch: 'main',
        commitMessage: 'Add: 100. Same Tree [Easy] (python3)',
        textFiles: {'solutions/Easy/0100-same-tree/0100-same-tree.py': 'pass'},
      );

      expect(res.commitSha, 'commit_2');
      expect(patchCount, 2);
      expect(refFetchCount, 2);
    });

    test(
        'commitFilesAtomically skips creating duplicate commit when treeSha matches baseTreeSha',
        () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/ref/heads/main',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'object': {'sha': 'head_sha'}
            },
            statusCode: 200,
            requestOptions: RequestOptions(
                path: '/repos/kamaleshio/code/git/ref/heads/main'),
          ));

      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/blobs',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'blob_same'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/kamaleshio/code/git/blobs'),
          ));

      when(() => mockDio.get<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/commits/head_sha',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'tree': {'sha': 'same_tree_sha'}
            },
            statusCode: 200,
            requestOptions: RequestOptions(
                path: '/repos/kamaleshio/code/git/commits/head_sha'),
          ));

      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/trees',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'same_tree_sha'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/kamaleshio/code/git/trees'),
          ));

      final res = await client.commitFilesAtomically(
        owner: 'kamaleshio',
        repo: 'code',
        branch: 'main',
        commitMessage: 'Add: 1. Two Sum [Easy] (python3)',
        textFiles: {'solutions/Easy/0001-two-sum/0001-two-sum.py': 'pass'},
      );

      expect(res.commitSha, 'head_sha');
      verifyNever(() => mockDio.post<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/commits',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ));
      verifyNever(() => mockDio.patch<Map<String, dynamic>>(
            '/repos/kamaleshio/code/git/refs/heads/main',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ));
    });

    test(
        'GitHubFileFormatter formats problem folder with title, difficulty, link, date, and notes',
        () {
      final entry = ActivityEntry(
        id: 'a1',
        title: 'Two Sum',
        platform: 'LeetCode',
        topic: 'Array',
        difficulty: 'Easy',
        problemUrl: 'https://leetcode.com/problems/two-sum/',
        completionDate: DateTime(2026, 6, 1),
        notes: 'Use hash map',
        timeSpentMinutes: 10,
        createdAt: DateTime(2026, 6, 1),
        source: 'synced',
        externalId: '101',
        problemNumber: '1',
        slug: 'two-sum',
        solvedAt: DateTime(2026, 6, 1, 12, 0),
        firstAcceptedAt: DateTime(2026, 6, 1, 12, 0),
        language: 'python3',
        runtimeMs: 32,
        runtimePercentile: 92.5,
        memoryBytes: 16 * 1024 * 1024,
        memoryPercentile: 80.0,
        tags: '["Array","Hash Table"]',
        solutionCode: 'class Solution:\n    pass',
        githubSyncState: 'pending',
        githubPath: null,
        githubCommitSha: null,
        githubCommitUrl: null,
        lastPushedContentHash: null,
      );

      final settings = RepoSettingsEntry(
        id: 'default',
        repoOwner: 'u',
        repoName: 'r',
        defaultBranch: 'main',
        syncFolder: 'solutions',
        useDifficultyFolders: true,
        useLanguageFolders: false,
        useTimestampFilenames: false,
        commitMessageTemplate: '',
        repeatSolvePolicy: 'update_all',
        syncReadme: true,
        syncNotesAndSketches: true,
        updatedAt: DateTime(2026, 6, 1),
      );

      final formatted = GitHubFileFormatter.formatProblem(
        activity: entry,
        settings: settings,
        scratchpadMemo: 'O(n) time',
      );

      final readme =
          formatted.textFiles['solutions/Easy/0001-two-sum/README.md'];
      expect(readme, isNotNull);
      expect(readme, contains('# 1. Two Sum'));
      expect(readme, contains('- Difficulty: Easy'));
      expect(readme, contains('- Solved on: 2026-06-01'));
      expect(
          readme, contains('- Link: https://leetcode.com/problems/two-sum/'));
      expect(readme, contains('## Notes'));
      expect(readme, contains('Use hash map'));
      expect(readme, contains('O(n) time'));
    });
  });

  group('GitHubAuthClient minimal scope & extension mapping', () {
    test('requests public_repo when allowPrivateRepos is false', () async {
      final mockDio = MockDio();
      when(() => mockDio.interceptors).thenReturn(Interceptors());
      final authClient = GitHubAuthClient(
        dio: mockDio,
        clientId: 'cid_test',
      );

      when(() => mockDio.post<Map<String, dynamic>>(
            'https://github.com/login/device/code',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((invocation) async {
        final data = invocation.namedArguments[#data] as Map<String, dynamic>;
        expect(data['scope'], 'public_repo');
        return Response<Map<String, dynamic>>(
          data: {
            'device_code': 'dc',
            'user_code': 'ABCD-1234',
            'verification_uri': 'https://github.com/login/device',
            'expires_in': 900,
            'interval': 5,
          },
          statusCode: 200,
          requestOptions:
              RequestOptions(path: 'https://github.com/login/device/code'),
        );
      });

      final code = await authClient.requestDeviceCode(allowPrivateRepos: false);
      expect(code.userCode, 'ABCD-1234');
    });

    test('maps all Step A1 language extensions accurately', () {
      const cases = <String, String>{
        'python': '.py',
        'python3': '.py',
        'java': '.java',
        'cpp': '.cpp',
        'c': '.c',
        'csharp': '.cs',
        'javascript': '.js',
        'typescript': '.ts',
        'golang': '.go',
        'rust': '.rs',
        'kotlin': '.kt',
        'swift': '.swift',
        'ruby': '.rb',
        'php': '.php',
        'dart': '.dart',
        'scala': '.scala',
        'mysql': '.sql',
        'postgresql': '.sql',
        'mssql': '.sql',
        'bash': '.sh',
      };
      for (final e in cases.entries) {
        expect(
          GitHubPathBuilder.getExtensionForLanguage(e.key),
          e.value,
          reason: 'Expected ${e.key} -> ${e.value}',
        );
      }
    });
  });
}
