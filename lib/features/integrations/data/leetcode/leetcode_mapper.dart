import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Maps raw LeetCode GraphQL JSON responses to typed domain entities and Drift companions.
class LeetCodeMapper {
  const LeetCodeMapper._();
  static const _uuid = Uuid();

  /// Parses user profile stats into [PlatformUserStats].
  static PlatformUserStats parseUserStats(
    Map<String, dynamic> json,
    String fallbackUsername,
  ) {
    final matchedUser = json['matchedUser'] as Map<String, dynamic>?;
    if (matchedUser == null) {
      throw const FormatException('User not found on LeetCode');
    }

    final username = matchedUser['username'] as String? ?? fallbackUsername;
    final submitStats =
        matchedUser['submitStatsGlobal'] as Map<String, dynamic>?;
    final acList =
        submitStats?['acSubmissionNum'] as List<dynamic>? ?? <dynamic>[];

    var totalSolved = 0;
    var easySolved = 0;
    var mediumSolved = 0;
    var hardSolved = 0;

    for (final item in acList) {
      if (item is Map<String, dynamic>) {
        final diff = item['difficulty'] as String? ?? '';
        final count = (item['count'] as num?)?.toInt() ?? 0;
        if (diff.toLowerCase() == 'all') totalSolved = count;
        if (diff.toLowerCase() == 'easy') easySolved = count;
        if (diff.toLowerCase() == 'medium') mediumSolved = count;
        if (diff.toLowerCase() == 'hard') hardSolved = count;
      }
    }

    final calendar = matchedUser['userCalendar'] as Map<String, dynamic>?;
    final currentStreak = (calendar?['streak'] as num?)?.toInt() ?? 0;
    final totalActiveDays =
        (calendar?['totalActiveDays'] as num?)?.toInt() ?? 0;

    final topicCounts = <String, int>{};
    final tagProblemCounts =
        matchedUser['tagProblemCounts'] as Map<String, dynamic>?;
    if (tagProblemCounts != null) {
      for (final category in ['fundamental', 'intermediate', 'advanced']) {
        final tags =
            tagProblemCounts[category] as List<dynamic>? ?? <dynamic>[];
        for (final tag in tags) {
          if (tag is Map<String, dynamic>) {
            final name = tag['tagName'] as String?;
            final count = (tag['problemsSolved'] as num?)?.toInt() ?? 0;
            if (name != null && name.isNotEmpty) {
              topicCounts[name] = count;
            }
          }
        }
      }
    }

    return PlatformUserStats(
      username: username,
      platform: 'LeetCode',
      totalSolved: totalSolved,
      easySolved: easySolved,
      mediumSolved: mediumSolved,
      hardSolved: hardSolved,
      currentStreak: currentStreak,
      totalActiveDays: totalActiveDays,
      topicCounts: topicCounts,
    );
  }

  /// Parses LeetCode's submissionCalendar (JSON string of timestamp -> count).
  static Map<DateTime, int> parseSubmissionCalendar(Map<String, dynamic> json) {
    final matchedUser = json['matchedUser'] as Map<String, dynamic>?;
    final calendar = matchedUser?['userCalendar'] as Map<String, dynamic>?;
    final rawCalendar = calendar?['submissionCalendar'] as String?;

    if (rawCalendar == null || rawCalendar.isEmpty) {
      return <DateTime, int>{};
    }

    try {
      final decoded = jsonDecode(rawCalendar) as Map<String, dynamic>;
      final result = <DateTime, int>{};
      for (final entry in decoded.entries) {
        final timestampSeconds = int.tryParse(entry.key);
        final count = (entry.value as num?)?.toInt() ?? 0;
        if (timestampSeconds != null && count > 0) {
          final dt = DateTime.fromMillisecondsSinceEpoch(
            timestampSeconds * 1000,
            isUtc: true,
          ).toLocal();
          final calendarDay = DateTime(dt.year, dt.month, dt.day);
          result[calendarDay] = (result[calendarDay] ?? 0) + count;
        }
      }
      return result;
    } catch (_) {
      return <DateTime, int>{};
    }
  }

