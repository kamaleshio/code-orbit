import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_submission_deduplicator.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_sync_summary.dart';
import 'package:codeorbit/features/integrations/domain/leetcode_uri_validator.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LeetCodeUriValidator, Deduplicator, Mapper & Summary', () {
    test(
        'LeetCodeUriValidator allows trusted LeetCode HTTPS URLs and blocks unsafe ones',
        () {
      expect(
        LeetCodeUriValidator.isTrustedLeetCodeUri(
          Uri.parse('https://leetcode.com/problems/two-sum/'),
        ),
        isTrue,
      );
      expect(
        LeetCodeUriValidator.isTrustedLeetCodeUri(
          Uri.parse('https://www.leetcode.com/problems/two-sum/description/'),
        ),
        isTrue,
      );
      for (final unsafe in const [
        'http://leetcode.com/problems/two-sum/',
        'javascript:alert(1)',
        'file:///etc/passwd',
        'https://leetcode.com.evil.example/problems/two-sum/',
        'https://fakeleetcode.com/problems/two-sum/',
        'https://leetcode.com:8443/problems/two-sum/',
      ]) {
        expect(
          LeetCodeUriValidator.isTrustedLeetCodeUri(Uri.parse(unsafe)),
          isFalse,
          reason: 'Should block $unsafe',
        );
      }

      expect(
        LeetCodeUriValidator.extractSlugFromInput(
          'https://leetcode.com/problems/two-sum/submissions/',
        ),
        'two-sum',
      );
      expect(
        LeetCodeUriValidator.extractSlugFromInput('binary-search'),
        'binary-search',
      );
      expect(
        LeetCodeUriValidator.extractSlugFromInput(
            'https://evil.example/problems/x/'),
        isNull,
      );
    });

    test('LeetCodeMapper builds ActivitiesCompanion with canonical defaults',
        () {
      final sub = PlatformSubmission(
        id: 'gh_two-sum_abc',
        platform: 'LeetCode',
        problemTitle: 'Two Sum',
        problemSlug: 'two-sum',
        problemNumber: '1',
        difficulty: 'Easy',
        solvedAt: DateTime.utc(2026, 5, 1, 14, 0),
        language: 'python3',
        solutionCode: 'class Solution: pass',
        problemUrl: 'https://leetcode.com/problems/two-sum/',
      );

      final companion = LeetCodeMapper.toActivityCompanion(
        sub,
        source: 'leetcode_github',
      );
      expect(companion.title.value, 'Two Sum');
      expect(companion.platform.value, 'LeetCode');
      expect(companion.source.value, 'leetcode_github');
      expect(companion.slug.value, 'two-sum');
      expect(companion.solutionCode.value, 'class Solution: pass');
    });

    test(
        'LeetCodeSubmissionDeduplicator keeps latest solve per problem+language and earliest date per slug',
        () {
      final t1 = DateTime.utc(2026, 1, 1);
      final t2 = DateTime.utc(2026, 1, 5);
      final t3 = DateTime.utc(2026, 1, 3);
      final res =
          LeetCodeSubmissionDeduplicator.deduplicateByProblemAndLanguage([
        PlatformSubmission(
          id: '1',
          platform: 'LeetCode',
          problemTitle: 'Two Sum',
          problemSlug: 'two-sum',
          difficulty: 'Easy',
          solvedAt: t1,
          language: 'python3',
        ),
        PlatformSubmission(
          id: '2',
          platform: 'LeetCode',
          problemTitle: 'Two Sum',
          problemSlug: 'two-sum',
          difficulty: 'Easy',
          solvedAt: t2,
          language: 'python3',
        ),
        PlatformSubmission(
          id: '3',
          platform: 'LeetCode',
          problemTitle: 'Two Sum',
          problemSlug: 'two-sum',
          difficulty: 'Easy',
          solvedAt: t3,
          language: 'cpp',
        ),
      ]);

      expect(res.latestPerProblemAndLang.map((e) => e.id).toSet(), {'2', '3'});
      expect(res.earliestSolvedAtBySlug['two-sum'], t1);
    });

    test(
        'LeetCodeSyncSummary computes truthful DB breakdown for authorized modes',
        () {
      final now = DateTime(2026, 12, 10);
      final summary = LeetCodeSyncSummary.fromDatabaseRows(
        activities: [
          ActivityEntry(
            id: '1',
            title: 'Two Sum',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: now,
            source: 'leetcode_github',
            slug: 'two-sum',
            solutionCode: 'class Solution {}',
            githubSyncState: 'synced',
            createdAt: now,
          ),
          ActivityEntry(
            id: '2',
            title: '3Sum',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Medium',
            completionDate: now,
            source: 'local_export',
            slug: '3sum',
            githubSyncState: 'none',
            createdAt: now,
          ),
        ],
        account: ConnectedAccountEntry(
          id: 'leetcode',
          platform: 'leetcode',
          username: 'kamaleshio',
          mode: 'github_oauth',
          status: 'partial_sync',
          importedCount: 2,
          platformTotalSolved: 5,
          lastSyncAddedCount: 2,
          createdAt: now,
          updatedAt: now,
        ),
        practiceEventCount: 3,
      );

      expect(summary.detectedTotal, 5);
      expect(summary.importedUniqueCount, 2);
      expect(summary.withSourceCodeCount, 1);
      expect(summary.needManualCodeCount, 1);
      expect(summary.remainingUnfetchedCount, 3);
      expect(summary.practiceEventCount, 3);
      expect(
        summary.buildTruthfulStatusMessage(),
        contains('2 of 5 unique solves synced via GitHub'),
      );
    });
  });
}
