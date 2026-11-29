import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/github_file_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GitHubFileFormatter Tests (Bug-proofing 3, 5)', () {
    test(
        'buildSolutionHeader formats C++ comment block with runtime and memory',
        () {
      final header = GitHubFileFormatter.buildSolutionHeader(
        problemTitle: 'Two Sum',
        platform: 'LeetCode',
        difficulty: 'Easy',
        problemNumber: '1',
        language: 'C++',
        runtimeMs: 4,
        runtimePercentile: 95.5,
        memoryBytes: 10485760, // 10.0 MB
        memoryPercentile: 88.2,
        solvedAt: DateTime(2026, 11, 20, 10, 30),
        problemUrl: 'https://leetcode.com/problems/two-sum',
      );

      expect(header, startsWith('/*\n'));
      expect(header, endsWith(' */\n\n'));
      expect(header, contains('Problem: 1. Two Sum'));
      expect(header, contains('Platform: LeetCode'));
      expect(header, contains('Difficulty: Easy'));
      expect(header, contains('Language: C++'));
      expect(header, contains('Runtime: 4 ms (beats 95.5%)'));
      expect(header, contains('Memory: 10.0 MB (beats 88.2%)'));
      expect(header, contains('Solved At: 2026-11-20T10:30:00'));
    });

    test('buildSolutionHeader formats Python comment lines using #', () {
      final header = GitHubFileFormatter.buildSolutionHeader(
        problemTitle: 'Two Sum',
        platform: 'LeetCode',
        difficulty: 'Easy',
        problemNumber: '1',
        language: 'python3',
        solvedAt: DateTime(2026, 11, 20, 10, 30),
      );

      expect(header, startsWith('# Problem: 1. Two Sum\n'));
      expect(header, contains('# Platform: LeetCode\n'));
      expect(header, contains('# Language: python3\n'));
    });

    test('buildProblemReadme includes title, badges, tags, and statement', () {
      final readme = GitHubFileFormatter.buildProblemReadme(
        problemTitle: 'Two Sum',
        platform: 'LeetCode',
        difficulty: 'Easy',
        problemNumber: '1',
        statementHtml: '<p>Given an array of integers...</p>',
        tags: ['Array', 'Hash Table'],
        problemUrl: 'https://leetcode.com/problems/two-sum',
        language: 'python3',
        runtimeMs: 12,
        memoryBytes: 17825792,
        solvedAt: DateTime(2026, 11, 20),
      );

      expect(readme, contains('# 1. Two Sum'));
      expect(readme, contains('- Difficulty: Easy'));
      expect(readme, contains('- Topics: Array, Hash Table'));
      expect(readme, contains('- Language: python3'));
      expect(readme, contains('- Runtime: 12 ms'));
      expect(readme, contains('- Memory: 17.0 MB'));
      expect(readme, contains('- Solved on: 2026-11-20'));
      expect(readme, contains('- Link: https://leetcode.com/problems/two-sum'));
      expect(readme, contains('## Problem'));
      expect(readme, contains('<p>Given an array of integers...</p>'));
    });

    test('buildCommitMessage formats Add and Update cleanly', () {
      expect(
        GitHubFileFormatter.buildCommitMessage(
          problemNumber: '1',
          problemTitle: 'Two Sum',
          difficulty: 'Easy',
          language: 'python3',
        ),
        'Add: 1. Two Sum [Easy] (python3)',
      );
      expect(
        GitHubFileFormatter.buildCommitMessage(
          problemNumber: '1',
          problemTitle: 'Two Sum',
          difficulty: 'Easy',
          language: 'cpp',
          isUpdate: true,
        ),
        'Update: 1. Two Sum [Easy] (cpp)',
      );
    });

    test(
        'computeContentHash is deterministic and detects changes (Bug-proofing 5)',
        () {
      final filesA = {
        'LeetCode/Easy/0001-two-sum/two-sum.py': 'def twoSum(): pass',
        'LeetCode/Easy/0001-two-sum/README.md': '# Two Sum',
      };

      final filesB = {
        'LeetCode/Easy/0001-two-sum/README.md': '# Two Sum',
        'LeetCode/Easy/0001-two-sum/two-sum.py': 'def twoSum(): pass',
      };

      final filesC = {
        'LeetCode/Easy/0001-two-sum/two-sum.py': 'def twoSum(): return [0, 1]',
        'LeetCode/Easy/0001-two-sum/README.md': '# Two Sum',
      };

      final hashA = GitHubFileFormatter.computeContentHash(filesA);
      final hashB = GitHubFileFormatter.computeContentHash(filesB);
      final hashC = GitHubFileFormatter.computeContentHash(filesC);

      expect(hashA, equals(hashB),
          reason: 'Key insertion order must not change hash');
      expect(hashA, isNot(equals(hashC)),
          reason: 'Different code content must produce different hash');
      expect(hashA.length, 16, reason: 'Must produce 16-character hex hash');
    });

    test('formatProblem packages solution, README, memo, and sketch', () {
      final now = DateTime(2026, 11, 20);
      final activity = ActivityEntry(
        id: 'act-1',
        title: 'Two Sum',
        platform: 'LeetCode',
        topic: 'Array',
        difficulty: 'Easy',
        completionDate: now,
        createdAt: now,
        problemNumber: '1',
        slug: 'two-sum',
        language: 'python3',
        solutionCode: 'print("hello")',
        notes: '<p>Two Sum Statement</p>',
        source: 'leetcode',
        githubSyncState: 'pending',
      );

      final settings = RepoSettingsEntry(
        id: 'default',
        repoOwner: 'octocat',
        repoName: 'leetcode-solutions',
        defaultBranch: 'main',
        syncFolder: 'LeetCode',
        useDifficultyFolders: true,
        useLanguageFolders: false,
        useTimestampFilenames: false,
        commitMessageTemplate: '{platform} {number} {problem}',
        repeatSolvePolicy: 'update_all',
        syncReadme: true,
        syncNotesAndSketches: true,
        updatedAt: now,
      );

      final formatted = GitHubFileFormatter.formatProblem(
        activity: activity,
        settings: settings,
        scratchpadMemo: 'My approach notes here',
        sketchSvg: '<svg>sketch</svg>',
      );

      expect(formatted.problemFolderPath, 'LeetCode/Easy/0001-two-sum/');
      expect(
        formatted.textFiles
            .containsKey('LeetCode/Easy/0001-two-sum/two-sum.py'),
        isTrue,
      );
      expect(
        formatted.textFiles.containsKey('LeetCode/Easy/0001-two-sum/README.md'),
        isTrue,
      );
      expect(
        formatted.textFiles.containsKey('LeetCode/Easy/0001-two-sum/memo.txt'),
        isTrue,
      );
      expect(
        formatted.textFiles['LeetCode/Easy/0001-two-sum/memo.txt'],
        'My approach notes here',
      );
      expect(
        formatted.textFiles
            .containsKey('LeetCode/Easy/0001-two-sum/sketch.svg'),
        isTrue,
      );
    });

    test('formatProblem uses 0001-slug filename when syncFolder is solutions',
        () {
      final now = DateTime(2026, 11, 20);
      final activity = ActivityEntry(
        id: 'act-sol-1',
        title: 'Two Sum',
        platform: 'LeetCode',
        topic: 'Array',
        difficulty: 'Easy',
        completionDate: now,
        createdAt: now,
        problemNumber: '1',
        slug: 'two-sum',
        language: 'python3',
        solutionCode: 'class Solution: pass',
        source: 'leetcode',
        githubSyncState: 'pending',
      );
      final settings = RepoSettingsEntry(
        id: 'default',
        repoOwner: 'octocat',
        repoName: 'code-orbit-solutions',
        defaultBranch: 'main',
        syncFolder: 'solutions',
        useDifficultyFolders: true,
        useLanguageFolders: false,
        useTimestampFilenames: false,
        commitMessageTemplate: 'Add: {id}. {title}',
        repeatSolvePolicy: 'update_all',
        syncReadme: true,
        syncNotesAndSketches: false,
        updatedAt: now,
      );

      final formatted = GitHubFileFormatter.formatProblem(
        activity: activity,
        settings: settings,
      );

      expect(formatted.problemFolderPath, 'solutions/Easy/0001-two-sum/');
      expect(
        formatted.textFiles
            .containsKey('solutions/Easy/0001-two-sum/0001-two-sum.py'),
        isTrue,
      );
      expect(
        formatted.textFiles
            .containsKey('solutions/Easy/0001-two-sum/README.md'),
        isTrue,
      );
    });

    test('buildRootReadme generates markdown table of solved problems', () {
      final now = DateTime(2026, 11, 20);
      final activities = [
        ActivityEntry(
          id: '1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: now,
          createdAt: now,
          problemNumber: '1',
          language: 'python3',
          source: 'leetcode',
          githubSyncState: 'synced',
        ),
        ActivityEntry(
          id: '2',
          title: '3Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Medium',
          completionDate: DateTime(2026, 11, 21),
          createdAt: now,
          problemNumber: '15',
          language: 'cpp',
          source: 'leetcode',
          githubSyncState: 'synced',
        ),
      ];

      final readme = GitHubFileFormatter.buildRootReadme(
        solvedActivities: activities,
        repoOwner: 'octocat',
        repoName: 'leetcode',
      );

      expect(readme, contains('# Code Orbit Practice Repository'));
      expect(readme, contains('- **Total Solved:** 2'));
      expect(readme, contains('- **Easy:** 1'));
      expect(readme, contains('- **Medium:** 1'));
      expect(readme, contains('| 1 | Two Sum | LeetCode | Easy | python3 |'));
      expect(readme, contains('| 15 | 3Sum | LeetCode | Medium | cpp |'));
    });
  });
}
