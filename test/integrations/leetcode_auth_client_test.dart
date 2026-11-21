import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late MockDio mockDio;
  late MockSecureStore mockSecureStore;
  late CircuitBreaker breaker;
  late LeetCodeAuthClient client;

  setUp(() {
    mockDio = MockDio();
    mockSecureStore = MockSecureStore();
    breaker = CircuitBreaker(
      serviceName: 'test_leetcode_auth_breaker',
      failureThreshold: 2,
      resetTimeout: const Duration(milliseconds: 50),
    );

    when(() => mockSecureStore.getLeetCodeSession()).thenAnswer(
      (_) async => (session: 'test_session_cookie', csrf: 'test_csrf_token'),
    );

    client = LeetCodeAuthClient(
      dio: mockDio,
      circuitBreaker: breaker,
      secureStore: mockSecureStore,
    );
  });

  group('LeetCodeAuthClient & LeetCodeMapper Authenticated Tests', () {
    test('checkSession returns true when userStatus.isSignedIn is true',
        () async {
      final responseData = {
        'data': {
          'userStatus': {
            'isSignedIn': true,
            'username': 'code_orbit_dev',
            'realName': 'Code Orbit',
            'isPremium': false,
          },
        },
      };

      when(() => mockDio.post<Map<String, dynamic>>(
            '/graphql',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: responseData,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/graphql'),
          ));

      final isValid = await client.checkSession();
      expect(isValid, isTrue);

      final username = await client.getAuthenticatedUsername();
      expect(username, 'code_orbit_dev');
    });

    test('checkSession returns false when userStatus.isSignedIn is false',
        () async {
      final responseData = {
        'data': {
          'userStatus': {
            'isSignedIn': false,
            'username': null,
          },
        },
      };

      when(() => mockDio.post<Map<String, dynamic>>(
            '/graphql',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<Map<String, dynamic>>(
            data: responseData,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/graphql'),
          ));

      final isValid = await client.checkSession();
      expect(isValid, isFalse);
    });

    test(
        'parseAuthSubmissions parses accepted submissions with runtime & memory',
        () {
      final rawJson = {
        'submissionList': {
          'lastKey': 'sub_key_1',
          'hasNext': true,
          'submissions': [
            {
              'id': '101',
              'statusDisplay': 'Accepted',
              'lang': 'python3',
              'runtime': '35 ms',
              'memory': '16.5 MB',
              'timestamp': 1700000000,
              'title': 'Two Sum',
              'titleSlug': 'two-sum',
            },
            {
              'id': '102',
              'statusDisplay': 'Wrong Answer',
              'lang': 'python3',
              'runtime': '0 ms',
              'memory': '16.5 MB',
              'timestamp': 1700000010,
              'title': 'Two Sum',
              'titleSlug': 'two-sum',
            },
            {
              'id': '103',
              'statusDisplay': 'Accepted',
              'lang': 'cpp',
              'runtime': 4,
              'memory': 10500000,
              'timestamp': 1700000020,
              'title': 'Add Two Numbers',
              'titleSlug': 'add-two-numbers',
            },
          ],
        },
      };

      final result = LeetCodeMapper.parseAuthSubmissions(rawJson);
      expect(result.hasNext, isTrue);
      // Enforces Bug-proofing 2: ACCEPTED ONLY (Wrong Answer omitted)
      expect(result.submissions.length, 2);

      final first = result.submissions.first;
      expect(first.id, '101');
      expect(first.problemTitle, 'Two Sum');
      expect(first.problemSlug, 'two-sum');
      expect(first.language, 'python3');
      expect(first.runtimeMs, 35);
      expect(first.memoryBytes, isNotNull);

      final second = result.submissions[1];
      expect(second.id, '103');
      expect(second.language, 'cpp');
      expect(second.runtimeMs, 4);
    });

    test('parseSubmissionDetails extracts code, percentiles and tags', () {
      final rawJson = {
        'submissionDetails': {
          'runtime': 28,
          'runtimePercentile': 95.4,
          'memory': 17300000,
          'memoryPercentile': 82.1,
          'code':
              'class Solution:\n    def twoSum(self, nums, target):\n        return []',
          'lang': {'name': 'python3', 'verboseName': 'Python3'},
          'question': {
            'questionId': '1',
            'titleSlug': 'two-sum',
            'title': 'Two Sum'
          },
          'topicTags': [
            {'tagId': 'array', 'slug': 'array', 'name': 'Array'},
            {'tagId': 'hash-table', 'slug': 'hash-table', 'name': 'Hash Table'},
          ],
        },
      };

      final details = LeetCodeMapper.parseSubmissionDetails(rawJson);
      expect(details.code, contains('def twoSum'));
      expect(details.language, 'python3');
      expect(details.runtimeMs, 28);
      expect(details.runtimePercentile, 95.4);
      expect(details.memoryPercentile, 82.1);
      expect(details.tags, ['Array', 'Hash Table']);
    });

    test('fetchAllAcceptedSubmissions paginates and collects solves', () async {
      final page1Response = {
        'data': {
          'submissionList': {
            'hasNext': true,
            'submissions': [
              {
                'id': '201',
                'statusDisplay': 'Accepted',
                'lang': 'java',
                'runtime': '2 ms',
                'memory': '42.1 MB',
                'timestamp': 1700000000,
                'title': 'Invert Binary Tree',
                'titleSlug': 'invert-binary-tree',
              },
            ],
          },
        },
      };

      final page2Response = {
        'data': {
          'submissionList': {
            'hasNext': false,
            'submissions': [
              {
                'id': '202',
                'statusDisplay': 'Accepted',
                'lang': 'java',
                'runtime': '1 ms',
                'memory': '41.8 MB',
                'timestamp': 1699990000,
                'title': 'Same Tree',
                'titleSlug': 'same-tree',
              },
            ],
          },
        },
      };

      var callCount = 0;
      when(() => mockDio.post<Map<String, dynamic>>(
            '/graphql',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        callCount++;
        return Response<Map<String, dynamic>>(
          data: callCount == 1 ? page1Response : page2Response,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/graphql'),
        );
      });

      final subs = await client.fetchAllAcceptedSubmissions(maxPages: 5);
      expect(subs.length, 2);
      expect(subs[0].problemTitle, 'Invert Binary Tree');
      expect(subs[1].problemTitle, 'Same Tree');
    });
  });
}
