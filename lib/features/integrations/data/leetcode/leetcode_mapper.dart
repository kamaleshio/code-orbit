import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_queries.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Live LeetCode total question counts by difficulty (`allQuestionsCount`).
class LeetCodeQuestionTotals {
  const LeetCodeQuestionTotals({
    required this.total,
    required this.easy,
    required this.medium,
    required this.hard,
    this.fetchedAt,
  });

  final int total;
  final int easy;
  final int medium;
  final int hard;
  final DateTime? fetchedAt;

  Map<String, dynamic> toJson() => {
        'total': total,
        'easy': easy,
        'medium': medium,
        'hard': hard,
        if (fetchedAt != null) 'fetchedAtMs': fetchedAt!.millisecondsSinceEpoch,
      };

  static LeetCodeQuestionTotals? fromJson(Map<String, dynamic> json) {
    final total = (json['total'] as num?)?.toInt();
    final easy = (json['easy'] as num?)?.toInt();
    final medium = (json['medium'] as num?)?.toInt();
    final hard = (json['hard'] as num?)?.toInt();
    if (total == null || easy == null || medium == null || hard == null) {
      return null;
    }
    final ms = (json['fetchedAtMs'] as num?)?.toInt();
    return LeetCodeQuestionTotals(
      total: total,
      easy: easy,
      medium: medium,
      hard: hard,
      fetchedAt: ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null,
    );
  }
}

/// Live LeetCode progress metrics (`userProfileUserQuestionProgressV2`).
class LeetCodeUserProgress {
  const LeetCodeUserProgress({
    required this.acceptedEasy,
    required this.acceptedMedium,
    required this.acceptedHard,
    required this.attemptingTotal,
    this.easyBeatsPercent,
    this.mediumBeatsPercent,
    this.hardBeatsPercent,
    this.totalBeatsPercent,
  });

  final int acceptedEasy;
  final int acceptedMedium;
  final int acceptedHard;
  final int attemptingTotal;
  final double? easyBeatsPercent;
  final double? mediumBeatsPercent;
  final double? hardBeatsPercent;
  final double? totalBeatsPercent;
}

/// Maps raw LeetCode GraphQL JSON responses to typed domain entities and Drift companions.
class LeetCodeMapper {
  const LeetCodeMapper._();
  static const _uuid = Uuid();

  static LeetCodeQuestionTotals? parseAllQuestionsCount(
    Map<String, dynamic> json,
  ) {
    final list = json['allQuestionsCount'] as List<dynamic>?;
    if (list == null || list.isEmpty) return null;
    var total = 0;
    var easy = 0;
    var medium = 0;
    var hard = 0;
    for (final item in list) {
      if (item is Map<String, dynamic>) {
        final diff = (item['difficulty'] as String? ?? '').toLowerCase();
        final count = (item['count'] as num?)?.toInt() ?? 0;
        if (diff == 'all') total = count;
        if (diff == 'easy') easy = count;
        if (diff == 'medium') medium = count;
        if (diff == 'hard') hard = count;
      }
    }
    if (total == 0) total = easy + medium + hard;
    if (total <= 0) return null;
    return LeetCodeQuestionTotals(
      total: total,
      easy: easy,
      medium: medium,
      hard: hard,
      fetchedAt: DateTime.now(),
    );
  }

  static LeetCodeUserProgress? parseUserQuestionProgress(
    Map<String, dynamic> json,
  ) {
    final prog =
        json['userProfileUserQuestionProgressV2'] as Map<String, dynamic>?;
    if (prog == null) return null;

    var accEasy = 0;
    var accMed = 0;
    var accHard = 0;
    for (final item in prog['numAcceptedQuestions'] as List<dynamic>? ?? []) {
      if (item is Map<String, dynamic>) {
        final diff = (item['difficulty'] as String? ?? '').toUpperCase();
        final count = (item['count'] as num?)?.toInt() ?? 0;
        if (diff == 'EASY') accEasy = count;
        if (diff == 'MEDIUM') accMed = count;
        if (diff == 'HARD') accHard = count;
      }
    }

    var attempting = 0;
    for (final item in prog['numFailedQuestions'] as List<dynamic>? ?? []) {
      if (item is Map<String, dynamic>) {
        attempting += (item['count'] as num?)?.toInt() ?? 0;
      }
    }

    double? easyBeats;
    double? medBeats;
    double? hardBeats;
    for (final item
        in prog['userSessionBeatsPercentage'] as List<dynamic>? ?? []) {
      if (item is Map<String, dynamic>) {
        final diff = (item['difficulty'] as String? ?? '').toUpperCase();
        final pct = (item['percentage'] as num?)?.toDouble();
        if (diff == 'EASY') easyBeats = pct;
        if (diff == 'MEDIUM') medBeats = pct;
        if (diff == 'HARD') hardBeats = pct;
      }
    }

    final totalBeats =
        (prog['totalQuestionBeatsPercentage'] as num?)?.toDouble();

    return LeetCodeUserProgress(
      acceptedEasy: accEasy,
      acceptedMedium: accMed,
      acceptedHard: accHard,
      attemptingTotal: attempting,
      easyBeatsPercent: easyBeats,
      mediumBeatsPercent: medBeats,
      hardBeatsPercent: hardBeats,
      totalBeatsPercent: totalBeats,
    );
  }

