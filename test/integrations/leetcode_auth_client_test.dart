import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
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
      delayFn: (_) async {},
      requestDelay: Duration.zero,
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
          'notes': 'Use hash map for O(n) lookup.',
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
      expect(details.notes, 'Use hash map for O(n) lookup.');
    });

    test(
        'fetchAllAcceptedSubmissions paginates past 20 until hasNext is false with lastKey',
        () async {
      final page1 = {
        'data': {
          'submissionList': {
            'lastKey': 'cursor_20',
            'hasNext': true,
            'submissions': List.generate(
              20,
              (i) => {
                'id': '${100 + i}',
                'statusDisplay': 'Accepted',
                'lang': 'python3',
                'runtime': '10 ms',
                'memory': '16.0 MB',
                'timestamp': 1700001000 - i,
                'title': 'Problem $i',
                'titleSlug': 'problem-$i',
              },
            ),
          },
        },
      };

      final page2 = {
        'data': {
          'submissionList': {
            'lastKey': null,
            'hasNext': false,
            'submissions': [
              {
                'id': '200',
                'statusDisplay': 'Accepted',
                'lang': 'cpp',
                'runtime': '2 ms',
                'memory': '11.2 MB',
                'timestamp': 1699990000,
                'title': 'Problem 20',
                'titleSlug': 'problem-20',
              },
            ],
          },
        },
      };

      final capturedOffsets = <int?>[];
      final capturedKeys = <String?>[];
      var callCount = 0;
      when(() => mockDio.post<Map<String, dynamic>>(
            '/graphql',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((invocation) async {
        callCount++;
        final body = invocation.namedArguments[#data] as Map<String, dynamic>;
        final vars = body['variables'] as Map<String, dynamic>;
        capturedOffsets.add(vars['offset'] as int?);
        capturedKeys.add(vars['lastKey'] as String?);
        return Response<Map<String, dynamic>>(
          data: callCount == 1 ? page1 : page2,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/graphql'),
        );
      });

      final subs = await client.fetchAllAcceptedSubmissions();
      expect(subs.length, 21);
      expect(capturedOffsets, [0, 20]);
      expect(capturedKeys, [null, 'cursor_20']);
      expect(client.lastFetchWasCompleteHistory, isTrue);
    });

    test(
        'deduplicateByProblemAndLanguage keeps latest Accepted per problem+language and earliest date per slug',
        () {
      final t1 = DateTime.utc(2026, 1, 1);
      final t2 = DateTime.utc(2026, 1, 5);
      final t3 = DateTime.utc(2026, 1, 3);
      final result = LeetCodeAuthClient.deduplicateByProblemAndLanguage([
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

    test('retries with backoff on 429 during submissionDetails fetch',
        () async {
      final delays = <Duration>[];
      final retryingClient = LeetCodeAuthClient(
        dio: mockDio,
        circuitBreaker: breaker,
        secureStore: mockSecureStore,
        delayFn: (d) async => delays.add(d),
        requestDelay: Duration.zero,
      );

      var attempts = 0;
      when(() => mockDio.post<Map<String, dynamic>>(
            '/graphql',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        attempts++;
        if (attempts == 1) {
          throw DioException(
            requestOptions: RequestOptions(path: '/graphql'),
            response: Response(
              requestOptions: RequestOptions(path: '/graphql'),
              statusCode: 429,
              headers: Headers.fromMap({
                'retry-after': ['2'],
              }),
            ),
          );
        }
        return Response<Map<String, dynamic>>(
          data: {
            'data': {
              'submissionDetails': {
                'code': 'class Solution {}',
                'lang': {'name': 'cpp'},
                'notes': 'Retried cleanly',
              },
            },
          },
          statusCode: 200,
          requestOptions: RequestOptions(path: '/graphql'),
        );
      });

      final details = await retryingClient.fetchSubmissionDetails(999);
      expect(attempts, 2);
      expect(delays, [const Duration(seconds: 2)]);
      expect(details.notes, 'Retried cleanly');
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
