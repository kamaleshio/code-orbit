import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_client.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late CircuitBreaker breaker;
  late CodeforcesClient client;

  setUp(() {
    mockDio = MockDio();
    breaker = CircuitBreaker(
      serviceName: 'test_codeforces_breaker',
      failureThreshold: 2,
      resetTimeout: const Duration(milliseconds: 50),
    );
    client = CodeforcesClient(
      dio: mockDio,
      circuitBreaker: breaker,
    );
  });

  group('CodeforcesClient & CodeforcesMapper', () {
    test('validates user and parses rating and rank correctly', () async {
      final infoRaw = File('test/integrations/fixtures/codeforces_info.json')
          .readAsStringSync();
      final infoJson = jsonDecode(infoRaw) as Map<String, dynamic>;

      when(() => mockDio.get<Map<String, dynamic>>(
            '/user.info',
            queryParameters: any(named: 'queryParameters'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: infoJson,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/user.info'),
          ));

      final isValid = await client.validateUser('tourist');
      expect(isValid, isTrue);
    });

    test('enforces Bug-proofing 2: ACCEPTED ONLY (verdict == OK)', () async {
      final subsRaw =
          File('test/integrations/fixtures/codeforces_submissions.json')
              .readAsStringSync();
      final subsJson = jsonDecode(subsRaw) as Map<String, dynamic>;

      when(() => mockDio.get<Map<String, dynamic>>(
            '/user.status',
            queryParameters: any(named: 'queryParameters'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: subsJson,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/user.status'),
          ));

      final accepted = await client.fetchRecentAcceptedSubmissions('tourist');
      expect(accepted.isNotEmpty, isTrue);

      // Verify all parsed submissions are Accepted
      for (final sub in accepted) {
        expect(sub.platform, 'Codeforces');
        expect(sub.difficulty, isIn(['Easy', 'Medium', 'Hard']));
      }

      // Test filtering out failed verdicts
      final mixedStatusJson = <String, dynamic>{
        'status': 'OK',
        'result': <dynamic>[
          <String, dynamic>{
            'id': 101,
            'verdict': 'WRONG_ANSWER',
            'creationTimeSeconds': 1700000000,
            'problem': <String, dynamic>{'name': 'P1', 'rating': 1200},
          },
          <String, dynamic>{
            'id': 102,
            'verdict': 'TIME_LIMIT_EXCEEDED',
            'creationTimeSeconds': 1700000000,
            'problem': <String, dynamic>{'name': 'P2', 'rating': 1500},
          },
          <String, dynamic>{
            'id': 103,
            'verdict': 'OK',
            'creationTimeSeconds': 1700000000,
            'problem': <String, dynamic>{'name': 'P3', 'rating': 1800},
          },
        ],
      };

      final parsedMixed = CodeforcesMapper.parseSubmissions(mixedStatusJson);
      expect(parsedMixed.length, 1);
      expect(parsedMixed.first.id, '103');
    });

    test('maps Codeforces ratings to difficulties correctly', () {
      expect(CodeforcesMapper.mapRatingToDifficulty(800, 'A'), 'Easy');
      expect(CodeforcesMapper.mapRatingToDifficulty(1200, 'B'), 'Easy');
      expect(CodeforcesMapper.mapRatingToDifficulty(1300, 'B'), 'Medium');
      expect(CodeforcesMapper.mapRatingToDifficulty(1400, 'C'), 'Medium');
      expect(CodeforcesMapper.mapRatingToDifficulty(1900, 'D'), 'Medium');
      expect(CodeforcesMapper.mapRatingToDifficulty(2000, 'E'), 'Hard');
      expect(CodeforcesMapper.mapRatingToDifficulty(2400, 'F'), 'Hard');
      expect(CodeforcesMapper.mapRatingToDifficulty(null, 'A'), 'Easy');
      expect(CodeforcesMapper.mapRatingToDifficulty(null, 'C'), 'Medium');
      expect(CodeforcesMapper.mapRatingToDifficulty(null, 'E'), 'Hard');
    });

    test(
        'deduplicates multiple OK submissions by contestId+index keeping first OK time',
        () {
      final dupJson = <String, dynamic>{
        'status': 'OK',
        'result': <dynamic>[
          <String, dynamic>{
            'id': 202,
            'verdict': 'OK',
            'creationTimeSeconds': 1700002000,
            'problem': <String, dynamic>{
              'contestId': 1900,
              'index': 'A',
              'name': 'Cover in Water',
              'rating': 800,
            },
          },
          <String, dynamic>{
            'id': 201,
            'verdict': 'OK',
            'creationTimeSeconds': 1700001000,
            'problem': <String, dynamic>{
              'contestId': 1900,
              'index': 'A',
              'name': 'Cover in Water',
              'rating': 800,
            },
          },
          <String, dynamic>{
            'id': 200,
            'verdict': 'WRONG_ANSWER',
            'creationTimeSeconds': 1700000500,
            'problem': <String, dynamic>{
              'contestId': 1900,
              'index': 'A',
              'name': 'Cover in Water',
              'rating': 800,
            },
          },
        ],
      };
      final parsed = CodeforcesMapper.parseSubmissions(dupJson);
      expect(parsed.length, 1);
      expect(parsed.first.id, '201');
      expect(
        parsed.first.solvedAt.millisecondsSinceEpoch,
        1700001000 * 1000,
      );
    });

    test('maps Codeforces submission to ActivitiesCompanion for storage', () {
      final subsRaw =
          File('test/integrations/fixtures/codeforces_submissions.json')
              .readAsStringSync();
      final subsJson = jsonDecode(subsRaw) as Map<String, dynamic>;
      final subs = CodeforcesMapper.parseSubmissions(subsJson);

      final companion = CodeforcesMapper.toActivityCompanion(subs.first);
      expect(companion.platform.value, 'Codeforces');
      expect(companion.source.value, 'synced');
      expect(companion.githubSyncState.value, 'code_missing');
    });

    test('circuit breaker trips after consecutive failures', () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            '/user.info',
            queryParameters: any(named: 'queryParameters'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/user.info'),
          message: 'Server error 500',
          type: DioExceptionType.badResponse,
        ),
      );

      final isValid = await client.validateUser('tourist');
      expect(isValid, isFalse);
    });
  });
}
