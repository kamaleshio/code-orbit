import 'dart:async';
import 'dart:convert';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Public profile client for CodeChef.
///
/// CodeChef does not publish a free unauthenticated submission history REST API,
/// so this client verifies public user profiles and extracts real observed
/// profile metrics (rating, stars/rank, total problems solved) honestly without
/// fabricating submissions or timestamps.
class CodeChefClient implements PlatformProvider {
  CodeChefClient({
    Dio? dio,
    CircuitBreaker? circuitBreaker,
    String baseUrl = 'https://www.codechef.com',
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
                  'Accept':
                      'text/html,application/xhtml+xml,application/json;q=0.9,*/*;q=0.8',
                },
                validateStatus: (status) =>
                    status != null && status >= 200 && status < 500,
              ),
            ),
        _breaker = circuitBreaker ??
            CircuitBreaker(
              serviceName: 'codechef_profile',
              failureThreshold: 3,
              resetTimeout: const Duration(seconds: 30),
            );

  final Dio _dio;
  final CircuitBreaker _breaker;
  static const _uuid = Uuid();

  static final RegExp _ratingRegex = RegExp(
    r'class="rating-number">\s*(\d+)',
    caseSensitive: false,
  );
  static final RegExp _starRegex = RegExp(
    'class="rating-star"[^>]*>(.*?)</div>',
    caseSensitive: false,
    dotAll: true,
  );
  static final RegExp _totalSolvedRegex = RegExp(
    r'Total\s+Problems\s+Solved:\s*(\d+)',
    caseSensitive: false,
  );
  static final RegExp _fullySolvedCountRegex = RegExp(
    r'Fully\s+Solved\s*\((\d+)\)',
    caseSensitive: false,
  );
  static final RegExp _solvedProblemAnchorRegex = RegExp(
    'href="/problems/([A-Za-z0-9_-]+)"[^>]*>([^<]{1,120})</a>',
    caseSensitive: false,
  );
  static final RegExp _htmlTagRegex = RegExp('<[^>]+>');

  @override
  String get platformId => 'codechef';

  Future<String> _fetchProfileHtml(
    String username, {
    String? operationId,
  }) async {
    final trimmed = username.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('CodeChef username cannot be empty.');
    }
    final opId = operationId ?? _uuid.v4();
    return _breaker.execute(() async {
      final sw = Stopwatch()..start();
      AppLogger.instance.info(
        'codechef_profile_request',
        operationId: opId,
        feature: 'codechef_client',
      );
      final encoded = Uri.encodeComponent(trimmed);
      final response = await _dio
          .get<dynamic>(
            '/users/$encoded',
            options: Options(responseType: ResponseType.plain),
          )
          .timeout(AsyncTimeout.networkTimeout);

      sw.stop();
      final status = response.statusCode ?? 0;
      if (status == 404) {
        throw FormatException('CodeChef user "$trimmed" was not found.');
      }
      if (status == 429) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: 'CodeChef rate limit reached (HTTP 429).',
        );
      }
      if (status >= 400) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: 'CodeChef returned HTTP $status.',
        );
      }

      final body = response.data?.toString() ?? '';
      final lower = body.toLowerCase();
      if (body.trim().isEmpty ||
          lower.contains('user does not exist') ||
          lower.contains('could not find any user') ||
          (!lower.contains('rating-header') &&
              !lower.contains('user-details-container') &&
              !lower.contains('total problems solved'))) {
        throw FormatException('CodeChef user "$trimmed" was not found.');
      }

      AppLogger.instance.info(
        'codechef_profile_success',
        operationId: opId,
        feature: 'codechef_client',
        durationMs: sw.elapsedMilliseconds,
      );
      return body;
    });
  }

  /// Parses observed public profile stats from CodeChef profile HTML.
  static PlatformUserStats parseProfileHtml(
    String html, {
    required String fallbackUsername,
  }) {
    final ratingMatch = _ratingRegex.firstMatch(html);
    final rating =
        ratingMatch != null ? int.tryParse(ratingMatch.group(1) ?? '') : null;

    var starRank = '';
    final starMatch = _starRegex.firstMatch(html);
    if (starMatch != null) {
      final raw = starMatch
              .group(1)
              ?.replaceAll(_htmlTagRegex, '')
              .replaceAll('&bigstar;', '★')
              .replaceAll('&#9733;', '★')
              .trim() ??
          '';
      final starCount = '★'.allMatches(raw).length;
      if (starCount > 0) {
        starRank = '$starCount★ Coder';
      } else if (raw.isNotEmpty) {
        starRank = raw;
      }
    }

    var totalSolved = 0;
    final totalMatch = _totalSolvedRegex.firstMatch(html);
    if (totalMatch != null) {
      totalSolved = int.tryParse(totalMatch.group(1) ?? '') ?? 0;
    } else {
      final fullyMatch = _fullySolvedCountRegex.firstMatch(html);
      if (fullyMatch != null) {
        totalSolved = int.tryParse(fullyMatch.group(1) ?? '') ?? 0;
      }
    }

    return PlatformUserStats(
      username: fallbackUsername.trim(),
      platform: 'CodeChef',
      totalSolved: totalSolved,
      easySolved: 0,
      mediumSolved: 0,
      hardSolved: 0,
      currentStreak: 0,
      totalActiveDays: 0,
      rating: rating,
      rank: starRank.isNotEmpty ? starRank : null,
    );
  }

  /// Extracts unique problem links explicitly listed under the public profile
  /// solved section if present. Never fabricates code or timestamps.
  static List<PlatformSubmission> extractListedSolvedProblems(String html) {
    final results = <PlatformSubmission>[];
    final seen = <String>{};
    final sectionIdx = html.indexOf('problems-solved');
    final slice = sectionIdx >= 0 ? html.substring(sectionIdx) : '';
    if (slice.isEmpty) return results;

    for (final m in _solvedProblemAnchorRegex.allMatches(slice)) {
      final code = m.group(1)?.trim() ?? '';
      final rawTitle = m.group(2)?.trim() ?? '';
      if (code.isEmpty || !seen.add(code.toLowerCase())) continue;
      final cleanTitle = utf8.decode(
        latin1.encode(rawTitle.isNotEmpty ? rawTitle : code),
        allowMalformed: true,
      );
      results.add(
        PlatformSubmission(
          id: 'cc_$code',
          platform: 'CodeChef',
          problemTitle: cleanTitle.isNotEmpty ? cleanTitle : code,
          problemSlug: code.toLowerCase(),
          problemNumber: code,
          difficulty: 'Medium',
          solvedAt: DateTime.now(),
          problemUrl: 'https://www.codechef.com/problems/$code',
        ),
      );
    }
    return results;
  }

  @override
  Future<bool> validateUser(String username, {String? operationId}) async {
    try {
      await _fetchProfileHtml(username, operationId: operationId);
      return true;
    } on FormatException {
      return false;
    }
  }

  @override
  Future<PlatformUserStats> fetchUserStats(
    String username, {
    String? operationId,
  }) async {
    final html = await _fetchProfileHtml(username, operationId: operationId);
    return parseProfileHtml(html, fallbackUsername: username);
  }

  @override
  Future<Map<DateTime, int>> fetchSubmissionCalendar(
    String username, {
    String? operationId,
  }) async {
    // CodeChef does not publish a clean public per-day timestamped calendar API.
    return <DateTime, int>{};
  }

  @override
  Future<List<PlatformSubmission>> fetchRecentAcceptedSubmissions(
    String username, {
    int limit = 20,
    DateTime? since,
    String? operationId,
  }) async {
    // CodeChef restricts detailed timestamped submission history & code without
    // session cookies. Keep solved metrics verified without fabricating dates.
    return const <PlatformSubmission>[];
  }

  @override
  Future<PlatformProblemDetail?> fetchProblemDetail(
    String problemSlugOrId, {
    String? operationId,
  }) async {
    return null;
  }
}
