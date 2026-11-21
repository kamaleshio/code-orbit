import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/study_workspace/data/study_workspace_repository.dart';
import 'package:codeorbit/features/study_workspace/domain/sketch_model.dart';
import 'package:codeorbit/features/study_workspace/presentation/controllers/study_workspace_controller.dart';
import 'package:codeorbit/features/study_workspace/presentation/study_workspace_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeStudyWorkspaceRepository extends StudyWorkspaceRepository {
  FakeStudyWorkspaceRepository({required super.db});

  @override
  Future<String> getProblemNote(String problemId) async =>
      'Hash table memo notes';

  @override
  Future<void> saveProblemNote({
    required String problemId,
    required String platform,
    required String slug,
    required String notes,
  }) async {}

  @override
  Future<List<SketchEntry>> getSketches(String problemSlug) async => [
        SketchEntry(
          id: 's-1',
          problemSlug: problemSlug,
          name: 'sketch.svg',
          sortOrder: 0,
          strokeDataJson: '[]',
          svgData: '',
          updatedAt: DateTime.now(),
        ),
      ];

  @override
  Future<SketchEntry> createSketch({
    required String problemSlug,
    String? name,
    int? sortOrder,
  }) async =>
      SketchEntry(
        id: 's-new',
        problemSlug: problemSlug,
        name: name ?? 'sketch.svg',
        sortOrder: sortOrder ?? 0,
        strokeDataJson: '[]',
        svgData: '',
        updatedAt: DateTime.now(),
      );

  @override
  Future<void> saveSketch({
    required String id,
    required String problemSlug,
    required String name,
    required int sortOrder,
    required SketchCanvasModel canvasModel,
  }) async {}

  @override
  Future<void> renameSketch(String id, String newName) async {}

  @override
  Future<void> deleteSketch(String id) async {}

  @override
  Future<String> getTopicNote(String topic) async => '# Array Patterns';

  @override
  Future<void> saveTopicNote(String topic, String markdown) async {}

  @override
  Future<List<UserTemplateEntry>> getTemplatesForTopic(
    String topic, {
    String? language,
  }) async =>
      [];

  @override
  Future<List<ActivityEntry>> getSolvedProblemsForTopic(String topic) async =>
      [];

  @override
  Stream<String> watchProblemNote(String problemId) =>
      Stream.value('Hash table memo notes');

  @override
  Stream<List<SketchEntry>> watchSketches(String problemSlug) => Stream.value([
        SketchEntry(
          id: 's-1',
          problemSlug: problemSlug,
          name: 'sketch.svg',
          sortOrder: 0,
          strokeDataJson: '[]',
          svgData: '',
          updatedAt: DateTime.now(),
        ),
      ]);

  @override
  Stream<String> watchTopicNote(String topic) =>
      Stream.value('# $topic Patterns');

  @override
  Stream<List<ActivityEntry>> watchSolvedProblemsForTopic(String topic) =>
      Stream.value([]);

  @override
  Stream<List<UserTemplateEntry>> watchTemplatesForTopic(
    String topic, {
    String? language,
  }) =>
      Stream.value([]);
}

void main() {
  late AppDatabase db;
  late FakeStudyWorkspaceRepository fakeRepo;

  final testActivity = ActivityEntry(
    id: 'test-act-1',
    title: 'Two Sum',
    difficulty: 'Easy',
    platform: 'LeetCode',
    problemNumber: '1',
    problemUrl: 'https://leetcode.com/problems/two-sum/',
    completionDate: DateTime.utc(2026, 11, 20),
    topic: 'Array',
    tags: 'Array, Hash Table',
    notes: 'Given an array of integers nums and an integer target...',
    solutionCode: 'class Solution: pass',
    timeSpentMinutes: null,
    slug: 'two-sum',
    solvedAt: null,
    language: 'Python3',
    runtimeMs: 4,
    runtimePercentile: 95.5,
    memoryBytes: 10485760,
    memoryPercentile: 88.2,
    externalId: null,
    githubSyncState: 'pending',
    githubCommitSha: null,
    lastPushedContentHash: null,
    createdAt: DateTime.utc(2026, 11, 20),
    source: 'leetcode',
    githubPath: null,
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    fakeRepo = FakeStudyWorkspaceRepository(db: db);
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
      'StudyWorkspaceScreen renders 3 tabs: Problem, Scratchpad, and Topics',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          studyWorkspaceRepositoryProvider.overrideWithValue(fakeRepo),
          activeTopicStateProvider.overrideWith((ref) => 'Array'),
          activityByIdProvider('test-act-1').overrideWith(
            (ref) async => testActivity,
          ),
          problemNoteStreamProvider('test-act-1').overrideWith(
            (ref) => Stream.value('Hash table memo notes'),
          ),
          sketchesStreamProvider('two-sum').overrideWith(
            (ref) => Stream.value([
              SketchEntry(
                id: 's-1',
                problemSlug: 'two-sum',
                name: 'sketch.svg',
                sortOrder: 0,
                strokeDataJson: '[]',
                svgData: '',
                updatedAt: DateTime.now(),
              ),
            ]),
          ),
          topicNoteStreamProvider('Array').overrideWith(
            (ref) => Stream.value('# Array Patterns'),
          ),
          topicSolvedProblemsStreamProvider('Array').overrideWith(
            (ref) => Stream.value([testActivity]),
          ),
          topicTemplatesStreamProvider(
            const TopicTemplateQuery(topic: 'Array'),
          ).overrideWith(
            (ref) => Stream.value([]),
          ),
        ],
        child: const MaterialApp(
          home: StudyWorkspaceScreen(activityId: 'test-act-1'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Problem tab is visible
    expect(find.text('Problem Statement'), findsOneWidget);
    expect(find.text('1. Two Sum'), findsWidgets);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('LeetCode'), findsOneWidget);

    // Switch to Scratchpad tab
    await tester.tap(find.text('Scratchpad'));
    await tester.pumpAndSettle();

    expect(find.text('Problem Notes (memo.txt)'), findsOneWidget);
    expect(find.text('sketch.svg'), findsOneWidget);

    // Switch to Topics tab
    await tester.tap(find.text('Topics'));
    await tester.pumpAndSettle();

    expect(find.text('Topic Study Notes (README.md)'), findsOneWidget);
    expect(find.text('Algorithmic Templates'), findsOneWidget);
  });
}
