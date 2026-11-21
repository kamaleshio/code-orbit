import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late CircuitBreaker breaker;
  late GitHubAuthClient authClient;

  setUp(() {
    mockDio = MockDio();
    breaker = CircuitBreaker(
      serviceName: 'test_github_auth',
      failureThreshold: 3,
      resetTimeout: const Duration(seconds: 1),
    );
    authClient = GitHubAuthClient(
      dio: mockDio,
      circuitBreaker: breaker,
      clientId: 'test_client_id_123',
    );
  });

  group('GitHubAuthClient Device Flow Tests (Item 8)', () {
    test('requestDeviceCode returns valid verification codes', () async {
      when(() => mockDio.post<Map<String, dynamic>>(
            'https://github.com/login/device/code',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'device_code': 'dev_code_abc',
              'user_code': 'WDJB-MJHT',
              'verification_uri': 'https://github.com/login/device',
              'expires_in': 900,
              'interval': 5,
            },
            statusCode: 200,
            requestOptions:
                RequestOptions(path: 'https://github.com/login/device/code'),
          ));

      final res = await authClient.requestDeviceCode();

      expect(res.deviceCode, 'dev_code_abc');
      expect(res.userCode, 'WDJB-MJHT');
      expect(res.verificationUri, 'https://github.com/login/device');
      expect(res.interval, 5);
      expect(res.expiresIn, 900);
    });

    test('requestDeviceCode throws when client ID is missing', () async {
      final unconfiguredClient = GitHubAuthClient(
        dio: mockDio,
        clientId: '',
      );

      expect(
        unconfiguredClient.requestDeviceCode,
        throwsA(isA<GitHubAuthException>().having(
          (e) => e.errorCode,
          'errorCode',
          'MISSING_CLIENT_ID',
        )),
      );
    });

    test('pollForAccessToken returns token after authorization_pending',
        () async {
      var callCount = 0;
      when(() => mockDio.post<Map<String, dynamic>>(
            'https://github.com/login/oauth/access_token',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          return Response<Map<String, dynamic>>(
            data: {'error': 'authorization_pending'},
            statusCode: 200,
            requestOptions: RequestOptions(
                path: 'https://github.com/login/oauth/access_token'),
          );
        }
        return Response<Map<String, dynamic>>(
          data: {
            'access_token': 'gho_secret_token_xyz',
            'token_type': 'bearer',
            'scope': 'repo',
          },
          statusCode: 200,
          requestOptions: RequestOptions(
              path: 'https://github.com/login/oauth/access_token'),
        );
      });

      final token = await authClient.pollForAccessToken(
        deviceCode: 'dev_code_abc',
        interval: 0, // 0 for fast test execution
        expiresIn: 10,
      );

      expect(token, 'gho_secret_token_xyz');
      expect(callCount, 2);
    });

    test(
        'pollForAccessToken throws GitHubAuthExpiredException on expired_token',
        () async {
      when(() => mockDio.post<Map<String, dynamic>>(
            'https://github.com/login/oauth/access_token',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'error': 'expired_token'},
            statusCode: 200,
            requestOptions: RequestOptions(
                path: 'https://github.com/login/oauth/access_token'),
          ));

      expect(
        () => authClient.pollForAccessToken(
          deviceCode: 'dev_code_abc',
          interval: 0,
        ),
        throwsA(isA<GitHubAuthExpiredException>()),
      );
    });

    test('pollForAccessToken throws GitHubAuthDeniedException on access_denied',
        () async {
      when(() => mockDio.post<Map<String, dynamic>>(
            'https://github.com/login/oauth/access_token',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'error': 'access_denied'},
            statusCode: 200,
            requestOptions: RequestOptions(
                path: 'https://github.com/login/oauth/access_token'),
          ));

      expect(
        () => authClient.pollForAccessToken(
          deviceCode: 'dev_code_abc',
          interval: 0,
        ),
        throwsA(isA<GitHubAuthDeniedException>()),
      );
    });

    test('fetchAuthenticatedUser returns user profile details', () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            'https://api.github.com/user',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'login': 'octocat',
              'name': 'The Octocat',
              'avatar_url': 'https://avatars.githubusercontent.com/u/583231',
            },
            statusCode: 200,
            requestOptions: RequestOptions(path: 'https://api.github.com/user'),
          ));

      final user = await authClient.fetchAuthenticatedUser('mock_token');

      expect(user.login, 'octocat');
      expect(user.name, 'The Octocat');
      expect(user.avatarUrl, 'https://avatars.githubusercontent.com/u/583231');
    });
  });
}
