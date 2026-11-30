import 'dart:async';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_queries.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Authenticated GraphQL client for LeetCode.
/// Uses the user's active session cookie and CSRF token stored securely in [SecureStore].
/// Enables importing full accepted submission history, source code, percentiles, and runtime stats.
class LeetCodeAuthClient implements PlatformProvider {
  LeetCodeAuthClient({
    Dio? dio,
    CircuitBreaker? circuitBreaker,
    SecureStore? secureStore,
    LeetCodePublicClient? publicClient,
    String baseUrl = 'https://leetcode.com',
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 20),
                headers: <String, String>{
                  'Content-Type': 'application/json',
                  'User-Agent':
                      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
                  'Referer': 'https://leetcode.com/',
                  'Origin': 'https://leetcode.com',
                },
              ),
            ),
        _breaker = circuitBreaker ??
            CircuitBreaker(
              serviceName: 'leetcode_auth',
              failureThreshold: 3,
              resetTimeout: const Duration(seconds: 30),
            ),
        _secureStore = secureStore ?? SecureStore(),
        _publicClient = publicClient ?? LeetCodePublicClient(baseUrl: baseUrl);

  final Dio _dio;
  final CircuitBreaker _breaker;
  final SecureStore _secureStore;
  final LeetCodePublicClient _publicClient;
  static const _uuid = Uuid();

  @override
  String get platformId => 'leetcode_auth';

  Future<Map<String, String>> _buildAuthHeaders({
    String? sessionCookie,
    String? csrfToken,
  }) async {
    String? session = sessionCookie;
    String? csrf = csrfToken;

    if (session == null || csrf == null) {
      final creds = await _secureStore.getLeetCodeSession();
      session ??= creds.session;
      csrf ??= creds.csrf;
    }

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      'Referer': 'https://leetcode.com/',
      'Origin': 'https://leetcode.com',
    };

    if (session != null && session.isNotEmpty) {
      final cookieParts = <String>['LEETCODE_SESSION=$session'];
      if (csrf != null && csrf.isNotEmpty) {
        cookieParts.add('csrftoken=$csrf');
        headers['x-csrftoken'] = csrf;
      }
      headers['Cookie'] = cookieParts.join('; ');
    }

    return headers;
  }

  Future<Map<String, dynamic>> _postGraphQL(
    String query,
    Map<String, dynamic> variables, {
    String? sessionCookie,
    String? csrfToken,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();

    return _breaker.execute(() async {
      final sw = Stopwatch()..start();
      AppLogger.instance.info(
        'leetcode_auth_graphql_request',
        operationId: opId,
        feature: 'leetcode_auth_client',
        message: 'Variables: ${variables.keys.toList()}',
      );

      const maxAttempts = 3;
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        try {
          final headers = await _buildAuthHeaders(
            sessionCookie: sessionCookie,
            csrfToken: csrfToken,
          );

          final response = await _dio.post<Map<String, dynamic>>(
            '/graphql',
            data: <String, dynamic>{
              'query': query,
              'variables': variables,
            },
            options: Options(headers: headers),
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
            'leetcode_auth_graphql_success',
            operationId: opId,
            feature: 'leetcode_auth_client',
            durationMs: sw.elapsedMilliseconds,
          );
          return data;
        } on DioException catch (e) {
          final status = e.response?.statusCode;
          final isRetryableRateOrServer = status == 429 ||
              (status != null && status >= 500 && status < 600);
          if (isRetryableRateOrServer && attempt < maxAttempts - 1) {
            await Future<void>.delayed(
                Duration(milliseconds: 500 * (1 << attempt)));
            continue;
          }

          sw.stop();
          AppLogger.instance.error(
            'leetcode_auth_network_error',
            operationId: opId,
            feature: 'leetcode_auth_client',
            error: e.message,
            durationMs: sw.elapsedMilliseconds,
          );
          rethrow;
        }
      }

      throw const FormatException('Exhausted LeetCode retry attempts');
    });
  }

  /// Verifies whether the provided or stored session credentials are valid and active.
  Future<bool> checkSession({
    String? sessionCookie,
    String? csrfToken,
    String? operationId,
  }) async {
    try {
      final data = await _postGraphQL(
        LeetCodeQueries.getUserStatus,
        <String, dynamic>{},
        sessionCookie: sessionCookie,
        csrfToken: csrfToken,
        operationId: operationId,
      );
      final status = LeetCodeMapper.parseUserStatus(data);
      return status.isSignedIn;
    } catch (_) {
      return false;
    }
  }

  /// Retrieves the authenticated username from the session.
  Future<String?> getAuthenticatedUsername({
    String? sessionCookie,
    String? csrfToken,
    String? operationId,
  }) async {
    try {
      final data = await _postGraphQL(
        LeetCodeQueries.getUserStatus,
        <String, dynamic>{},
        sessionCookie: sessionCookie,
        csrfToken: csrfToken,
        operationId: operationId,
      );
      final status = LeetCodeMapper.parseUserStatus(data);
      return status.isSignedIn ? status.username : null;
    } catch (_) {
      return null;
    }
  }

  /// Fetches raw submission details (source code, percentiles, runtime, memory).
  Future<
      ({
        String? code,
        String? language,
        int? runtimeMs,
        double? runtimePercentile,
        int? memoryBytes,
        double? memoryPercentile,
        List<String> tags,
      })> fetchSubmissionDetails(
    int submissionId, {
    String? sessionCookie,
    String? csrfToken,
    String? operationId,
  }) async {
    final data = await _postGraphQL(
      LeetCodeQueries.getSubmissionDetails,
      <String, dynamic>{'submissionId': submissionId},
      sessionCookie: sessionCookie,
      csrfToken: csrfToken,
      operationId: operationId,
    );
    return LeetCodeMapper.parseSubmissionDetails(data);
  }

  /// Paginates through full submission history, filtering for accepted solves,
  /// and retrieves source code for each solve.
  Future<List<PlatformSubmission>> fetchAllAcceptedSubmissions({
    int maxPages = 25,
    int pageSize = 20,
    DateTime? since,
    void Function(int count)? onProgress,
    String? operationId,
  }) async {
    final allAccepted = <PlatformSubmission>[];
    var offset = 0;
    var hasNext = true;
    var page = 0;

    while (hasNext && page < maxPages) {
      final data = await _postGraphQL(
        LeetCodeQueries.getSubmissionList,
        <String, dynamic>{
          'offset': offset,
          'limit': pageSize,
        },
        operationId: operationId,
      );

      final result = LeetCodeMapper.parseAuthSubmissions(data, since: since);
      for (final sub in result.submissions) {
        allAccepted.add(sub);
      }

      onProgress?.call(allAccepted.length);
      hasNext = result.hasNext;
      offset += pageSize;
      page++;

      if (result.submissions.isEmpty && !result.hasNext) {
        break;
      }
    }

    return allAccepted;
  }

  @override
  Future<bool> validateUser(String username, {String? operationId}) async {
    final authedUsername =
        await getAuthenticatedUsername(operationId: operationId);
    if (authedUsername != null &&
        authedUsername.toLowerCase() == username.toLowerCase()) {
      return true;
    }
    return _publicClient.validateUser(username, operationId: operationId);
  }

  @override
  Future<PlatformUserStats> fetchUserStats(
    String username, {
    String? operationId,
  }) {
    return _publicClient.fetchUserStats(username, operationId: operationId);
  }

  @override
  Future<Map<DateTime, int>> fetchSubmissionCalendar(
    String username, {
    String? operationId,
  }) {
    return _publicClient.fetchSubmissionCalendar(
      username,
      operationId: operationId,
    );
  }

  bool lastFetchWasCompleteHistory = false;

  @override
  Future<List<PlatformSubmission>> fetchRecentAcceptedSubmissions(
    String username, {
    int limit = 20,
    DateTime? since,
    String? operationId,
  }) async {
    // If authenticated session is valid, fetch via submissionList and enrich with code
    final isAuthed = await checkSession(operationId: operationId);
    if (isAuthed) {
      final maxPages = limit >= 100 ? 100 : (limit / 20).ceil().clamp(1, 10);
      final allAccepted = <PlatformSubmission>[];
      var offset = 0;
      var hasNext = true;
      var page = 0;

      while (hasNext && page < maxPages) {
        final data = await _postGraphQL(
          LeetCodeQueries.getSubmissionList,
          <String, dynamic>{
            'offset': offset,
            'limit': 20,
          },
          operationId: operationId,
        );
        final result = LeetCodeMapper.parseAuthSubmissions(data, since: since);
        allAccepted.addAll(result.submissions);
        hasNext = result.hasNext;
        offset += 20;
        page++;
        if (result.submissions.isEmpty && !result.hasNext) {
          break;
        }
      }

      // True only when pagination exhausted all pages without hitting cap or incremental cutoff.
      lastFetchWasCompleteHistory = !hasNext && since == null;

      // Deduplicate by titleSlug preserving earliest & latest timestamps, enriching only the latest accepted solve per problem.
      final bySlug = <String, PlatformSubmission>{};
      final earliestBySlug = <String, DateTime>{};
      for (final sub in allAccepted) {
        final slug = sub.problemSlug.trim().toLowerCase();
        if (slug.isEmpty) continue;
        final prevEarliest = earliestBySlug[slug];
        if (prevEarliest == null ||
            (sub.solvedAt.millisecondsSinceEpoch > 86400000 &&
                sub.solvedAt.isBefore(prevEarliest))) {
          earliestBySlug[slug] = sub.solvedAt;
        }
        final existing = bySlug[slug];
        if (existing == null || sub.solvedAt.isAfter(existing.solvedAt)) {
          bySlug[slug] = sub;
        }
      }

      final sliced = limit >= 100
          ? bySlug.values.toList()
          : bySlug.values.take(limit).toList();

      // Enrich unique accepted submissions with source code & percentiles.
      final enriched = <PlatformSubmission>[];
      for (final sub in sliced) {
        final subIdInt = int.tryParse(sub.id);
        if (subIdInt != null) {
          try {
            final details = await fetchSubmissionDetails(
              subIdInt,
              operationId: operationId,
            );
            enriched.add(
              sub.copyWith(
                solutionCode: details.code,
                language: details.language ?? sub.language,
                runtimeMs: details.runtimeMs ?? sub.runtimeMs,
                runtimePercentile: details.runtimePercentile,
                memoryBytes: details.memoryBytes ?? sub.memoryBytes,
                memoryPercentile: details.memoryPercentile,
                tags: details.tags.isNotEmpty ? details.tags : sub.tags,
              ),
            );
          } catch (_) {
            enriched.add(sub);
          }
        } else {
          enriched.add(sub);
        }
      }
      return enriched;
    }

    lastFetchWasCompleteHistory = false;
    // Fallback to public client if session is not active
    return _publicClient.fetchRecentAcceptedSubmissions(
      username,
      limit: limit,
      since: since,
      operationId: operationId,
    );
  }

  @override
  Future<PlatformProblemDetail?> fetchProblemDetail(
    String problemSlugOrId, {
    String? operationId,
  }) {
    return _publicClient.fetchProblemDetail(
      problemSlugOrId,
      operationId: operationId,
    );
  }
}