  /// Parses recent accepted submissions list into [PlatformSubmission] list.
  static List<PlatformSubmission> parseRecentAcList(
    Map<String, dynamic> json, {
    DateTime? since,
  }) {
    final list =
        json['recentAcSubmissionList'] as List<dynamic>? ?? <dynamic>[];
    final submissions = <PlatformSubmission>[];

    for (final item in list) {
      if (item is Map<String, dynamic>) {
        final id = item['id']?.toString() ?? '';
        final title = item['title'] as String? ?? '';
        final titleSlug = item['titleSlug'] as String? ?? '';
        final rawTs = item['timestamp'];
        final tsSeconds = rawTs is num
            ? rawTs.toInt()
            : int.tryParse(rawTs?.toString() ?? '') ?? 0;
        final solvedAt = DateTime.fromMillisecondsSinceEpoch(
          tsSeconds * 1000,
          isUtc: true,
        );

        if (since != null && solvedAt.isBefore(since)) {
          continue;
        }

        submissions.add(
          PlatformSubmission(
            id: id,
            platform: 'LeetCode',
            problemTitle: title,
            problemSlug: titleSlug,
            difficulty: 'Medium', // Default until problem details enrich it
            solvedAt: solvedAt,
            problemUrl: 'https://leetcode.com/problems/$titleSlug/',
          ),
        );
      }
    }

    return submissions;
  }

  /// Parses question detail into [PlatformProblemDetail].
  static PlatformProblemDetail? parseProblemDetail(Map<String, dynamic> json) {
    final q = json['question'] as Map<String, dynamic>?;
    if (q == null) return null;

    final tags = <String>[];
    final tagList = q['topicTags'] as List<dynamic>? ?? <dynamic>[];
    for (final t in tagList) {
      if (t is Map<String, dynamic> && t['name'] != null) {
        tags.add(t['name'] as String);
      }
    }

    return PlatformProblemDetail(
      platform: 'LeetCode',
      problemNumber: q['questionFrontendId']?.toString() ?? '',
      title: q['title'] as String? ?? '',
      titleSlug: q['titleSlug'] as String? ?? '',
      difficulty: q['difficulty'] as String? ?? 'Medium',
      statementHtml: q['content'] as String? ?? '',
      tags: tags,
      problemUrl: 'https://leetcode.com/problems/${q['titleSlug']}/',
    );
  }

  /// Converts a [PlatformSubmission] into an [ActivitiesCompanion] for Drift insertion.
  static ActivitiesCompanion toActivityCompanion(
    PlatformSubmission sub, {
    PlatformProblemDetail? detail,
  }) {
    final completionDate = DateTime(
      sub.solvedAt.toLocal().year,
      sub.solvedAt.toLocal().month,
      sub.solvedAt.toLocal().day,
    );

    final difficulty = detail?.difficulty ?? sub.difficulty;
    final problemNumber = detail?.problemNumber ?? sub.problemNumber;
    final tags = detail != null && detail.tags.isNotEmpty
        ? jsonEncode(detail.tags)
        : (sub.tags.isNotEmpty ? jsonEncode(sub.tags) : null);
    final primaryTopic = detail != null && detail.tags.isNotEmpty
        ? detail.tags.first
        : (sub.tags.isNotEmpty ? sub.tags.first : 'General');

    return ActivitiesCompanion.insert(
      id: _uuid.v4(),
      title: sub.problemTitle,
      platform: 'LeetCode',
      topic: primaryTopic,
      difficulty: difficulty,
      completionDate: completionDate,
      problemUrl: Value(sub.problemUrl),
      source: const Value('leetcode'),
      externalId: Value(sub.id),
      problemNumber: Value(problemNumber),
      slug: Value(sub.problemSlug),
      solvedAt: Value(sub.solvedAt),
      language: Value(sub.language),
      runtimeMs: Value(sub.runtimeMs),
      runtimePercentile: Value(sub.runtimePercentile),
      memoryBytes: Value(sub.memoryBytes),
      memoryPercentile: Value(sub.memoryPercentile),
      tags: Value(tags),
      solutionCode: Value(sub.solutionCode),
      githubSyncState: sub.solutionCode != null
          ? const Value('pending')
          : const Value('no_code'),
    );
  }
}
