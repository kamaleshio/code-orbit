import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/study_workspace/data/study_workspace_repository.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final studyWorkspaceRepositoryProvider =
    Provider<StudyWorkspaceRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return StudyWorkspaceRepository(db: db);
});

/// Watches scratchpad notes (memo.txt) for a given problemId.
final problemNoteStreamProvider =
    StreamProvider.family<String, String>((ref, problemId) {
  final repo = ref.watch(studyWorkspaceRepositoryProvider);
  return repo.watchProblemNote(problemId);
});

/// Watches all sketches (sketch.svg, sketch-2.svg) for a given problemSlug.
final sketchesStreamProvider =
    StreamProvider.family<List<SketchEntry>, String>((ref, problemSlug) {
  final repo = ref.watch(studyWorkspaceRepositoryProvider);
  return repo.watchSketches(problemSlug);
});

/// Active selected topic in the Topics tab.
final activeTopicStateProvider =
    StateProvider<String>((ref) => 'Binary Search');

/// Watches markdown notes for an active topic.
final topicNoteStreamProvider =
    StreamProvider.family<String, String>((ref, topic) {
  final repo = ref.watch(studyWorkspaceRepositoryProvider);
  return repo.watchTopicNote(topic);
});

/// Solved problems matching an active topic.
final topicSolvedProblemsStreamProvider =
    StreamProvider.family<List<ActivityEntry>, String>((ref, topic) {
  final repo = ref.watch(studyWorkspaceRepositoryProvider);
  return repo.watchSolvedProblemsForTopic(topic);
});

/// Reusable code templates for a topic and optional language filter.
@immutable
class TopicTemplateQuery {
  const TopicTemplateQuery({required this.topic, this.language});
  final String topic;
  final String? language;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TopicTemplateQuery &&
          runtimeType == other.runtimeType &&
          topic == other.topic &&
          language == other.language;

  @override
  int get hashCode => topic.hashCode ^ language.hashCode;
}

final topicTemplatesStreamProvider =
    StreamProvider.family<List<UserTemplateEntry>, TopicTemplateQuery>(
        (ref, query) {
  final repo = ref.watch(studyWorkspaceRepositoryProvider);
  return repo.watchTemplatesForTopic(query.topic, language: query.language);
});
