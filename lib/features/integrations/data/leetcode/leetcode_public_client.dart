import 'dart:async';
import 'dart:convert';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_queries.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class LeetCodeCatalogQuestion {
  const LeetCodeCatalogQuestion({
    required this.slug,
    required this.frontendId,
    required this.title,
    required this.difficulty,
    required this.topics,
    required this.url,
  });

  final String slug;
  final String frontendId;
  final String title;
  final String difficulty;
  final List<String> topics;
  final String url;
}

/// Client for LeetCode's public GraphQL endpoint.
/// Handles user profile statistics, recent accepted problem lists, and problem statement details.
/// Respects circuit breaking, rate-limit exponential backoff, and structured logging.
class LeetCodePublicClient implements PlatformProvider {
  LeetCodePublicClient({
    Dio? dio,
    CircuitBreaker? circuitBreaker,
    String baseUrl = 'https://leetcode.com',
    Future<void> Function(Duration)? delayFn,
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
                },
              ),
            ),
        _breaker = circuitBreaker ??
            CircuitBreaker(
              serviceName: 'leetcode_public',
              failureThreshold: 3,
              resetTimeout: const Duration(seconds: 30),
            ),
        _delayFn = delayFn ?? Future<void>.delayed;

  final Dio _dio;
  final CircuitBreaker _breaker;
  final Future<void> Function(Duration) _delayFn;
  static const _uuid = Uuid();

  /// Actual count returned in the most recent `recentAcSubmissionList` call,
  /// recorded so the UI can detect and report LeetCode's ~20-item public cap.
  int? lastRecentListReturnedCount;
  bool lastPublicCapDetected = false;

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

      const maxAttempts = 3;
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        try {
          final response = await _dio.post<Map<String, dynamic>>(
            '/graphql',
            data: <String, dynamic>{
              'query': query,
              'variables': variables,
            },
          ).timeout(AsyncTimeout.networkTimeout);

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
          final status = e.response?.statusCode;
          final isRetryableRateOrServer = status == 429 ||
              (status != null && status >= 500 && status < 600);
          if (isRetryableRateOrServer && attempt < maxAttempts - 1) {
            await _delayFn(Duration(milliseconds: 500 * (1 << attempt)));
            continue;
          }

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
      }

      throw const FormatException('Exhausted LeetCode retry attempts');
    });
  }

  @override
  Future<bool> validateUser(String username, {String? operationId}) async {
    final data = await _postGraphQL(
      LeetCodeQueries.getUserProfile,
      <String, dynamic>{'username': username},
      operationId: operationId,
    );
    final matchedUser = data['matchedUser'];
    return matchedUser != null;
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
    final rawList =
        data['recentAcSubmissionList'] as List<dynamic>? ?? const [];
    lastRecentListReturnedCount = rawList.length;
    lastPublicCapDetected = limit > rawList.length && rawList.length <= 20;
    AppLogger.instance.info(
      'leetcode_public_recent_list',
      operationId: operationId,
      feature: 'leetcode_client',
      message:
          'requested=$limit rawReturned=${rawList.length} capDetected=$lastPublicCapDetected',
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

  /// Resolves a LeetCode URL, slug, numeric problem ID, or title search query
  /// into a matching [PlatformProblemDetail].
  Future<PlatformProblemDetail?> resolveProblem(
    String rawInput, {
    String? operationId,
  }) async {
    final directSlug = extractSlugFromInput(rawInput);
    if (directSlug != null) {
      final detail =
          await fetchProblemDetail(directSlug, operationId: operationId);
      if (detail != null) return detail;
    }

    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;

    final data = await _postGraphQL(
      LeetCodeQueries.searchProblemset,
      <String, dynamic>{
        'categorySlug': '',
        'skip': 0,
        'limit': 10,
        'filters': {'searchKeywords': trimmed},
      },
      operationId: operationId,
    );
    final listWrapper = data['problemsetQuestionList'] as Map<String, dynamic>?;
    final questions =
        (listWrapper?['questions'] as List<dynamic>? ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .toList();
    if (questions.isEmpty) return null;

    final exact = questions.firstWhere(
      (q) =>
          q['questionFrontendId']?.toString() == trimmed ||
          (q['titleSlug'] as String?)?.toLowerCase() == trimmed.toLowerCase() ||
          (q['title'] as String?)?.toLowerCase() == trimmed.toLowerCase(),
      orElse: () => questions.first,
    );
    final slug = exact['titleSlug'] as String?;
    if (slug == null || slug.isEmpty) return null;
    return fetchProblemDetail(slug, operationId: operationId);
  }

  static const _prefAllQuestionsTotals = 'lc_all_questions_totals_v1';
  static const Duration _totalsCacheTtl = Duration(hours: 24);

  /// Fetches live total question counts across Easy / Medium / Hard from
  /// LeetCode (`allQuestionsCount`), cached for 24 hours in [SharedPreferences].
  Future<LeetCodeQuestionTotals?> fetchAllQuestionsCount({
    bool forceRefresh = false,
    String? operationId,
  }) async {
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      if (!forceRefresh) {
        final cached = prefs.getString(_prefAllQuestionsTotals);
        if (cached != null && cached.isNotEmpty) {
          final parsed = LeetCodeQuestionTotals.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          if (parsed != null &&
              parsed.fetchedAt != null &&
              DateTime.now().difference(parsed.fetchedAt!) < _totalsCacheTtl) {
            return parsed;
          }
        }
      }
    } catch (_) {}

    try {
      final data = await _postGraphQL(
        LeetCodeQueries.getAllQuestionsCount,
        const <String, dynamic>{},
        operationId: operationId,
      );
      final totals = LeetCodeMapper.parseAllQuestionsCount(data);
      if (totals != null && prefs != null) {
        await prefs.setString(
          _prefAllQuestionsTotals,
          jsonEncode(totals.toJson()),
        );
      }
      return totals;
    } catch (_) {
      return null;
    }
  }

  /// Fetches live user question progress (attempting & beats %) via
  /// `userProfileUserQuestionProgressV2`. Returns `null` if unavailable.
  Future<LeetCodeUserProgress?> fetchUserQuestionProgress(
    String username, {
    String? operationId,
  }) async {
    try {
      final data = await _postGraphQL(
        LeetCodeQueries.getUserQuestionProgress,
        <String, dynamic>{'userSlug': username},
        operationId: operationId,
      );
      return LeetCodeMapper.parseUserQuestionProgress(data);
    } catch (_) {
      return null;
    }
  }

  /// Fetches the user's LeetCode avatar URL from their public profile.
  Future<String?> fetchUserAvatarUrl(
    String username, {
    String? operationId,
  }) async {
    try {
      final data = await _postGraphQL(
        LeetCodeQueries.getUserProfile,
        <String, dynamic>{'username': username},
        operationId: operationId,
      );
      return LeetCodeMapper.parseUserAvatarUrl(data);
    } catch (_) {
      return null;
    }
  }

  /// Fetches a page of real public LeetCode problems from `problemsetQuestionList`
  /// for local recommendation catalog caching. Never fabricates items.
  Future<List<LeetCodeCatalogQuestion>> fetchProblemCatalogPage({
    int skip = 0,
    int limit = 100,
    String categorySlug = '',
    String? operationId,
  }) async {
    final data = await _postGraphQL(
      LeetCodeQueries.searchProblemset,
      <String, dynamic>{
        'categorySlug': categorySlug,
        'skip': skip,
        'limit': limit,
        'filters': const <String, dynamic>{},
      },
      operationId: operationId,
    );
    final listWrapper = data['problemsetQuestionList'] as Map<String, dynamic>?;
    final rawQuestions =
        (listWrapper?['questions'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>();

    final parsed = <LeetCodeCatalogQuestion>[];
    for (final q in rawQuestions) {
      final slug = (q['titleSlug'] as String? ?? '').trim();
      final title = (q['title'] as String? ?? '').trim();
      if (slug.isEmpty || title.isEmpty) continue;

      final frontendId = q['questionFrontendId']?.toString().trim() ?? '';
      final difficulty = (q['difficulty'] as String? ?? 'Medium').trim();
      final rawTags = q['topicTags'] as List<dynamic>? ?? const <dynamic>[];
      final topics = <String>[
        for (final t in rawTags.whereType<Map<String, dynamic>>())
          if ((t['name'] as String? ?? '').trim().isNotEmpty)
            (t['name'] as String).trim(),
      ];

      parsed.add(
        LeetCodeCatalogQuestion(
          slug: slug,
          frontendId: frontendId,
          title: title,
          difficulty: difficulty,
          topics: topics,
          url: 'https://leetcode.com/problems/$slug/',
        ),
      );
    }
    return parsed;
  }

  /// Extracts a LeetCode `titleSlug` from a full problem URL or slug-like text.
  static String? extractSlugFromInput(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    final looksLikeUrl = trimmed.contains('://') ||
        trimmed.contains('/') ||
        (uri?.hasScheme ?? false);
    if (looksLikeUrl) {
      if (uri == null || !uri.hasAuthority || uri.userInfo.isNotEmpty) {
        return null;
      }
      final scheme = uri.scheme.toLowerCase();
      if (scheme != 'https' && scheme != 'http') return null;
      if (uri.hasPort) {
        final expectedPort = scheme == 'https' ? 443 : 80;
        if (uri.port != expectedPort) return null;
      }
      final host = uri.host.toLowerCase();
      if (host != 'leetcode.com' && host != 'www.leetcode.com') {
        return null;
      }
      if (uri.pathSegments.length >= 2 && uri.pathSegments[0] == 'problems') {
        final seg = uri.pathSegments[1].trim().toLowerCase();
        return seg.isNotEmpty ? seg : null;
      }
      return null;
    }

    // Pure numeric frontend id or multi-word search goes through GraphQL search
    if (RegExp(r'^\d+$').hasMatch(trimmed)) {
      return null;
    }

    final slugCandidate = trimmed
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '-');
    return slugCandidate.isNotEmpty ? slugCandidate : null;
  }
}
