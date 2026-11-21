import 'dart:ui';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/study_workspace/data/study_workspace_repository.dart';
import 'package:codeorbit/features/study_workspace/domain/sketch_model.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late StudyWorkspaceRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = StudyWorkspaceRepository(db: db);
  });

  tearDown(() async {
    await db.close();
  });

  group('StudyWorkspaceRepository Tests', () {
    test('saveProblemNote and getProblemNote persist notes (memo.txt)',
        () async {
      const problemId = 'lc-1';
      final initial = await repo.getProblemNote(problemId);
      expect(initial, '');

      await repo.saveProblemNote(
        problemId: problemId,
        platform: 'LeetCode',
        slug: 'two-sum',
        notes: 'Use a hash map to achieve O(n) time complexity.',
      );

      final retrieved = await repo.getProblemNote(problemId);
      expect(retrieved, 'Use a hash map to achieve O(n) time complexity.');
    });

    test('sketches CRUD manages multi-sketch tabs (sketch.svg, sketch-2.svg)',
        () async {
      const slug = 'two-sum';

      // 1. Create first sketch
      final s1 = await repo.createSketch(problemSlug: slug);
      expect(s1.name, 'sketch.svg');

      // 2. Create second sketch
      final s2 = await repo.createSketch(problemSlug: slug);
      expect(s2.name, 'sketch-2.svg');

      var list = await repo.getSketches(slug);
      expect(list.length, 2);

      // 3. Save drawing strokes to s1
      final canvasModel = SketchCanvasModel();
      canvasModel.addStroke(
        const SketchStroke(
          color: Color(0xFFFFFFFF),
          points: [SketchPoint(dx: 10, dy: 10), SketchPoint(dx: 20, dy: 20)],
        ),
      );
      await repo.saveSketch(
        id: s1.id,
        problemSlug: slug,
        name: s1.name,
        sortOrder: s1.sortOrder,
        canvasModel: canvasModel,
      );

      final updatedList = await repo.getSketches(slug);
      expect(updatedList.first.svgData, contains('<svg'));

      // 4. Rename sketch
      await repo.renameSketch(s2.id, 'hash-table-diagram.svg');
      final renamedList = await repo.getSketches(slug);
      expect(renamedList[1].name, 'hash-table-diagram.svg');

      // 5. Delete sketch
      await repo.deleteSketch(s2.id);
      list = await repo.getSketches(slug);
      expect(list.length, 1);
    });

    test('Topic notes and solved problems querying works accurately', () async {
      const topic = 'Binary Search';

      await repo.saveTopicNote(
        topic,
        '# Binary Search Invariants\nMaintain left <= right boundary.',
      );
      final note = await repo.getTopicNote(topic);
      expect(note, contains('# Binary Search Invariants'));

      // Insert matching activity
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'test-act-1',
          title: 'Binary Search',
          difficulty: 'Easy',
          platform: 'LeetCode',
          topic: 'Binary Search',
          completionDate: DateTime.now(),
          tags: const Value('Binary Search, Array'),
        ),
      );

      final solved = await repo.getSolvedProblemsForTopic(topic);
      expect(solved.length, 1);
      expect(solved.first.title, 'Binary Search');
    });

    test('Templates seeding preserves read-only default templates', () async {
      const topic = 'Binary Search';

      // 1. Seed
      final templates = await repo.getTemplatesForTopic(topic);
      expect(templates, isNotEmpty);
      expect(templates.every((t) => t.isDefault), isTrue);

      final defId = templates.first.id;

      // 2. Cannot delete default template
      await repo.deleteTemplate(defId);
      final afterDelete = await repo.getTemplatesForTopic(topic);
      expect(afterDelete.any((t) => t.id == defId), isTrue);

      // 3. User can save a custom template copy
      await repo.saveTemplate(
        topic: topic,
        language: 'Python3',
        templateName: 'Custom Bisect Left',
        code: 'def bisect_left(): pass',
      );

      final withCustom = await repo.getTemplatesForTopic(topic);
      expect(withCustom.length, templates.length + 1);

      final custom = withCustom.firstWhere((t) => !t.isDefault);
      expect(custom.templateName, 'Custom Bisect Left');

      // 4. Can delete custom template
      await repo.deleteTemplate(custom.id);
      final afterCustomDelete = await repo.getTemplatesForTopic(topic);
      expect(afterCustomDelete.length, templates.length);
    });
  });
}
