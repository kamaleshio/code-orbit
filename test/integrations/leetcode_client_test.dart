import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late CircuitBreaker breaker;
  late LeetCodePublicClient client;

  setUp(() {
    mockDio = MockDio();
    breaker = CircuitBreaker(
      serviceName: 'test_leetcode_breaker',
      failureThreshold: 2,
      resetTimeout: const Duration(milliseconds: 50),
    );
    client = LeetCodePublicClient(
      dio: mockDio,
      circuitBreaker: breaker,
    );
  });

  group('LeetCodePublicClient & LeetCodeMapper', () {
    test('validates user existence successfully from GraphQL response',
        () async {
      final fixtureRaw =
          File('test/integrations/fixtures/leetcode_profile.json')
              .readAsStringSync();
      final fixture = jsonDecode(fixtureRaw) as Map<String, dynamic>;

      when(() => mockDio.post<Map<String, dynamic>>(
            '/graphql',
            data: any(named: 'data'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: fixture,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/graphql'),
          ));

      final isValid = await client.validateUser('neal_wu');
      expect(isValid, isTrue);

      final stats = await client.fetchUserStats('neal_wu');
      expect(stats.username, 'neal_wu');
      expect(stats.totalSolved, 253);
      expect(stats.easySolved, 60);
      expect(stats.mediumSolved, 141);
      expect(stats.hardSolved, 52);
    });

    test('parses recent accepted submissions list correctly', () async {
      final fixtureRaw =
          File('test/integrations/fixtures/leetcode_recent_ac.json')
              .readAsStringSync();
      final fixtureList = jsonDecode(fixtureRaw) as List<dynamic>;
      final responseMap = <String, dynamic>{
        'data': <String, dynamic>{
          'recentAcSubmissionList': fixtureList,
        },
      };

      when(() => mockDio.post<Map<String, dynamic>>(
            '/graphql',
            data: any(named: 'data'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: responseMap,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/graphql'),
          ));

      final subs = await client.fetchRecentAcceptedSubmissions('lee215');
      expect(subs.isNotEmpty, isTrue);
      expect(subs.first.problemSlug, 'longest-resilient-subarray-i');
      expect(subs.first.platform, 'LeetCode');
    });

    test('parses problem detail and maps to ActivitiesCompanion', () async {
      final fixtureRaw =
          File('test/integrations/fixtures/leetcode_problem.json')
              .readAsStringSync();
      final fixture = jsonDecode(fixtureRaw) as Map<String, dynamic>;

      when(() => mockDio.post<Map<String, dynamic>>(
            '/graphql',
            data: any(named: 'data'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: fixture,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/graphql'),
          ));

      final detail = await client.fetchProblemDetail('two-sum');
      expect(detail, isNotNull);
      expect(detail?.problemNumber, '1');
      expect(detail?.title, 'Two Sum');
      expect(detail?.difficulty, 'Easy');
      expect(detail?.tags, contains('Array'));

      final sub = await client.fetchRecentAcceptedSubmissions('sample_user');
      if (sub.isNotEmpty) {
        final companion = LeetCodeMapper.toActivityCompanion(
          sub.first,
          detail: detail,
        );
        expect(companion.title.value, sub.first.problemTitle);
        expect(companion.platform.value, 'LeetCode');
        expect(companion.source.value, 'synced');
      }
    });

    test('circuit breaker trips after consecutive network failures', () async {
      when(() => mockDio.post<Map<String, dynamic>>(
            '/graphql',
            data: any(named: 'data'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/graphql'),
          message: 'Connection refused',
          type: DioExceptionType.connectionError,
        ),
      );

      // First failure
      await expectLater(
        () => client.fetchUserStats('invalid_user'),
        throwsA(isA<DioException>()),
      );
      // Second failure trips breaker
      await expectLater(
        () => client.fetchUserStats('invalid_user'),
        throwsA(isA<DioException>()),
      );

      expect(breaker.state, CircuitState.open);

      // Subsequent call rejected by circuit breaker immediately
      await expectLater(
        () => client.fetchUserStats('any_user'),
        throwsA(isA<CircuitBreakerOpenException>()),
      );
    });

    test('retries HTTP 429 rate limits with backoff before succeeding',
        () async {
      final delays = <Duration>[];
      final rateClient = LeetCodePublicClient(
        dio: mockDio,
        circuitBreaker: breaker,
        delayFn: (d) async => delays.add(d),
      );
      final fixtureRaw =
          File('test/integrations/fixtures/leetcode_profile.json')
              .readAsStringSync();
      final fixture = jsonDecode(fixtureRaw) as Map<String, dynamic>;

      var attempt = 0;
      when(() => mockDio.post<Map<String, dynamic>>(
            '/graphql',
            data: any(named: 'data'),
          )).thenAnswer((_) async {
        attempt++;
        if (attempt == 1) {
          throw DioException(
            requestOptions: RequestOptions(path: '/graphql'),
            response: Response(
              requestOptions: RequestOptions(path: '/graphql'),
              statusCode: 429,
            ),
          );
        }
        return Response<Map<String, dynamic>>(
          data: fixture,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/graphql'),
        );
      });

      final isValid = await rateClient.validateUser('neal_wu');
      expect(isValid, isTrue);
      expect(attempt, 2);
      expect(delays.length, 1);
    });
  });
}
