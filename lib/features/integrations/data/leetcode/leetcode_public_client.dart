import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_queries.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Client for LeetCode's public GraphQL endpoint.
/// Handles user profile statistics, recent accepted problem lists, and problem statement details.
/// Respects circuit breaking, network timeouts, and structured operation logging.
class LeetCodePublicClient implements PlatformProvider {
  LeetCodePublicClient({
    Dio? dio,
    CircuitBreaker? circuitBreaker,
    String baseUrl = 'https://leetcode.com',
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                headers: <String, String>{
                  'Content-Type': 'application/json',
                  'User-Agent':
                      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
                  'Referer': 'https://leetcode.com/',
                },
              ),
            ),
        _breaker = circuitBreaker ??
            CircuitBreaker(
              serviceName: 'leetcode_public',
              failureThreshold: 3,
              resetTimeout: const Duration(seconds: 30),
            );

  final Dio _dio;
  final CircuitBreaker _breaker;
  static const _uuid = Uuid();

  @override
  String get platformId => 'leetcode';

  Future<Map<String, dynamic>> _postGraphQL(
    String query,
    Map<String, dynamic> variables, {
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();

    return _breaker.execute(() async {
      final sw = Stopwatch()..start();
      AppLogger.instance.info(
        'leetcode_graphql_request',
        operationId: opId,
        feature: 'leetcode_client',
        message:
            'Executing GraphQL query with variables: ${variables.keys.toList()}',
      );

      try {
        final response = await _dio.post<Map<String, dynamic>>(
          '/graphql',
          data: <String, dynamic>{
            'query': query,
            'variables': variables,
          },
        );

        sw.stop();
        final body = response.data;
        if (body == null) {
          throw const FormatException('Empty response from LeetCode GraphQL');
        }

        final errors = body['errors'] as List<dynamic>?;
        if (errors != null && errors.isNotEmpty) {
          final first = errors.first;
          final firstError =
              (first is Map<String, dynamic> ? first['message'] : null)
                      ?.toString() ??
                  'GraphQL Error';
          throw FormatException('LeetCode GraphQL error: $firstError');
        }

        final data =
            body['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
        AppLogger.instance.info(
          'leetcode_graphql_success',
          operationId: opId,
          feature: 'leetcode_client',
          durationMs: sw.elapsedMilliseconds,
        );
        return data;
      } on DioException catch (e) {
        sw.stop();
        AppLogger.instance.error(
          'leetcode_network_error',
          operationId: opId,
          feature: 'leetcode_client',
          error: e.message,
          durationMs: sw.elapsedMilliseconds,
        );
        rethrow;
      }
    });
  }

  @override
  Future<bool> validateUser(String username, {String? operationId}) async {
    try {
      final data = await _postGraphQL(
        LeetCodeQueries.getUserProfile,
        <String, dynamic>{'username': username},
        operationId: operationId,
      );
      final matchedUser = data['matchedUser'];
      return matchedUser != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<PlatformUserStats> fetchUserStats(
    String username, {
    String? operationId,
  }) async {
    final data = await _postGraphQL(
      LeetCodeQueries.getUserProfile,
      <String, dynamic>{'username': username},
      operationId: operationId,
    );
    return LeetCodeMapper.parseUserStats(data, username);
  }

  @override
  Future<Map<DateTime, int>> fetchSubmissionCalendar(
    String username, {
    String? operationId,
  }) async {
    final data = await _postGraphQL(
      LeetCodeQueries.getUserProfile,
      <String, dynamic>{'username': username},
      operationId: operationId,
    );
    return LeetCodeMapper.parseSubmissionCalendar(data);
  }

  @override
  Future<List<PlatformSubmission>> fetchRecentAcceptedSubmissions(
    String username, {
    int limit = 20,
    DateTime? since,
    String? operationId,
  }) async {
    final data = await _postGraphQL(
      LeetCodeQueries.getRecentAcSubmissions,
      <String, dynamic>{'username': username, 'limit': limit},
      operationId: operationId,
    );
    return LeetCodeMapper.parseRecentAcList(data, since: since);
  }

  @override
  Future<PlatformProblemDetail?> fetchProblemDetail(
    String problemSlugOrId, {
    String? operationId,
  }) async {
    try {
      final data = await _postGraphQL(
        LeetCodeQueries.getQuestionDetail,
        <String, dynamic>{'titleSlug': problemSlugOrId},
        operationId: operationId,
      );
      return LeetCodeMapper.parseProblemDetail(data);
    } catch (_) {
      return null;
    }
  }
}
