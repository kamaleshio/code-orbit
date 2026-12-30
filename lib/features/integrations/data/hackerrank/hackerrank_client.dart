import 'dart:async';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Public profile & badge client for HackerRank.
///
/// Uses HackerRank's public REST profile, badges, and recent-challenges endpoints.
/// HackerRank does not expose source code or complete lifetime submission archives
/// publicly, so solved history is synced honestly and flagged as partial support.
class HackerRankClient implements PlatformProvider {
  HackerRankClient({
    Dio? dio,
    CircuitBreaker? circuitBreaker,
    String baseUrl = 'https://www.hackerrank.com/rest',
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: AsyncTimeout.networkTimeout,
                receiveTimeout: AsyncTimeout.networkTimeout,
                sendTimeout: AsyncTimeout.networkTimeout,
                headers: const <String, String>{
                  'User-Agent':
                      'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
                  'Accept': 'application/json',
                },
                validateStatus: (status) =>
                    status != null && status >= 200 && status < 500,
              ),
            ),
        _breaker = circuitBreaker ??
            CircuitBreaker(
              serviceName: 'hackerrank_api',
              failureThreshold: 3,
              resetTimeout: const Duration(seconds: 30),
            );

  final Dio _dio;
  final CircuitBreaker _breaker;
  static const _uuid = Uuid();

