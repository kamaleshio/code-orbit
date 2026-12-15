import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/path_builder.dart';
import 'package:codeorbit/features/study_workspace/domain/default_templates.dart';
import 'package:codeorbit/features/study_workspace/domain/sketch_model.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

class StudyWorkspaceRepository {
  StudyWorkspaceRepository({
    required AppDatabase db,
  }) : _db = db;

  final AppDatabase _db;
  static const _uuid = Uuid();

  // ---------------------------------------------------------
  // 1. Problem Notes (memo.txt)
  // ---------------------------------------------------------
  Future<String> getProblemNote(String problemId) async {
    final entry = await _db.scratchpadDao.getNote(problemId);
    return entry?.notes ?? '';
  }

  Stream<String> watchProblemNote(String problemId) {
    return _db.scratchpadDao
        .watchNote(problemId)
        .map((entry) => entry?.notes ?? '');
  }

  Future<void> saveProblemNote({
    required String problemId,
    required String platform,
    required String slug,
    required String notes,
  }) async {
    await _db.scratchpadDao.upsertNote(
      problemId: problemId,
      platform: platform,
      slug: slug,
      notes: notes,
    );
  }

  // ---------------------------------------------------------
  // 2. Sketches (sketch.svg, sketch-2.svg)
  // ---------------------------------------------------------
  Future<List<SketchEntry>> getSketches(String problemSlug) {
    return _db.scratchpadDao.getSketchesForProblem(problemSlug);
  }

  Stream<List<SketchEntry>> watchSketches(String problemSlug) {
    return _db.scratchpadDao.watchSketchesForProblem(problemSlug);
  }

  Future<SketchEntry> createSketch({
    required String problemSlug,
    String? name,
    int? sortOrder,
  }) async {
    final existing = await getSketches(problemSlug);
    final count = existing.length;
    final rawName =
        name ?? (count == 0 ? 'sketch.svg' : 'sketch-${count + 1}.svg');
    final sketchName = GitHubPathBuilder.assertValidSketchFilename(
      rawName,
      extraReservedLowerNames: existing.map((s) => s.name),
    );
    final id = _uuid.v4();

    final entry = SketchesCompanion(
      id: Value(id),
      problemSlug: Value(problemSlug),
      name: Value(sketchName),
      sortOrder: Value(sortOrder ?? count),
      strokeDataJson: const Value('[]'),
      svgData: const Value(''),
      updatedAt: Value(DateTime.now()),
    );

    await _db.scratchpadDao.upsertSketch(entry);
    return (await _db.scratchpadDao.getSketchesForProblem(problemSlug))
        .firstWhere((s) => s.id == id);
  }

  Future<void> saveSketch({
    required String id,
    required String problemSlug,
    required String name,
    required int sortOrder,
    required SketchCanvasModel canvasModel,
  }) async {
    final existing = await getSketches(problemSlug);
    final safeName = GitHubPathBuilder.assertValidSketchFilename(
      name,
      extraReservedLowerNames:
          existing.where((s) => s.id != id).map((s) => s.name),
    );
    final json = canvasModel.toJsonString();
    final svg = canvasModel.toSvg();

    await _db.scratchpadDao.upsertSketch(
      SketchesCompanion(
        id: Value(id),
        problemSlug: Value(problemSlug),
        name: Value(safeName),
        sortOrder: Value(sortOrder),
        strokeDataJson: Value(json),
        svgData: Value(svg),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> renameSketch(String id, String newName) async {
    final existing = await (_db.select(_db.sketches)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) return;

    final siblings = await getSketches(existing.problemSlug);
    final safeName = GitHubPathBuilder.assertValidSketchFilename(
      newName,
      extraReservedLowerNames:
          siblings.where((s) => s.id != id).map((s) => s.name),
    );

    await _db.scratchpadDao.upsertSketch(
      SketchesCompanion(
        id: Value(id),
        problemSlug: Value(existing.problemSlug),
        name: Value(safeName),
        sortOrder: Value(existing.sortOrder),
        strokeDataJson: Value(existing.strokeDataJson),
        svgData: Value(existing.svgData),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteSketch(String id) async {
    await _db.scratchpadDao.deleteSketch(id);
  }

  // ---------------------------------------------------------
  // 3. Topics & Study Notes
  // ---------------------------------------------------------
  Future<String> getTopicNote(String topic) async {
    final entry = await _db.studyWorkspaceDao.getTopicNote(topic);
    return entry?.contentMarkdown ?? '';
  }

  Stream<String> watchTopicNote(String topic) {
    return _db.studyWorkspaceDao
        .watchTopicNote(topic)
        .map((entry) => entry?.contentMarkdown ?? '');
  }

  Future<void> saveTopicNote(String topic, String markdown) {
    return _db.studyWorkspaceDao.upsertTopicNote(topic, markdown);
  }

  /// Finds all activities tagged with this topic.
  Future<List<ActivityEntry>> getSolvedProblemsForTopic(String topic) {
    return (_db.select(_db.activities)
          ..where((t) => t.tags.like('%$topic%'))
          ..orderBy([(t) => OrderingTerm.desc(t.completionDate)]))
        .get();
  }

  Stream<List<ActivityEntry>> watchSolvedProblemsForTopic(String topic) {
    return (_db.select(_db.activities)
          ..where((t) => t.tags.like('%$topic%'))
          ..orderBy([(t) => OrderingTerm.desc(t.completionDate)]))
        .watch();
  }

  // ---------------------------------------------------------
  // 4. Code Templates
  // ---------------------------------------------------------
  Future<void> seedDefaultTemplatesIfEmpty() async {
    if (!kDebugMode) return;

    final count = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM user_templates WHERE is_default = 1',
        )
        .map((row) => row.read<int>('c'))
        .getSingle();

    if (count > 0) return; // Already seeded

    for (final def in DefaultTemplatesRegistry.templates) {
      await _db.studyWorkspaceDao.upsertTemplate(
        UserTemplatesCompanion(
          id: Value(_uuid.v4()),
          topic: Value(def.topic),
          language: Value(def.language),
          templateName: Value(def.templateName),
          code: Value(def.code),
          isDefault: const Value(true),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  }

  Future<List<UserTemplateEntry>> getTemplatesForTopic(
    String topic, {
    String? language,
  }) async {
    await seedDefaultTemplatesIfEmpty();
    return _db.studyWorkspaceDao
        .getTemplatesForTopic(topic, language: language);
  }

  Stream<List<UserTemplateEntry>> watchTemplatesForTopic(
    String topic, {
    String? language,
  }) {
    return _db.studyWorkspaceDao
        .watchTemplatesForTopic(topic, language: language);
  }

  Future<void> saveTemplate({
    String? id,
    required String topic,
    required String language,
    required String templateName,
    required String code,
  }) async {
    final templateId = id ?? _uuid.v4();
    await _db.studyWorkspaceDao.upsertTemplate(
      UserTemplatesCompanion(
        id: Value(templateId),
        topic: Value(topic),
        language: Value(language),
        templateName: Value(templateName),
        code: Value(code),
        isDefault: const Value(false), // User created/modified copy
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteTemplate(String id) async {
    // Only delete if it's NOT a default template
    final entry = await (_db.select(_db.userTemplates)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    if (entry != null && !entry.isDefault) {
      await _db.studyWorkspaceDao.deleteTemplate(id);
    }
  }
}
