import 'dart:async';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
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
    Future<void> Function(Duration)? delayFn,
    Duration requestDelay = const Duration(milliseconds: 200),
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: AsyncTimeout.networkTimeout,
                receiveTimeout: AsyncTimeout.networkTimeout,
                sendTimeout: AsyncTimeout.networkTimeout,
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
              failureThreshold: 5,
              resetTimeout: const Duration(seconds: 30),
            ),
        _secureStore = secureStore ?? SecureStore(),
        _publicClient = publicClient ?? LeetCodePublicClient(baseUrl: baseUrl),
        _delayFn = delayFn ?? Future<void>.delayed,
        _requestDelay = requestDelay;

  final Dio _dio;
  final CircuitBreaker _breaker;
  final SecureStore _secureStore;
  final LeetCodePublicClient _publicClient;
  final Future<void> Function(Duration) _delayFn;
  final Duration _requestDelay;
  static const _uuid = Uuid();

  Duration _extractRetryDelay(DioException e, int attempt) {
    final retryAfter = int.tryParse(
      e.response?.headers.value('retry-after')?.trim() ?? '',
    );
    if (retryAfter != null && retryAfter > 0) {
      return Duration(seconds: retryAfter.clamp(1, 60));
    }
    return Duration(milliseconds: 1000 * (1 << attempt));
  }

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

      const maxAttempts = 5;
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        try {
          final headers = await _buildAuthHeaders(
            sessionCookie: sessionCookie,
            csrfToken: csrfToken,
          );

          final response = await _dio
              .post<Map<String, dynamic>>(
                '/graphql',
                data: <String, dynamic>{
                  'query': query,
                  'variables': variables,
                },
                options: Options(headers: headers),
              )
              .timeout(AsyncTimeout.networkTimeout);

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
            final lower = firstError.toLowerCase();
            if (lower.contains('not signed in') ||
                lower.contains('authentication') ||
                lower.contains('permission denied')) {
              throw const LeetCodeSyncException(
                'LeetCode session expired. Sign in to LeetCode again.',
                code: 'SESSION_EXPIRED',
              );
            }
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
          if (status == 401 || status == 403) {
            throw const LeetCodeSyncException(
              'LeetCode session expired. Sign in to LeetCode again.',
              code: 'SESSION_EXPIRED',
            );
          }
          final isRetryableRateOrServer = status == 429 ||
              (status != null && status >= 500 && status < 600);
          if (isRetryableRateOrServer && attempt < maxAttempts - 1) {
            await _delayFn(_extractRetryDelay(e, attempt));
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

  /// Fetches raw submission details (source code, percentiles, runtime, memory, tags, notes).
  Future<
      ({
        String? code,
        String? language,
        int? runtimeMs,
        double? runtimePercentile,
        int? memoryBytes,
        double? memoryPercentile,
        List<String> tags,
        String? notes,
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

  /// Paginates through full submission history until `hasNext` is false (never
  /// truncating at 20), filtering for accepted solves.
  Future<List<PlatformSubmission>> fetchAllAcceptedSubmissions({
    int? maxPages,
    int pageSize = 20,
    int startOffset = 0,
    String? initialLastKey,
    DateTime? since,
    void Function(int count)? onProgress,
    void Function(int nextOffset, String? lastKey, int totalAccepted)?
        onPageCheckpoint,
    String? operationId,
  }) async {
    final allAccepted = <PlatformSubmission>[];
    var offset = startOffset;
    String? lastKey = initialLastKey;
    var hasNext = true;
    var page = 0;

    while (hasNext && (maxPages == null || page < maxPages)) {
      if (page > 0 && _requestDelay > Duration.zero) {
        await _delayFn(_requestDelay);
      }

      final variables = <String, dynamic>{
        'offset': offset,
        'limit': pageSize,
        if (lastKey != null && lastKey.isNotEmpty) 'lastKey': lastKey,
      };
      final data = await _postGraphQL(
        LeetCodeQueries.getSubmissionList,
        variables,
        operationId: operationId,
      );

      final result = LeetCodeMapper.parseAuthSubmissions(data, since: since);
      for (final sub in result.submissions) {
        allAccepted.add(sub);
      }

      final rawSubList = data['submissionList'] as Map<String, dynamic>?;
      final rawItems =
          rawSubList?['submissions'] as List<dynamic>? ?? const <dynamic>[];
      final hitSinceCutoff = since != null &&
          rawItems.any((item) {
            if (item is! Map<String, dynamic>) return false;
            final rawTs = item['timestamp'];
            final tsSeconds = rawTs is num
                ? rawTs.toInt()
                : int.tryParse(rawTs?.toString() ?? '') ?? 0;
            if (tsSeconds <= 0) return false;
            final dt = DateTime.fromMillisecondsSinceEpoch(
              tsSeconds * 1000,
              isUtc: true,
            );
            return dt.isBefore(since);
          });

      offset += pageSize;
      final nextLastKey = result.lastKey;
      final stalledPagination =
          rawItems.isEmpty && (nextLastKey == null || nextLastKey == lastKey);
      lastKey = nextLastKey;
      hasNext = result.hasNext && !hitSinceCutoff && !stalledPagination;
      page++;

      onProgress?.call(allAccepted.length);
      onPageCheckpoint?.call(offset, lastKey, allAccepted.length);

      if (rawItems.isEmpty && !result.hasNext) {
        break;
      }
    }

    lastFetchWasCompleteHistory = !hasNext && since == null;
    return allAccepted;
  }

  /// Keeps the latest Accepted submission for each `(problemSlug, language)` pair,
  /// sorting newest-first and tracking the earliest solve date per `problemSlug`.
  static ({
    List<PlatformSubmission> latestPerProblemAndLang,
    Map<String, DateTime> earliestSolvedAtBySlug,
  }) deduplicateByProblemAndLanguage(List<PlatformSubmission> submissions) {
    final bySlugAndLang = <String, PlatformSubmission>{};
    final earliestBySlug = <String, DateTime>{};

    for (final sub in submissions) {
      final slug = sub.problemSlug.trim().toLowerCase();
      if (slug.isEmpty) continue;
      final langKey = (sub.language ?? 'unknown').trim().toLowerCase();
      final compositeKey = '$slug::$langKey';

      if (sub.solvedAt.millisecondsSinceEpoch > 86400000) {
        final prevEarliest = earliestBySlug[slug];
        if (prevEarliest == null || sub.solvedAt.isBefore(prevEarliest)) {
          earliestBySlug[slug] = sub.solvedAt;
        }
      }

      final existing = bySlugAndLang[compositeKey];
      if (existing == null || sub.solvedAt.isAfter(existing.solvedAt)) {
        bySlugAndLang[compositeKey] = sub;
      }
    }

    final list = bySlugAndLang.values.toList()
      ..sort((a, b) => a.solvedAt.compareTo(b.solvedAt));
    return (
      latestPerProblemAndLang: list,
      earliestSolvedAtBySlug: earliestBySlug,
    );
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
    void Function(int processed, int total, String title)? onDetailsProgress,
    void Function(int fetchedCount)? onListProgress,
  }) async {
    // Check whether an authenticated session is still valid. If expired,
    // throw SESSION_EXPIRED so SyncEngine clears stale cookies cleanly.
    final isAuthed = await checkSession(operationId: operationId);
    if (!isAuthed) {
      lastFetchWasCompleteHistory = false;
      throw const LeetCodeSyncException(
        'LeetCode session expired. Sign in to LeetCode again.',
        code: 'SESSION_EXPIRED',
      );
    }

    final allAccepted = await fetchAllAcceptedSubmissions(
      maxPages: since == null ? null : (limit / 20).ceil().clamp(1, 100),
      pageSize: 20,
      since: since,
      onProgress: onListProgress,
      operationId: operationId,
    );

    // Take the latest Accepted submission per (problemSlug, language) so multi-language
    // solves each keep their own latest code and notes.
    final deduped = deduplicateByProblemAndLanguage(allAccepted);
    final targets = deduped.latestPerProblemAndLang;

    final enriched = <PlatformSubmission>[];
    for (var i = 0; i < targets.length; i++) {
      final sub = targets[i];
      onDetailsProgress?.call(i + 1, targets.length, sub.problemTitle);

      final subIdInt = int.tryParse(sub.id);
      if (subIdInt != null) {
        if (i > 0 && _requestDelay > Duration.zero) {
          await _delayFn(_requestDelay);
        }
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
              notes: details.notes ?? sub.notes,
            ),
          );
        } on LeetCodeSyncException {
          rethrow;
        } on DioException catch (e) {
          final status = e.response?.statusCode;
          if (status == 429 || status == 401 || status == 403) {
            rethrow;
          }
          enriched.add(sub);
        } on FormatException {
          enriched.add(sub);
        }
      } else {
        enriched.add(sub);
      }
    }
    return enriched;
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
