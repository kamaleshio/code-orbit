import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late CircuitBreaker breaker;
  late GitDataClient gitClient;

  setUp(() {
    mockDio = MockDio();
    breaker = CircuitBreaker(
      serviceName: 'test_git_data',
      failureThreshold: 3,
      resetTimeout: const Duration(seconds: 1),
    );
    gitClient = GitDataClient(
      dio: mockDio,
      circuitBreaker: breaker,
      tokenProvider: () async => 'gho_mock_access_token',
    );
  });

  group(
      'GitDataClient Atomic Commits & Low-Level Git API (Item 8, Workaround 4b)',
      () {
    test('createBlob returns SHA', () async {
      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/octocat/leetcode/git/blobs',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'blob_sha_123'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/octocat/leetcode/git/blobs'),
          ));

      final sha = await gitClient.createBlob(
        'octocat',
        'leetcode',
        'print("hello")',
      );
      expect(sha, 'blob_sha_123');
    });

    test(
        'commitFilesAtomically executes full single atomic commit on existing repo',
        () async {
      // 1. Blobs
      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/octocat/leetcode/git/blobs',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'blob_sha_abc'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/octocat/leetcode/git/blobs'),
          ));

      // 2. Get Ref
      when(() => mockDio.get<Map<String, dynamic>>(
            '/repos/octocat/leetcode/git/ref/heads/main',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'ref': 'refs/heads/main',
              'object': {'sha': 'parent_commit_sha_1'},
            },
            statusCode: 200,
            requestOptions: RequestOptions(
                path: '/repos/octocat/leetcode/git/ref/heads/main'),
          ));

      // 3. Get Commit Tree
      when(() => mockDio.get<Map<String, dynamic>>(
            '/repos/octocat/leetcode/git/commits/parent_commit_sha_1',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'sha': 'parent_commit_sha_1',
              'tree': {'sha': 'base_tree_sha_1'},
            },
            statusCode: 200,
            requestOptions: RequestOptions(
                path:
                    '/repos/octocat/leetcode/git/commits/parent_commit_sha_1'),
          ));

      // 4. Create Tree
      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/octocat/leetcode/git/trees',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'new_tree_sha_2'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/octocat/leetcode/git/trees'),
          ));

      // 5. Create Commit
      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/octocat/leetcode/git/commits',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'new_commit_sha_2'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/octocat/leetcode/git/commits'),
          ));

      // 6. Update Ref
      when(() => mockDio.patch<Map<String, dynamic>>(
            '/repos/octocat/leetcode/git/refs/heads/main',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'ref': 'refs/heads/main'},
            statusCode: 200,
            requestOptions: RequestOptions(
                path: '/repos/octocat/leetcode/git/refs/heads/main'),
          ));

      final commitSha = await gitClient.commitFilesAtomically(
        owner: 'octocat',
        repo: 'leetcode',
        branch: 'main',
        commitMessage: 'LeetCode 1 Two Sum - Code Orbit',
        textFiles: {
          'LeetCode/Easy/0001-two-sum/two-sum.py': 'def twoSum(): pass',
          'LeetCode/Easy/0001-two-sum/README.md': '# Two Sum',
        },
      );

      expect(commitSha, 'new_commit_sha_2');
      verify(() => mockDio.patch<Map<String, dynamic>>(
            '/repos/octocat/leetcode/git/refs/heads/main',
            data: {'sha': 'new_commit_sha_2', 'force': false},
            options: any(named: 'options'),
          )).called(1);
    });

    test(
        'commitFilesAtomically handles EMPTY repo by creating root commit (Workaround 4b)',
        () async {
      // 1. Blobs
      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/octocat/empty-repo/git/blobs',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'blob_sha_xyz'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/octocat/empty-repo/git/blobs'),
          ));

      // 2. Get Ref returns 404 (Empty repo)
      when(() => mockDio.get<Map<String, dynamic>>(
            '/repos/octocat/empty-repo/git/ref/heads/main',
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(
            path: '/repos/octocat/empty-repo/git/ref/heads/main'),
        response: Response(
          statusCode: 404,
          requestOptions: RequestOptions(
              path: '/repos/octocat/empty-repo/git/ref/heads/main'),
        ),
      ));

      // 3. Create Root Tree (no base_tree)
      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/octocat/empty-repo/git/trees',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'root_tree_sha'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/octocat/empty-repo/git/trees'),
          ));

      // 4. Create Root Commit (empty parents list)
      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/octocat/empty-repo/git/commits',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'sha': 'initial_root_commit_sha'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/octocat/empty-repo/git/commits'),
          ));

      // 5. Create Ref (since branch doesn't exist yet)
      when(() => mockDio.post<Map<String, dynamic>>(
            '/repos/octocat/empty-repo/git/refs',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'ref': 'refs/heads/main'},
            statusCode: 201,
            requestOptions:
                RequestOptions(path: '/repos/octocat/empty-repo/git/refs'),
          ));

      final commitSha = await gitClient.commitFilesAtomically(
        owner: 'octocat',
        repo: 'empty-repo',
        branch: 'main',
        commitMessage: 'Initial solve commit - Code Orbit',
        textFiles: {
          'README.md': '# Solutions',
        },
      );

      expect(commitSha, 'initial_root_commit_sha');
      verify(() => mockDio.post<Map<String, dynamic>>(
            '/repos/octocat/empty-repo/git/refs',
            data: {'ref': 'refs/heads/main', 'sha': 'initial_root_commit_sha'},
            options: any(named: 'options'),
          )).called(1);
    });

    test('listUserRepositories parses repository list', () async {
      when(() => mockDio.get<List<dynamic>>(
            '/user/repos',
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<List<dynamic>>(
            data: [
              {
                'id': 101,
                'name': 'leetcode-practice',
                'full_name': 'octocat/leetcode-practice',
                'private': false,
                'default_branch': 'main',
                'description': 'My leetcode repo',
              },
            ],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/user/repos'),
          ));

      final repos = await gitClient.listUserRepositories();
      expect(repos.length, 1);
      expect(repos.first.name, 'leetcode-practice');
      expect(repos.first.fullName, 'octocat/leetcode-practice');
      expect(repos.first.defaultBranch, 'main');
    });
  });
}