  Future<Map<String, dynamic>> _getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    return _breaker.execute(() async {
      final sw = Stopwatch()..start();
      AppLogger.instance.info(
        'hackerrank_api_request',
        operationId: opId,
        feature: 'hackerrank_client',
        message: 'Calling $path',
      );
      final response = await _dio
          .get<dynamic>(
            path,
            queryParameters: queryParameters,
          )
          .timeout(AsyncTimeout.networkTimeout);

      sw.stop();
      final status = response.statusCode ?? 0;
      if (status == 404) {
        throw const FormatException('HackerRank profile not found.');
      }
      if (status == 429) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: 'HackerRank rate limit reached (HTTP 429).',
        );
      }
      if (status >= 400) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: 'HackerRank returned HTTP $status.',
        );
      }

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Unexpected HackerRank JSON payload.');
      }

      AppLogger.instance.info(
        'hackerrank_api_success',
        operationId: opId,
        feature: 'hackerrank_client',
        durationMs: sw.elapsedMilliseconds,
      );
      return data;
    });
  }

  @override
  String get platformId => 'hackerrank';

  @override
  Future<bool> validateUser(String username, {String? operationId}) async {
    final clean = username.trim();
    if (clean.isEmpty) return false;
    try {
      final encoded = Uri.encodeComponent(clean);
      final json = await _getJson(
        '/contests/master/hackers/$encoded/profile',
        operationId: operationId,
      );
      final model = json['model'];
      return model is Map<String, dynamic> &&
          (model['username']?.toString().trim().isNotEmpty ?? false);
    } on FormatException {
      return false;
    }
  }

  @override
  Future<PlatformUserStats> fetchUserStats(
    String username, {
    String? operationId,
  }) async {
    final clean = username.trim();
    final encoded = Uri.encodeComponent(clean);

    final profileJson = await _getJson(
      '/contests/master/hackers/$encoded/profile',
      operationId: operationId,
    );
    final model = profileJson['model'] as Map<String, dynamic>?;
    if (model == null) {
      throw FormatException('HackerRank user "$clean" not found.');
    }

    var badgeSolvedSum = 0;
    var topRankLabel = '';
    final topicCounts = <String, int>{};

    try {
      final badgesJson = await _getJson(
        '/hackers/$encoded/badges',
        operationId: operationId,
      );
      final models = badgesJson['models'] as List<dynamic>? ?? const [];
      var maxStars = 0;
      for (final raw in models) {
        if (raw is! Map<String, dynamic>) continue;
        final badgeName = (raw['badge_name'] ?? '').toString().trim();
        final solved = (raw['solved'] as num?)?.toInt() ?? 0;
        final stars = (raw['stars'] as num?)?.toInt() ?? 0;
        badgeSolvedSum += solved;
        if (badgeName.isNotEmpty && solved > 0) {
          topicCounts[badgeName] = solved;
        }
        if (stars > maxStars) {
          maxStars = stars;
          topRankLabel =
              badgeName.isNotEmpty ? '$stars★ $badgeName' : '$stars★ Badge';
        }
      }
    } catch (_) {
      // Some private HackerRank profiles omit badges while profile itself resolves.
    }

    final level = (model['level'] as num?)?.toInt();
    final resolvedRank = topRankLabel.isNotEmpty
        ? topRankLabel
        : (level != null ? 'Level $level' : null);

    return PlatformUserStats(
      username: (model['username'] as String?)?.trim() ?? clean,
      platform: 'HackerRank',
      totalSolved: badgeSolvedSum,
      easySolved: 0,
      mediumSolved: 0,
      hardSolved: 0,
      currentStreak: 0,
      totalActiveDays: 0,
      topicCounts: topicCounts,
      rating: level,
      rank: resolvedRank,
    );
  }

  @override
  Future<Map<DateTime, int>> fetchSubmissionCalendar(
    String username, {
    String? operationId,
  }) async {
    return <DateTime, int>{};
  }

  @override
  Future<List<PlatformSubmission>> fetchRecentAcceptedSubmissions(
    String username, {
    int limit = 20,
    DateTime? since,
    String? operationId,
  }) async {
    final clean = username.trim();
    if (clean.isEmpty) return const <PlatformSubmission>[];
    final encoded = Uri.encodeComponent(clean);

    try {
      final json = await _getJson(
        '/hackers/$encoded/recent_challenges',
        queryParameters: <String, dynamic>{
          'limit': limit.clamp(1, 50),
        },
        operationId: operationId,
      );
      final models = json['models'] as List<dynamic>? ?? const [];
      return parseRecentChallenges(models, since: since);
    } on FormatException {
      return const <PlatformSubmission>[];
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 403 || status == 404) {
        return const <PlatformSubmission>[];
      }
      rethrow;
    }
  }

  static List<PlatformSubmission> parseRecentChallenges(
    List<dynamic> models, {
    DateTime? since,
  }) {
    final submissions = <PlatformSubmission>[];
    final seen = <String>{};

    for (final raw in models) {
      if (raw is! Map<String, dynamic>) continue;
      final slug = (raw['ch_slug'] ?? raw['slug'] ?? '').toString().trim();
      final name = (raw['name'] ?? '').toString().trim();
      if (slug.isEmpty && name.isEmpty) continue;
      final key = (slug.isNotEmpty ? slug : name).toLowerCase();
      if (!seen.add(key)) continue;

      final createdRaw = raw['created_at']?.toString();
      final parsedAt =
          createdRaw != null ? DateTime.tryParse(createdRaw) : null;
      if (parsedAt == null) continue;
      if (since != null && !parsedAt.isAfter(since)) continue;

      final rawUrl = (raw['url'] ?? '').toString().trim();
      final resolvedUrl = rawUrl.startsWith('http')
          ? rawUrl
          : 'https://www.hackerrank.com${rawUrl.startsWith('/') ? rawUrl : '/challenges/$slug'}';

      submissions.add(
        PlatformSubmission(
          id: 'hr_$key',
          platform: 'HackerRank',
          problemTitle: name.isNotEmpty ? name : slug,
          problemSlug: slug.isNotEmpty ? slug : key,
          problemNumber: slug.isNotEmpty ? slug : null,
          difficulty: 'Medium',
          solvedAt: parsedAt,
          problemUrl: resolvedUrl,
        ),
      );
    }

    return submissions;
  }

  @override
  Future<PlatformProblemDetail?> fetchProblemDetail(
    String problemSlugOrId, {
    String? operationId,
  }) async {
    return null;
  }
}
