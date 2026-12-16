import 'package:freezed_annotation/freezed_annotation.dart';

part 'platform_provider.freezed.dart';

/// Aggregated user statistics from a coding platform.
@freezed
class PlatformUserStats with _$PlatformUserStats {
  const factory PlatformUserStats({
    required String username,
    required String platform,
    required int totalSolved,
    required int easySolved,
    required int mediumSolved,
    required int hardSolved,
    required int currentStreak,
    required int totalActiveDays,
    @Default(<String, int>{}) Map<String, int> topicCounts,
    int? rating,
    String? rank,
  }) = _PlatformUserStats;
}

/// Normalized submission metadata representing an accepted problem solve.
@freezed
class PlatformSubmission with _$PlatformSubmission {
  const factory PlatformSubmission({
    required String id,
    required String platform,
    required String problemTitle,
    required String problemSlug,
    required String difficulty,
    required DateTime solvedAt,
    String? problemNumber,
    String? language,
    int? runtimeMs,
    double? runtimePercentile,
    int? memoryBytes,
    double? memoryPercentile,
    @Default(<String>[]) List<String> tags,
    String? solutionCode,
    String? notes,
    String? problemUrl,
  }) = _PlatformSubmission;
}

/// Detailed problem statement and metadata.
@freezed
class PlatformProblemDetail with _$PlatformProblemDetail {
  const factory PlatformProblemDetail({
    required String platform,
    required String problemNumber,
    required String title,
    required String titleSlug,
    required String difficulty,
    required String statementHtml,
    @Default(<String>[]) List<String> tags,
    String? problemUrl,
  }) = _PlatformProblemDetail;
}

/// Unified provider contract implemented by all platform clients (LeetCode, Codeforces).
abstract class PlatformProvider {
  String get platformId;

  /// Verifies whether the username / handle exists on the platform.
  Future<bool> validateUser(String username, {String? operationId});

  /// Fetches overall solved counts, difficulty breakdown, streak, and tag counts.
  Future<PlatformUserStats> fetchUserStats(
    String username, {
    String? operationId,
  });

  /// Fetches daily submission frequency calendar (local calendar date -> count).
  Future<Map<DateTime, int>> fetchSubmissionCalendar(
    String username, {
    String? operationId,
  });

  /// Fetches accepted submissions incrementally since [since] or up to [limit].
  Future<List<PlatformSubmission>> fetchRecentAcceptedSubmissions(
    String username, {
    int limit = 20,
    DateTime? since,
    String? operationId,
  });

  /// Fetches full problem statement, tags, and description for a specific problem.
  Future<PlatformProblemDetail?> fetchProblemDetail(
    String problemSlugOrId, {
    String? operationId,
  });
}
