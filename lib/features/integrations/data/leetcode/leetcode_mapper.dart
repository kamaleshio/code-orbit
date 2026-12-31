import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Maps normalized [PlatformSubmission] and [PlatformProblemDetail] records
/// into Drift [ActivitiesCompanion] rows without contacting unofficial endpoints.
class LeetCodeMapper {
  const LeetCodeMapper._();
  static const _uuid = Uuid();

  /// Converts a [PlatformSubmission] into an [ActivitiesCompanion] for Drift insertion.
  static ActivitiesCompanion toActivityCompanion(
    PlatformSubmission sub, {
    PlatformProblemDetail? detail,
    DateTime? firstAcceptedAt,
    DateTime? latestAcceptedAt,
    String source = 'synced',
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
      source: Value(source),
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
}
