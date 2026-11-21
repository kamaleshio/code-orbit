import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/github_file_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GitHubFileFormatter Phase 5 Tests (Topics & Multi-Sketches)', () {
    test(
        'formatTopicFiles produces topic README, problems.json, templates.json',
        () {
      final activity = ActivityEntry(
        id: 'act-1',
        title: 'Binary Search',
        difficulty: 'Easy',
        platform: 'LeetCode',
        problemNumber: '704',
        problemUrl: 'https://leetcode.com/problems/binary-search/',
        completionDate: DateTime.utc(2026, 11, 20),
        topic: 'Binary Search',
        tags: 'Binary Search, Array',
        notes: null,
        solutionCode: null,
        timeSpentMinutes: null,
        slug: 'binary-search',
        solvedAt: null,
        language: 'Python3',
        runtimeMs: null,
        runtimePercentile: null,
        memoryBytes: null,
        memoryPercentile: null,
        externalId: null,
        githubSyncState: 'pending',
        githubCommitSha: null,
        lastPushedContentHash: null,
        createdAt: DateTime.utc(2026, 11, 20),
        source: 'leetcode',
        githubPath: null,
      );

      final template = UserTemplateEntry(
        id: 'tmpl-1',
        topic: 'Binary Search',
        language: 'Python3',
        templateName: 'Standard Bisect',
        code: 'def bisect(): pass',
        isDefault: true,
        updatedAt: DateTime.utc(2026, 11, 20),
      );

      final files = GitHubFileFormatter.formatTopicFiles(
        topic: 'Binary Search',
        topicNoteMarkdown: '# Invariants\nL <= R at all times.',
        solvedActivities: [activity],
        templates: [template],
      );

      // Check README
      expect(files.containsKey('Topics/binary-search/README.md'), isTrue);
      final readme = files['Topics/binary-search/README.md']!;
      expect(readme, contains('# Topic: Binary Search'));
      expect(readme, contains('L <= R at all times.'));
      expect(readme, contains('[704. Binary Search]'));

      // Check problems.json
      expect(files.containsKey('Topics/binary-search/problems.json'), isTrue);
      final problemsJson =
          jsonDecode(files['Topics/binary-search/problems.json']!) as List;
      expect(problemsJson.length, 1);
      final firstProblem = problemsJson.first as Map<String, dynamic>;
      expect(firstProblem['number'], '704');

      // Check templates.json
      expect(files.containsKey('Topics/binary-search/templates.json'), isTrue);
      final templatesJson =
          jsonDecode(files['Topics/binary-search/templates.json']!) as List;
      expect(templatesJson.length, 1);
      final firstTemplate = templatesJson.first as Map<String, dynamic>;
      expect(firstTemplate['name'], 'Standard Bisect');

      // Check actual template code file
      expect(
        files.containsKey(
            'Topics/binary-search/templates/Python3/standard-bisect.py'),
        isTrue,
      );
      expect(
        files['Topics/binary-search/templates/Python3/standard-bisect.py'],
        'def bisect(): pass',
      );
    });

    test('formatProblem packages multiple renameable sketches', () {
      final settings = RepoSettingsEntry(
        id: 'default',
        repoOwner: 'octocat',
        repoName: 'leetcode-solutions',
        defaultBranch: 'main',
        syncFolder: 'LeetCode',
        useDifficultyFolders: true,
        useLanguageFolders: false,
        useTimestampFilenames: false,
        syncReadme: true,
        syncNotesAndSketches: true,
        commitMessageTemplate: '[{difficulty}] {problem}',
        repeatSolvePolicy: 'update_all',
        updatedAt: DateTime.utc(2026, 11, 20),
      );

      final activity = ActivityEntry(
        id: 'act-2',
        title: 'Two Sum',
        difficulty: 'Easy',
        platform: 'LeetCode',
        problemNumber: '1',
        problemUrl: 'https://leetcode.com/problems/two-sum/',
        completionDate: DateTime.utc(2026, 11, 20),
        topic: 'Array',
        tags: 'Array, Hash Table',
        notes: null,
        solutionCode: 'class Solution: pass',
        timeSpentMinutes: null,
        slug: 'two-sum',
        solvedAt: null,
        language: 'Python3',
        runtimeMs: null,
        runtimePercentile: null,
        memoryBytes: null,
        memoryPercentile: null,
        externalId: null,
        githubSyncState: 'pending',
        githubCommitSha: null,
        lastPushedContentHash: null,
        createdAt: DateTime.utc(2026, 11, 20),
        source: 'leetcode',
        githubPath: null,
      );

      final formatted = GitHubFileFormatter.formatProblem(
        activity: activity,
        settings: settings,
        scratchpadMemo: 'O(n) hash map approach',
        sketchesByName: {
          'sketch.svg': '<svg>first</svg>',
          'sketch-2.svg': '<svg>second</svg>',
        },
      );

      expect(
          formatted.textFiles
              .containsKey('LeetCode/Easy/0001-two-sum/two-sum.py'),
          isTrue);
      expect(
          formatted.textFiles
              .containsKey('LeetCode/Easy/0001-two-sum/memo.txt'),
          isTrue);
      expect(formatted.textFiles['LeetCode/Easy/0001-two-sum/memo.txt'],
          'O(n) hash map approach');
      expect(
          formatted.textFiles
              .containsKey('LeetCode/Easy/0001-two-sum/sketch.svg'),
          isTrue);
      expect(formatted.textFiles['LeetCode/Easy/0001-two-sum/sketch.svg'],
          '<svg>first</svg>');
      expect(
          formatted.textFiles
              .containsKey('LeetCode/Easy/0001-two-sum/sketch-2.svg'),
          isTrue);
      expect(formatted.textFiles['LeetCode/Easy/0001-two-sum/sketch-2.svg'],
          '<svg>second</svg>');
    });
  });
}
