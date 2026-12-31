import 'dart:io';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_http_logger.dart';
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
    when(() => mockDio.interceptors).thenReturn(Interceptors());
    when(() => mockDio.options).thenReturn(BaseOptions());
    breaker = CircuitBreaker(
      serviceName: 'test_github_auth',
      failureThreshold: 3,
      resetTimeout: const Duration(seconds: 1),
    );
    authClient = GitHubAuthClient(
      dio: mockDio,
      circuitBreaker: breaker,
      clientId: 'test_client_id_123',
      delayFn: (_) async {},
    );
  });

  group('GitHubAuthClient Device Flow Tests (Step A1)', () {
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

    test('requestDeviceCode does not map HTTP 404 as No internet', () async {
      when(() => mockDio.post<Map<String, dynamic>>(
            'https://github.com/login/device/code',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions:
              RequestOptions(path: 'https://github.com/login/device/code'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions:
                RequestOptions(path: 'https://github.com/login/device/code'),
            statusCode: 404,
          ),
        ),
      );

      expect(
        () => authClient.requestDeviceCode(),
        throwsA(
          isA<GitHubAuthException>()
              .having((e) => e.errorCode, 'errorCode', '404')
              .having(
                (e) => e.message,
                'message',
                isNot(contains('No internet')),
              ),
        ),
      );
    });

    test(
        'pollForAccessTokenWithScope handles pending, slow_down (+5s), transient socket error, and returns token + scope',
        () async {
      final recordedDelays = <Duration>[];
      final recordedStatuses = <String>[];
      final slowClient = GitHubAuthClient(
        dio: mockDio,
        circuitBreaker: breaker,
        clientId: 'test_client_id_123',
        delayFn: (d) async => recordedDelays.add(d),
      );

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
        if (callCount == 2) {
          return Response<Map<String, dynamic>>(
            data: {'error': 'slow_down'},
            statusCode: 200,
            requestOptions: RequestOptions(
                path: 'https://github.com/login/oauth/access_token'),
          );
        }
        if (callCount == 3) {
          throw DioException(
            requestOptions: RequestOptions(
                path: 'https://github.com/login/oauth/access_token'),
            type: DioExceptionType.connectionError,
            error: const SocketException('Paused socket while backgrounded'),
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

      final tokenRes = await slowClient.pollForAccessTokenWithScope(
        deviceCode: 'dev_code_abc',
        interval: 5,
        expiresIn: 60,
        onStatus: recordedStatuses.add,
      );

      expect(tokenRes.accessToken, 'gho_secret_token_xyz');
      expect(tokenRes.hasPrivateRepoScope, isTrue);
      expect(callCount, 4);
      expect(recordedDelays[0], const Duration(seconds: 5));
      expect(recordedDelays[1], const Duration(seconds: 5));
      // slow_down adds +5s => 10s
      expect(recordedDelays[2], const Duration(seconds: 10));
      expect(recordedDelays[3], const Duration(seconds: 10));
      expect(recordedStatuses.any((s) => s.contains('10s')), isTrue);
      expect(recordedStatuses.any((s) => s.contains('No internet')), isTrue);
    });

    test('DeviceFlowPollSignal wakes poll immediately on app resume', () async {
      final signal = DeviceFlowPollSignal();
      var calls = 0;
      when(() => mockDio.post<Map<String, dynamic>>(
            'https://github.com/login/oauth/access_token',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        calls++;
        return Response<Map<String, dynamic>>(
          data: {
            'access_token': 'gho_resumed_token',
            'scope': 'public_repo',
          },
          statusCode: 200,
          requestOptions: RequestOptions(
              path: 'https://github.com/login/oauth/access_token'),
        );
      });

      final pollFuture = authClient.pollForAccessTokenWithScope(
        deviceCode: 'dev_resume',
        interval: 300,
        expiresIn: 600,
        pollSignal: signal,
      );

      // Give poll loop a microtask to enter waitForNextPoll, then simulate resume.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      signal.triggerNow();

      final result = await pollFuture.timeout(const Duration(seconds: 2));
      expect(result.accessToken, 'gho_resumed_token');
      expect(result.hasPrivateRepoScope, isFalse);
      expect(calls, 1);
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
          interval: 1,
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
          interval: 1,
        ),
        throwsA(isA<GitHubAuthDeniedException>()),
      );
    });

    test('requestDeviceCode throws clear message on device_flow_disabled',
        () async {
      when(() => mockDio.post<Map<String, dynamic>>(
            'https://github.com/login/device/code',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'error': 'device_flow_disabled',
              'error_description': 'Device flow has been disabled.',
            },
            statusCode: 200,
            requestOptions:
                RequestOptions(path: 'https://github.com/login/device/code'),
          ));

      await expectLater(
        authClient.requestDeviceCode,
        throwsA(
          isA<GitHubAuthException>()
              .having((e) => e.errorCode, 'errorCode', 'device_flow_disabled')
              .having((e) => e.message, 'message', contains('Device Flow')),
        ),
      );
    });

    test(
        'pollForAccessToken throws GitHubAuthException on device_flow_disabled',
        () async {
      when(() => mockDio.post<Map<String, dynamic>>(
            'https://github.com/login/oauth/access_token',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {'error': 'device_flow_disabled'},
            statusCode: 200,
            requestOptions: RequestOptions(
                path: 'https://github.com/login/oauth/access_token'),
          ));

      await expectLater(
        () => authClient.pollForAccessToken(
          deviceCode: 'dev_code_abc',
          interval: 1,
        ),
        throwsA(
          isA<GitHubAuthException>().having(
            (e) => e.errorCode,
            'errorCode',
            'device_flow_disabled',
          ),
        ),
      );
    });

    test('fetchAuthenticatedUser reads id, profile, and X-OAuth-Scopes',
        () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            'https://api.github.com/user',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: {
              'id': 123456,
              'login': 'kamaleshio',
              'name': 'Kamalesh',
              'avatar_url': 'https://avatars.githubusercontent.com/u/123456',
            },
            headers: Headers.fromMap({
              'x-oauth-scopes': ['public_repo'],
            }),
            statusCode: 200,
            requestOptions: RequestOptions(path: 'https://api.github.com/user'),
          ));

      final user = await authClient.fetchAuthenticatedUser('gho_valid');
      expect(user.login, 'kamaleshio');
      expect(user.id, 123456);
      expect(user.hasPublicAccess, isTrue);
      expect(user.hasPrivateAccess, isFalse);
      expect(
        user.noreplyCommitEmail,
        '123456+kamaleshio@users.noreply.github.com',
      );
    });

    test('GitHubRedactingLogInterceptor redacts secrets from logs', () {
      final redacted = GitHubRedactingLogInterceptor.redactText({
        'Authorization': 'Bearer gho_secret123456789',
        'access_token': 'gho_myAccessToken999',
        'device_code': 'dc_secret_987',
        'Cookie': 'LEETCODE_SESSION=abc123; csrftoken=xyz',
      });
      expect(redacted, isNot(contains('gho_secret123456789')));
      expect(redacted, isNot(contains('gho_myAccessToken999')));
      expect(redacted, isNot(contains('dc_secret_987')));
      expect(redacted, isNot(contains('abc123')));
    });
  });
}