  static String? parseUserAvatarUrl(Map<String, dynamic> json) {
    final matchedUser = json['matchedUser'] as Map<String, dynamic>?;
    final profile = matchedUser?['profile'] as Map<String, dynamic>?;
    final url = profile?['userAvatar'] as String?;
    return (url != null && url.trim().isNotEmpty) ? url.trim() : null;
  }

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
        final solvedAt = tsSeconds > 0
            ? DateTime.fromMillisecondsSinceEpoch(
                tsSeconds * 1000,
                isUtc: true,
              )
            : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

        if (since != null &&
            solvedAt.millisecondsSinceEpoch > 0 &&
            solvedAt.isBefore(since)) {
          continue;
        }

        submissions.add(
          PlatformSubmission(
            id: id,
            platform: 'LeetCode',
            problemTitle: title,
            problemSlug: titleSlug,
            difficulty: '', // Enriched via question detail GraphQL lookup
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
    DateTime? firstAcceptedAt,
    DateTime? latestAcceptedAt,
  }) {
    final firstAt = firstAcceptedAt ?? sub.solvedAt;
    final latestAt = latestAcceptedAt ?? sub.solvedAt;
    final hasKnownDate = latestAt.millisecondsSinceEpoch > 86400000;
    final hasKnownFirst = firstAt.millisecondsSinceEpoch > 86400000;
    final firstLocal = (hasKnownFirst ? firstAt : latestAt).toLocal();
    final completionDate = hasKnownDate
        ? DateTime(firstLocal.year, firstLocal.month, firstLocal.day)
        : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

    final rawDiff = detail?.difficulty ?? sub.difficulty;
    final difficulty = rawDiff.trim().isNotEmpty ? rawDiff : 'Unknown';
    final problemNumber = detail?.problemNumber ?? sub.problemNumber;
    final tags = detail != null && detail.tags.isNotEmpty
        ? jsonEncode(detail.tags)
        : (sub.tags.isNotEmpty ? jsonEncode(sub.tags) : null);
    final primaryTopic = detail != null && detail.tags.isNotEmpty
        ? detail.tags.first
        : (sub.tags.isNotEmpty ? sub.tags.first : 'General');

    return ActivitiesCompanion.insert(
      id: _uuid.v4(),
      title: (detail?.title.isNotEmpty ?? false)
          ? detail!.title
          : sub.problemTitle,
      platform: 'LeetCode',
      topic: primaryTopic,
      difficulty: difficulty,
      completionDate: completionDate,
      problemUrl: Value(sub.problemUrl),
      source: const Value('synced'),
      externalId: Value(sub.id),
      problemNumber: Value(problemNumber),
      slug: Value(sub.problemSlug),
      solvedAt: hasKnownDate ? Value(latestAt.toLocal()) : const Value(null),
      firstAcceptedAt:
          hasKnownFirst ? Value(firstAt.toLocal()) : const Value(null),
      language: Value(sub.language),
      runtimeMs: Value(sub.runtimeMs),
      runtimePercentile: Value(sub.runtimePercentile),
      memoryBytes: Value(sub.memoryBytes),
      memoryPercentile: Value(sub.memoryPercentile),
      tags: Value(tags),
      notes: (sub.notes != null && sub.notes!.trim().isNotEmpty)
          ? Value(sub.notes!.trim())
          : const Value.absent(),
      solutionCode: Value(sub.solutionCode),
      githubSyncState:
          (sub.solutionCode != null && sub.solutionCode!.trim().isNotEmpty)
              ? const Value('pending')
              : const Value('code_missing'),
    );
  }

  /// Parses authenticated user session status from [LeetCodeQueries.getUserStatus].
  static ({bool isSignedIn, String? username, bool isPremium}) parseUserStatus(
    Map<String, dynamic> json,
  ) {
    final userStatus = json['userStatus'] as Map<String, dynamic>?;
    if (userStatus == null) {
      return (isSignedIn: false, username: null, isPremium: false);
    }
    final isSignedIn = userStatus['isSignedIn'] as bool? ?? false;
    final username = userStatus['username'] as String?;
    final isPremium = userStatus['isPremium'] as bool? ?? false;
    return (
      isSignedIn: isSignedIn,
      username: username,
      isPremium: isPremium,
    );
  }

