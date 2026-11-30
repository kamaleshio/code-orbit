import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Codeforces difficulty rating thresholds (Step A2):
/// <= 1200 -> Easy, 1201..1900 -> Medium, > 1900 -> Hard.
const int kCodeforcesEasyMaxRating = 1200;
const int kCodeforcesMediumMaxRating = 1900;

/// Maps raw Codeforces REST API JSON responses to typed domain entities and Drift companions.
/// Enforces ACCEPTED ONLY (verdict == 'OK'), deduplicating by problem (`contestId + index`)
/// keeping the first OK submission time, and marks `code_missing` (no source code via API).
class CodeforcesMapper {
  const CodeforcesMapper._();
  static const _uuid = Uuid();

  /// Maps Codeforces numeric rating or problem index to Easy/Medium/Hard difficulty.
  static String mapRatingToDifficulty(int? rating, String? index) {
    if (rating != null) {
      if (rating <= kCodeforcesEasyMaxRating) return 'Easy';
      if (rating <= kCodeforcesMediumMaxRating) return 'Medium';
      return 'Hard';
    }
    if (index != null && index.isNotEmpty) {
      final firstLetter = index[0].toUpperCase();
      if (firstLetter == 'A' || firstLetter == 'B') return 'Easy';
      if (firstLetter == 'C' || firstLetter == 'D') return 'Medium';
      return 'Hard';
    }
    return 'Medium';
  }

  /// Parses user.info response and aggregated submissions into [PlatformUserStats].
  static PlatformUserStats parseUserStats({
    required Map<String, dynamic> infoJson,
    required List<PlatformSubmission> acceptedSubmissions,
    required String fallbackHandle,
  }) {
    final results = infoJson['result'] as List<dynamic>? ?? <dynamic>[];
    if (results.isEmpty) {
      throw const FormatException('User not found on Codeforces');
    }

    final user = results.first as Map<String, dynamic>;
    final handle = user['handle'] as String? ?? fallbackHandle;
    final rating = (user['rating'] as num?)?.toInt();
    final rank = user['rank'] as String?;

    var easyCount = 0;
    var mediumCount = 0;
    var hardCount = 0;
    final topicCounts = <String, int>{};
    final activeDates = <DateTime>{};

    for (final sub in acceptedSubmissions) {
      if (sub.difficulty == 'Easy') easyCount++;
      if (sub.difficulty == 'Medium') mediumCount++;
      if (sub.difficulty == 'Hard') hardCount++;

      for (final tag in sub.tags) {
        topicCounts[tag] = (topicCounts[tag] ?? 0) + 1;
      }

      final date = DateTime(
        sub.solvedAt.toLocal().year,
        sub.solvedAt.toLocal().month,
        sub.solvedAt.toLocal().day,
      );
      activeDates.add(date);
    }

    return PlatformUserStats(
      username: handle,
      platform: 'Codeforces',
      totalSolved: acceptedSubmissions.length,
      easySolved: easyCount,
      mediumSolved: mediumCount,
      hardSolved: hardCount,
      currentStreak: 0, // Computed by app's StreakCalculator from local dates
      totalActiveDays: activeDates.length,
      topicCounts: topicCounts,
      rating: rating,
      rank: rank,
    );
  }

