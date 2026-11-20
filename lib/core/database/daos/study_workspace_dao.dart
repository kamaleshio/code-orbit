import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/tables/topic_notes_table.dart';
import 'package:codeorbit/core/database/tables/user_templates_table.dart';
import 'package:drift/drift.dart';

part 'study_workspace_dao.g.dart';

@DriftAccessor(tables: [TopicNotes, UserTemplates])
class StudyWorkspaceDao extends DatabaseAccessor<AppDatabase>
    with _$StudyWorkspaceDaoMixin {
  StudyWorkspaceDao(super.db);

  // Topic Notes
  Future<TopicNoteEntry?> getTopicNote(String topic) {
    return (select(topicNotes)..where((t) => t.topic.equals(topic)))
        .getSingleOrNull();
  }

  Stream<TopicNoteEntry?> watchTopicNote(String topic) {
    return (select(topicNotes)..where((t) => t.topic.equals(topic)))
        .watchSingleOrNull();
  }

  Future<void> upsertTopicNote(String topic, String markdown) {
    return into(topicNotes).insertOnConflictUpdate(
      TopicNotesCompanion(
        topic: Value(topic),
        contentMarkdown: Value(markdown),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // Templates
  Future<List<UserTemplateEntry>> getTemplatesForTopic(
    String topic, {
    String? language,
  }) {
    final query = select(userTemplates)..where((t) => t.topic.equals(topic));
    if (language != null) {
      query.where((t) => t.language.equals(language));
    }
    return query.get();
  }

  Stream<List<UserTemplateEntry>> watchTemplatesForTopic(
    String topic, {
    String? language,
  }) {
    final query = select(userTemplates)..where((t) => t.topic.equals(topic));
    if (language != null) {
      query.where((t) => t.language.equals(language));
    }
    return query.watch();
  }

  Future<void> upsertTemplate(UserTemplatesCompanion template) {
    return into(userTemplates).insertOnConflictUpdate(template);
  }

  Future<int> deleteTemplate(String id) {
    return (delete(userTemplates)..where((t) => t.id.equals(id))).go();
  }
}
