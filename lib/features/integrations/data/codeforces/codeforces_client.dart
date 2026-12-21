import 'dart:async';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_mapper.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Client for the official Codeforces REST API.
/// Enforces polite pacing (1 request per 2 seconds rate limit per documentation),
/// circuit breaking, and structured operation logging.
class CodeforcesClient implements PlatformProvider {
  CodeforcesClient({
    Dio? dio,
    CircuitBreaker? circuitBreaker,
    String baseUrl = 'https://codeforces.com/api',
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: AsyncTimeout.networkTimeout,
                receiveTimeout: AsyncTimeout.networkTimeout,
                sendTimeout: AsyncTimeout.networkTimeout,
                headers: <String, String>{
                  'User-Agent': 'CodeOrbitApp/1.0 (Coding Habit Tracker)',
                  'Accept': 'application/json',
                },
              ),
            ),
        _breaker = circuitBreaker ??
            CircuitBreaker(
              serviceName: 'codeforces_api',
              failureThreshold: 3,
              resetTimeout: const Duration(seconds: 30),
            );

  final Dio _dio;
  final CircuitBreaker _breaker;
  static const _uuid = Uuid();

  DateTime _lastRequestTime = DateTime.fromMillisecondsSinceEpoch(0);
  static const Duration _minRequestInterval = Duration(milliseconds: 2000);

  @override
  String get platformId => 'codeforces';

  /// Enforces polite pacing to avoid Codeforces rate limit (1 request per 2 seconds).
  Future<void> _enforceRateLimit() async {
    final now = DateTime.now();
    final elapsed = now.difference(_lastRequestTime);
    if (elapsed < _minRequestInterval) {
      final waitDuration = _minRequestInterval - elapsed;
      await Future<void>.delayed(waitDuration);
    }
    _lastRequestTime = DateTime.now();
  }

  Future<Map<String, dynamic>> _get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();

    return _breaker.execute(() async {
      await _enforceRateLimit();

      final sw = Stopwatch()..start();
      AppLogger.instance.info(
        'codeforces_api_request',
        operationId: opId,
        feature: 'codeforces_client',
        message:
            'Calling $endpoint (paramKeys=${queryParameters?.keys.join(',') ?? 'none'})',
      );

      try {
        final response = await _dio
            .get<Map<String, dynamic>>(
              endpoint,
              queryParameters: queryParameters,
            )
            .timeout(AsyncTimeout.networkTimeout);

        sw.stop();
        final body = response.data;
        if (body == null) {
          throw const FormatException('Empty response from Codeforces API');
        }

        final status = body['status'] as String?;
        if (status != 'OK') {
          final comment = body['comment'] as String? ?? 'Codeforces API error';
          throw FormatException(comment);
        }

        AppLogger.instance.info(
          'codeforces_api_success',
          operationId: opId,
          feature: 'codeforces_client',
          durationMs: sw.elapsedMilliseconds,
        );
        return body;
      } on DioException catch (e) {
        sw.stop();
        AppLogger.instance.error(
          'codeforces_network_error',
          operationId: opId,
          feature: 'codeforces_client',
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
      final data = await _get(
        '/user.info',
        queryParameters: <String, dynamic>{'handles': username},
        operationId: operationId,
      );
      final results = data['result'] as List<dynamic>?;
      return results != null && results.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<PlatformUserStats> fetchUserStats(
    String username, {
    String? operationId,
  }) async {
    final infoData = await _get(
      '/user.info',
      queryParameters: <String, dynamic>{'handles': username},
      operationId: operationId,
    );

    // Fetch full submission history for accurate deduplicated problem stats.
    final subs = await fetchRecentAcceptedSubmissions(
      username,
      limit: 5000,
      operationId: operationId,
    );

    return CodeforcesMapper.parseUserStats(
      infoJson: infoData,
      acceptedSubmissions: subs,
      fallbackHandle: username,
    );
  }

  @override
  Future<Map<DateTime, int>> fetchSubmissionCalendar(
    String username, {
    String? operationId,
  }) async {
    final subs = await fetchRecentAcceptedSubmissions(
      username,
      limit: 5000,
      operationId: operationId,
    );

    final calendar = <DateTime, int>{};
    for (final s in subs) {
      if (s.solvedAt.millisecondsSinceEpoch <= 86400000) continue;
      final date = DateTime(
        s.solvedAt.toLocal().year,
        s.solvedAt.toLocal().month,
        s.solvedAt.toLocal().day,
      );
      calendar[date] = (calendar[date] ?? 0) + 1;
    }
    return calendar;
  }

  @override
  Future<List<PlatformSubmission>> fetchRecentAcceptedSubmissions(
    String username, {
    int limit = 1000,
    DateTime? since,
    String? operationId,
  }) async {
    if (limit <= 1000) {
      final data = await _get(
        '/user.status',
        queryParameters: <String, dynamic>{
          'handle': username,
          'from': 1,
          'count': limit,
        },
        operationId: operationId,
      );
      return CodeforcesMapper.parseSubmissions(data, since: since);
    }

    const pageSize = 1000;
    var from = 1;
    final byProblem = <String, PlatformSubmission>{};

    while (from <= limit) {
      final data = await _get(
        '/user.status',
        queryParameters: <String, dynamic>{
          'handle': username,
          'from': from,
          'count': pageSize,
        },
        operationId: operationId,
      );
      final rawList = data['result'] as List<dynamic>? ?? const [];
      final parsed = CodeforcesMapper.parseSubmissions(data, since: since);
      for (final sub in parsed) {
        final key = (sub.problemNumber != null && sub.problemNumber!.isNotEmpty)
            ? sub.problemNumber!.toLowerCase()
            : sub.problemSlug.toLowerCase();
        final prev = byProblem[key];
        if (prev == null || sub.solvedAt.isBefore(prev.solvedAt)) {
          byProblem[key] = sub;
        }
      }
      if (rawList.length < pageSize) {
        break;
      }
      from += pageSize;
    }

    return byProblem.values.toList();
  }

  @override
  Future<PlatformProblemDetail?> fetchProblemDetail(
    String problemSlugOrId, {
    String? operationId,
  }) async {
    // Codeforces does not serve full problem HTML through official API
    return PlatformProblemDetail(
      platform: 'Codeforces',
      problemNumber: problemSlugOrId,
      title: 'Codeforces Problem $problemSlugOrId',
      titleSlug: problemSlugOrId,
      difficulty: 'Medium',
      statementHtml: '<p>Problem statement available on Codeforces.</p>',
      problemUrl: 'https://codeforces.com/problemset/problem/$problemSlugOrId',
    );
  }
}
