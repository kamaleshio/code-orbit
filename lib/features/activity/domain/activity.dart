import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:codeorbit/core/constants/difficulties.dart';
import 'package:codeorbit/core/constants/platforms.dart';
import 'package:codeorbit/core/constants/topics.dart';
import 'package:codeorbit/core/database/app_database.dart';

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
    );
  }
}
