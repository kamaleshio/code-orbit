import 'package:codeorbit/core/constants/difficulties.dart';
import 'package:codeorbit/core/constants/platforms.dart';
import 'package:codeorbit/core/constants/topics.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'activity.freezed.dart';

@freezed
class Activity with _$Activity {
  const factory Activity({
    required String id,
    required String title,
    required CodingPlatform platform,
    required ProblemTopic topic,
    required ProblemDifficulty difficulty,
    DateTime? completionDate,
    String? problemUrl,
    String? notes,
    int? timeSpentMinutes,
    DateTime? createdAt,
    @Default('manual') String source,
    String? externalId,
    String? problemNumber,
    String? slug,
    DateTime? solvedAt,
    String? language,
    int? runtimeMs,
    double? runtimePercentile,
    int? memoryBytes,
    double? memoryPercentile,
    String? tags,
    String? solutionCode,
    @Default('none') String githubSyncState,
    String? githubPath,
    String? githubCommitSha,
    String? lastPushedContentHash,
  }) = _Activity;

  const Activity._();

  factory Activity.fromEntry(ActivityEntry entry) {
    return Activity(
      id: entry.id,
      title: entry.title,
      platform: CodingPlatform.fromString(entry.platform),
      topic: ProblemTopic.fromString(entry.topic),
      difficulty: ProblemDifficulty.fromString(entry.difficulty),
      completionDate: entry.completionDate,
      problemUrl: entry.problemUrl,
      notes: entry.notes,
      timeSpentMinutes: entry.timeSpentMinutes,
      createdAt: entry.createdAt,
      source: entry.source,
      externalId: entry.externalId,
      problemNumber: entry.problemNumber,
      slug: entry.slug,
      solvedAt: entry.solvedAt,
      language: entry.language,
      runtimeMs: entry.runtimeMs,
      runtimePercentile: entry.runtimePercentile,
      memoryBytes: entry.memoryBytes,
      memoryPercentile: entry.memoryPercentile,
      tags: entry.tags,
      solutionCode: entry.solutionCode,
      githubSyncState: entry.githubSyncState,
      githubPath: entry.githubPath,
      githubCommitSha: entry.githubCommitSha,
      lastPushedContentHash: entry.lastPushedContentHash,
    );
  }
}
