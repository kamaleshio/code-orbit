import 'package:codeorbit/core/constants/topics.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/study_workspace/data/study_workspace_repository.dart';
import 'package:codeorbit/features/study_workspace/domain/default_templates.dart';
import 'package:codeorbit/features/study_workspace/domain/topic_concept_glossary.dart';
import 'package:codeorbit/features/study_workspace/presentation/widgets/problem_statement_view.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 10: Topic Concept Glossary & Problem Info Safety', () {
    test('every ProblemTopic and major LeetCode catalog tag maps to glossary',
        () {
      for (final topic in ProblemTopic.values) {
        final entry = TopicConceptGlossary.lookup(topic.displayName);
        expect(entry.isFallback, isFalse,
            reason:
                '${topic.displayName} should have a curated glossary entry');
        expect(entry.definition, isNotEmpty);
        expect(entry.whyItMatters, isNotEmpty);
        expect(entry.typicalUse, isNotEmpty);
      }

      const commonCatalogTags = [
        'Array',
        'Hash Table',
        'Two Pointers',
        'Sliding Window',
        'Dynamic Programming',
        'Binary Search',
        'Monotonic Stack',
        'Topological Sort',
        'Union Find',
        'Trie',
        'Heap (Priority Queue)',
        'Bit Manipulation',
        'Prefix Sum',
        'Divide and Conquer',
        'Backtracking',
        'Complement',
        'Time Complexity',
        'Space Complexity',
      ];
      for (final tag in commonCatalogTags) {
        final entry = TopicConceptGlossary.lookup(tag);
        expect(entry.isFallback, isFalse, reason: '$tag must be curated');
      }
    });

    test(
        'unknown tags fall back gracefully without throwing or inventing claims',
        () {
      final fallback = TopicConceptGlossary.lookup('Exotic Unseen Technique');
      expect(fallback.isFallback, isTrue);
      expect(fallback.term, 'Exotic Unseen Technique');
      expect(fallback.definition, isNotEmpty);
      expect(fallback.whyItMatters, isNotEmpty);
      expect(fallback.typicalUse, isNotEmpty);

      final emptyFallback = TopicConceptGlossary.conceptsForTags(const ['']);
      expect(emptyFallback, isNotEmpty);
    });

    testWidgets(
        'ProblemStatementView never fabricates missing statements and renders Concepts for this topic',
        (tester) async {
      final activity = ActivityEntry(
        id: 'p10-1',
        title: 'Two Sum',
        difficulty: 'Easy',
        platform: 'LeetCode',
        problemNumber: '1',
        problemUrl: 'https://leetcode.com/problems/two-sum/',
        completionDate: DateTime(2026, 12, 1),
        topic: 'Array',
        tags: 'Array, Hash Table',
        notes: null,
        createdAt: DateTime(2026, 12, 1),
        source: 'synced',
        githubSyncState: 'skipped_no_code',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: ProblemStatementView(activity: activity),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('1. Two Sum'), findsOneWidget);
      expect(find.text('Statement not available offline'), findsOneWidget);
      expect(find.text('View Official Problem'), findsOneWidget);
      expect(find.text('Concepts for this topic'), findsOneWidget);
      expect(
        find.textContaining('Contiguous indexed sequence'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Key-value map computing a hash index'),
        findsOneWidget,
      );
      // Never fabricate fake examples
      expect(find.textContaining('Example 1:'), findsNothing);
    });

    test('seedDefaultTemplatesIfEmpty populates templates unconditionally',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = StudyWorkspaceRepository(db: db);

      await repo.seedDefaultTemplatesIfEmpty();
      final seeded = await repo.getTemplatesForTopic('Binary Search');
      expect(seeded, isNotEmpty);
      expect(
        seeded.length,
        DefaultTemplatesRegistry.templates
            .where((t) => t.topic == 'Binary Search')
            .length,
      );
    });
  });
}
