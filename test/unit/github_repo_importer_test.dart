import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_importer.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGitDataClient extends Mock implements GitDataClient {}

void main() {
  group('GitHubRepoImporter Tests (WP2 Headline Fix)', () {
    late AppDatabase db;
    late MockGitDataClient mockGit;
    late GitHubRepoImporter importer;

    const sampleRootReadme = '''
# LeetCode Solutions & Practice History
> Automated LeetHub-Neo sync archive

## Solved Problems
| Difficulty | Solved |
|:---|:---|
| Easy | 35 |
| Medium | 9 |
| Hard | 1 |
| **Total** | **45** |

- **Current Streak:** 1
- **Best Streak:** 9
- **Active Days:** 36

## Top Topics
| Topic | Solved |
|:---|:---|
| Array | 22 |
| String | 13 |
| Two Pointers | 12 |
| Math | 11 |
| Hash Table | 6 |
| Sorting | 6 |
| Dynamic Programming | 5 |
| Greedy | 5 |
| Bit Manipulation | 4 |
| Divide and Conquer | 4 |

## Activity Log
| Date | Problem | Difficulty | Language |
|:---|:---|:---|:---|
| 2026-11-20 | [1. Two Sum](https://leetcode.com/problems/two-sum/) | Easy | Python |
| 2026-11-19 | [2. Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | Medium | Python |
''';

    const sampleProblemReadme = '''
# [1. Two Sum](https://leetcode.com/problems/two-sum/)

### Difficulty: Easy
### Topics: Array, Hash Table

Given an array of integers `nums` and an integer `target`, return indices of the two numbers such that they add up to `target`.

Example 1:
Input: nums = [2,7,11,15], target = 9
Output: [0,1]
''';

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      mockGit = MockGitDataClient();
      importer = GitHubRepoImporter(gitClient: mockGit, db: db);
    });

    tearDown(() async {
      await db.close();
    });

    test('parseRootReadme parses real data accurately (WP2 reconciliation)',
        () {
      final stats = GitHubRepoImporter.parseRootReadme(sampleRootReadme);

      expect(stats.totalSolved, 45);
      expect(stats.easyCount, 35);
      expect(stats.mediumCount, 9);
      expect(stats.hardCount, 1);
      expect(stats.activeDays, 36);
      expect(stats.bestStreak, 9);
      expect(stats.currentStreak, 1);

      // Verify top tags
      expect(stats.tagCounts['Array'], 22);
      expect(stats.tagCounts['String'], 13);
      expect(stats.tagCounts['Two Pointers'], 12);
      expect(stats.tagCounts['Math'], 11);
      expect(stats.tagCounts['Hash Table'], 6);
      expect(stats.tagCounts['Sorting'], 6);
      expect(stats.tagCounts['Dynamic Programming'], 5);
      expect(stats.tagCounts['Greedy'], 5);
      expect(stats.tagCounts['Bit Manipulation'], 4);
      expect(stats.tagCounts['Divide and Conquer'], 4);

      // Verify activity dates parsed
      expect(stats.dateSolveMap['two-sum'], DateTime(2026, 11, 20));
      expect(stats.dateSolveMap['add-two-numbers'], DateTime(2026, 11, 19));
    });

    test('parseProblemReadme extracts problem metadata correctly', () {
      final parsed = GitHubRepoImporter.parseProblemReadme(
        sampleProblemReadme,
        'Easy/0001-two-sum',
      );

      expect(parsed.problemNumber, '1');
      expect(parsed.title, 'Two Sum');
      expect(parsed.slug, 'two-sum');
      expect(parsed.difficulty, 'Easy');
      expect(parsed.problemUrl, 'https://leetcode.com/problems/two-sum/');
      expect(parsed.tags, containsAll(['Array', 'Hash Table']));
    });

    test('importFromRepository detects unrecognized layout gracefully',
        () async {
      when(() => mockGit.getTreeRecursive(
            'kamaleshio',
            'Leetcode',
            'main',
            operationId: any(named: 'operationId'),
          )).thenAnswer((_) async => (
            entries: [
              {'path': 'src/main.js', 'type': 'blob', 'sha': 'sha1'}
            ],
            truncated: false
          ));

      final result = await importer.importFromRepository(
        owner: 'kamaleshio',
        repo: 'Leetcode',
      );

      expect(result.success, isFalse);
      expect(result.layoutRecognized, isFalse);
      expect(result.message, contains('Layout not recognised'));
    });

    test('importFromRepository imports LeetHub-Neo problems with rich metadata',
        () async {
      when(() => mockGit.getTreeRecursive(
            'kamaleshio',
            'Leetcode',
            'main',
            operationId: any(named: 'operationId'),
          )).thenAnswer((_) async => (
            entries: [
              {'path': 'README.md', 'type': 'blob', 'sha': 'root_sha'},
              {
                'path': 'Easy/0001-two-sum/README.md',
                'type': 'blob',
                'sha': 'readme_sha1'
              },
              {
                'path': 'Easy/0001-two-sum/two-sum.py',
                'type': 'blob',
                'sha': 'code_sha1'
              },
              {
                'path': 'Easy/0001-two-sum/memo.txt',
                'type': 'blob',
                'sha': 'memo_sha1'
              },
            ],
            truncated: false
          ));

      when(() => mockGit.getBlobContent(
            'kamaleshio',
            'Leetcode',
            'root_sha',
            operationId: any(named: 'operationId'),
          )).thenAnswer((_) async => sampleRootReadme);

      when(() => mockGit.getBlobContent(
            'kamaleshio',
            'Leetcode',
            'readme_sha1',
            operationId: any(named: 'operationId'),
          )).thenAnswer((_) async => sampleProblemReadme);

      when(() => mockGit.getBlobContent(
                'kamaleshio',
                'Leetcode',
                'code_sha1',
                operationId: any(named: 'operationId'),
              ))
          .thenAnswer((_) async =>
              'class Solution:\n    def twoSum(self, nums, target):\n        pass');

      when(() => mockGit.getBlobContent(
            'kamaleshio',
            'Leetcode',
            'memo_sha1',
            operationId: any(named: 'operationId'),
          )).thenAnswer((_) async => 'Used hash map for O(n) time.');

      when(() => mockGit.getPathCommitDate(
            any(),
            any(),
            any(),
            operationId: any(named: 'operationId'),
          )).thenAnswer((_) async => DateTime(2026, 11, 20));

      final result = await importer.importFromRepository(
        owner: 'kamaleshio',
        repo: 'Leetcode',
      );

      expect(result.success, isTrue);
      expect(result.layoutRecognized, isTrue);
      expect(result.importedCount, 1);

      // Verify activity inserted into Drift
      final activities = await db.activityDao.getAllActivities();
      expect(activities.length, 1);
      final act = activities.first;
      expect(act.title, 'Two Sum');
      expect(act.slug, 'two-sum');
      expect(act.difficulty, 'Easy');
      expect(act.language, 'Python');
      expect(act.solutionCode, contains('def twoSum'));
      expect(act.notes, 'Used hash map for O(n) time.');
      expect(act.completionDate, DateTime(2026, 11, 20));

      // Verify note in scratchpad
      final note = await db.scratchpadDao.getNote(act.id);
      expect(note?.notes, 'Used hash map for O(n) time.');
    });
  });
}