  /// Parses user.status response into accepted [PlatformSubmission] list.
  /// Strictly filters out non-accepted solutions (verdict != 'OK') and
  /// deduplicates by problem (`contestId + index`) keeping the first OK time.
  static List<PlatformSubmission> parseSubmissions(
    Map<String, dynamic> statusJson, {
    DateTime? since,
  }) {
    final status = statusJson['status'] as String?;
    if (status != 'OK') {
      final comment =
          statusJson['comment'] as String? ?? 'Codeforces API error';
      throw FormatException(comment);
    }

    final results = statusJson['result'] as List<dynamic>? ?? <dynamic>[];
    final byProblemKey = <String, PlatformSubmission>{};

    for (final item in results) {
      if (item is Map<String, dynamic>) {
        final verdict = item['verdict'] as String?;
        if (verdict != 'OK') {
          continue;
        }

        final id = item['id']?.toString() ?? '';
        final creationSeconds =
            (item['creationTimeSeconds'] as num?)?.toInt() ?? 0;
        final solvedAt = creationSeconds > 0
            ? DateTime.fromMillisecondsSinceEpoch(
                creationSeconds * 1000,
                isUtc: true,
              )
            : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

        final problem =
            item['problem'] as Map<String, dynamic>? ?? <String, dynamic>{};
        final contestId = problem['contestId']?.toString() ?? '';
        final index = problem['index'] as String? ?? '';
        final name = problem['name'] as String? ?? 'Problem $index';
        final rating = (problem['rating'] as num?)?.toInt();
        final rawTags = problem['tags'] as List<dynamic>? ?? <dynamic>[];
        final tags = rawTags.map((e) => e.toString()).toList();

        final problemCode = '$contestId$index';
        final problemKey = problemCode.isNotEmpty
            ? problemCode.toLowerCase()
            : name.trim().toLowerCase();
        final slug =
            '$contestId$index-${name.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '-')}';
        final difficulty = mapRatingToDifficulty(rating, index);
        final language = item['programmingLanguage'] as String?;
        final timeMs = (item['timeConsumedMillis'] as num?)?.toInt();
        final memoryBytes = (item['memoryConsumedBytes'] as num?)?.toInt();
        final problemUrl = contestId.isNotEmpty && index.isNotEmpty
            ? 'https://codeforces.com/problemset/problem/$contestId/$index'
            : null;

        final candidate = PlatformSubmission(
          id: id,
          platform: 'Codeforces',
          problemTitle: name,
          problemSlug: slug,
          problemNumber: problemCode,
          difficulty: difficulty,
          solvedAt: solvedAt,
          language: language,
          runtimeMs: timeMs,
          memoryBytes: memoryBytes,
          tags: tags,
          problemUrl: problemUrl,
        );

        final existing = byProblemKey[problemKey];
        if (existing == null ||
            (solvedAt.millisecondsSinceEpoch > 0 &&
                (existing.solvedAt.millisecondsSinceEpoch <= 0 ||
                    solvedAt.isBefore(existing.solvedAt)))) {
          byProblemKey[problemKey] = candidate;
        }
      }
    }

    final submissions = byProblemKey.values.where((sub) {
      if (since != null &&
          sub.solvedAt.millisecondsSinceEpoch > 0 &&
          sub.solvedAt.isBefore(since)) {
        return false;
      }
      return true;
    }).toList();

    return submissions;
  }

  /// Converts a [PlatformSubmission] into an [ActivitiesCompanion] for Drift storage.
  static ActivitiesCompanion toActivityCompanion(PlatformSubmission sub) {
    final hasDate = sub.solvedAt.millisecondsSinceEpoch > 86400000;
    final solvedLocal = sub.solvedAt.toLocal();
    final completionDate = hasDate
        ? DateTime(solvedLocal.year, solvedLocal.month, solvedLocal.day)
        : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

    final primaryTopic = sub.tags.isNotEmpty ? sub.tags.first : 'General';

    return ActivitiesCompanion.insert(
      id: _uuid.v4(),
      title: sub.problemTitle,
      platform: 'Codeforces',
      topic: primaryTopic,
      difficulty: sub.difficulty,
      completionDate: completionDate,
      problemUrl: Value(sub.problemUrl),
      source: const Value('synced'),
      externalId: Value(sub.id),
      problemNumber: Value(sub.problemNumber),
      slug: Value(sub.problemSlug),
      solvedAt: hasDate ? Value(solvedLocal) : const Value(null),
      firstAcceptedAt: hasDate ? Value(solvedLocal) : const Value(null),
      language: Value(sub.language),
      runtimeMs: Value(sub.runtimeMs),
      memoryBytes: Value(sub.memoryBytes),
      tags: Value(sub.tags.isNotEmpty ? jsonEncode(sub.tags) : null),
      githubSyncState: const Value('code_missing'),
    );
  }
}