  /// Parses paginated submission list from [LeetCodeQueries.getSubmissionList].
  /// Only includes submissions with `statusDisplay == 'Accepted'`.
  static ({bool hasNext, String? lastKey, List<PlatformSubmission> submissions})
      parseAuthSubmissions(
    Map<String, dynamic> json, {
    DateTime? since,
  }) {
    final subList = json['submissionList'] as Map<String, dynamic>?;
    if (subList == null) {
      return (
        hasNext: false,
        lastKey: null,
        submissions: <PlatformSubmission>[],
      );
    }

    final hasNext = subList['hasNext'] as bool? ?? false;
    final lastKey = subList['lastKey'] as String?;
    final rawList = subList['submissions'] as List<dynamic>? ?? <dynamic>[];
    final results = <PlatformSubmission>[];

    for (final item in rawList) {
      if (item is Map<String, dynamic>) {
        final status = item['statusDisplay'] as String? ?? '';
        if (status.toLowerCase() != 'accepted') {
          continue; // Enforce Bug-proofing 2: ACCEPTED ONLY
        }

        final id = item['id']?.toString() ?? '';
        final title = item['title'] as String? ?? '';
        final titleSlug = item['titleSlug'] as String? ?? '';
        final lang = item['lang'] as String?;

        final rawTs = item['timestamp'];
        final tsSeconds = rawTs is num
            ? rawTs.toInt()
            : int.tryParse(rawTs?.toString() ?? '') ?? 0;
        final solvedAt = tsSeconds > 0
            ? DateTime.fromMillisecondsSinceEpoch(
                tsSeconds * 1000,
                isUtc: true,
              )
            : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

        if (since != null &&
            solvedAt.millisecondsSinceEpoch > 0 &&
            solvedAt.isBefore(since)) {
          continue;
        }

        // Parse runtime (e.g. "45 ms" or 45)
        int? runtimeMs;
        final rawRuntime = item['runtime'];
        if (rawRuntime is num) {
          runtimeMs = rawRuntime.toInt();
        } else if (rawRuntime is String) {
          final digits = rawRuntime.replaceAll(RegExp('[^0-9]'), '');
          runtimeMs = int.tryParse(digits);
        }

        // Parse memory (e.g. "17.2 MB")
        int? memoryBytes;
        final rawMem = item['memory'];
        if (rawMem is num) {
          memoryBytes = rawMem.toInt();
        } else if (rawMem is String) {
          final match =
              RegExp(r'([\d.]+)\s*MB', caseSensitive: false).firstMatch(rawMem);
          if (match != null) {
            final mb = double.tryParse(match.group(1) ?? '');
            if (mb != null) {
              memoryBytes = (mb * 1024 * 1024).round();
            }
          }
        }

        results.add(
          PlatformSubmission(
            id: id,
            platform: 'LeetCode',
            problemTitle: title,
            problemSlug: titleSlug,
            difficulty: 'Medium',
            solvedAt: solvedAt,
            language: lang,
            runtimeMs: runtimeMs,
            memoryBytes: memoryBytes,
            problemUrl: 'https://leetcode.com/problems/$titleSlug/',
          ),
        );
      }
    }

    return (hasNext: hasNext, lastKey: lastKey, submissions: results);
  }

  /// Parses submission details from [LeetCodeQueries.getSubmissionDetails]
  /// extracting source code, percentiles, runtime, memory, tags, and notes.
  static ({
    String? code,
    String? language,
    int? runtimeMs,
    double? runtimePercentile,
    int? memoryBytes,
    double? memoryPercentile,
    List<String> tags,
    String? notes,
  }) parseSubmissionDetails(Map<String, dynamic> json) {
    final details = json['submissionDetails'] as Map<String, dynamic>?;
    if (details == null) {
      return (
        code: null,
        language: null,
        runtimeMs: null,
        runtimePercentile: null,
        memoryBytes: null,
        memoryPercentile: null,
        tags: <String>[],
        notes: null,
      );
    }

    final code = details['code'] as String?;
    final langObj = details['lang'] as Map<String, dynamic>?;
    final language =
        langObj?['name'] as String? ?? langObj?['verboseName'] as String?;

    int? runtimeMs;
    final rawRt = details['runtime'];
    if (rawRt is num) {
      runtimeMs = rawRt.toInt();
    } else if (rawRt is String) {
      runtimeMs = int.tryParse(rawRt.replaceAll(RegExp('[^0-9]'), ''));
    }

    final runtimePercentile =
        (details['runtimePercentile'] as num?)?.toDouble();

    int? memoryBytes;
    final rawMem = details['memory'];
    if (rawMem is num) {
      memoryBytes = rawMem.toInt();
    }

    final memoryPercentile = (details['memoryPercentile'] as num?)?.toDouble();

    final tags = <String>[];
    final rawTags = details['topicTags'] as List<dynamic>? ?? <dynamic>[];
    for (final t in rawTags) {
      if (t is Map<String, dynamic> && t['name'] != null) {
        tags.add(t['name'] as String);
      }
    }

    final rawNotes = (details['notes'] as String?)?.trim();
    final notes = (rawNotes != null && rawNotes.isNotEmpty) ? rawNotes : null;

    return (
      code: code,
      language: language,
      runtimeMs: runtimeMs,
      runtimePercentile: runtimePercentile,
      memoryBytes: memoryBytes,
      memoryPercentile: memoryPercentile,
      tags: tags,
      notes: notes,
    );
  }
}
