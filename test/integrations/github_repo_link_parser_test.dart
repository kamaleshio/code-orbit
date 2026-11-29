import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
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

  group('GitHubErrorMapper', () {
    test('maps HTTP status codes and network errors cleanly', () {
      final req = RequestOptions(path: '/repos/a/b');
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            response: Response(requestOptions: req, statusCode: 401),
          ),
        ),
        'Sign in again',
      );
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            response: Response(requestOptions: req, statusCode: 403),
          ),
        ),
        'No permission or rate limited',
      );
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            response: Response(requestOptions: req, statusCode: 404),
          ),
        ),
        'Repo not found',
      );
      expect(
        GitHubErrorMapper.toFriendlyMessage(
          DioException(
            requestOptions: req,
            type: DioExceptionType.connectionError,
          ),
        ),
        'No internet. Will retry',
      );
    });
  });

  group('GitDataClient repo verification & creation', () {
    late MockDio mockDio;
    late GitDataClient client;

    setUp(() {
      mockDio = MockDio();
      client = GitDataClient(
        dio: mockDio,
        circuitBreaker: CircuitBreaker(
          serviceName: 'test_repo_verify',
          failureThreshold: 3,
          resetTimeout: const Duration(seconds: 1),
        ),
        tokenProvider: () async => 'gho_test_token',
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
  });

  group('GitHubAuthClient minimal scope', () {
    test('requests public_repo when publicOnly is true', () async {
      final mockDio = MockDio();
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

      final code = await authClient.requestDeviceCode(publicOnly: true);
      expect(code.userCode, 'ABCD-1234');
    });
  });
}
