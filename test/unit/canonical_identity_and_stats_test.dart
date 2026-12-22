import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/integrations/data/github/github_file_formatter.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_sync_summary.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Canonical Problem Identity & Deduplicated Stats', () {
    test('unifies LeetCode slug/title/number/platform variants to one key', () {
      final k1 = CanonicalProblemIdentity.computeKey(
        platform: 'leetcode',
        title: '58. Length of Last Word',
      );
      final k2 = CanonicalProblemIdentity.computeKey(
        platform: 'LeetCode',
        slug: '0058-length-of-last-word',
        url: 'https://leetcode.com/problems/length-of-last-word/',
      );
      final k3 = CanonicalProblemIdentity.computeKey(
        platform: 'LeetCode',
        slug: 'length-of-last-word',
        title: 'Length of Last Word',
      );
      expect(k1, 'leetcode::length-of-last-word');
      expect(k2, 'leetcode::length-of-last-word');
      expect(k3, 'leetcode::length-of-last-word');
    });

    test(
        'computeStatsFromActivities reports 46 unique solves even when 60 raw duplicate rows exist',
        () {
      final now = DateTime(2026, 12, 20, 12);
      final rows = <ActivityEntry>[];

      for (var i = 1; i <= 46; i++) {
        rows.add(
          ActivityEntry(
            id: 'lc_$i',
            title: 'Problem $i',
            platform: i.isEven ? 'LeetCode' : 'leetcode',
            topic: 'Arrays',
            difficulty: i <= 20 ? 'Easy' : (i <= 38 ? 'Medium' : 'Hard'),
            completionDate: now.subtract(Duration(days: i % 5)),
            createdAt: now,
            source: 'synced',
            slug: 'problem-$i',
            canonicalKey: 'leetcode::problem-$i',
            solutionCode: i <= 30 ? 'class Solution {}' : null,
            githubSyncState: 'none',
          ),
        );
      }

      // Inject 14 duplicate rows (e.g., repeated solves, multi-language, lowercase platform)
      for (var j = 1; j <= 14; j++) {
        rows.add(
          ActivityEntry(
            id: 'dup_$j',
            title: '$j. Problem $j',
            platform: 'leetcode',
            topic: 'General',
            difficulty: j <= 20 ? 'Easy' : 'Medium',
            completionDate: now,
            createdAt: now,
            source: 'manual',
            slug: '${j.toString().padLeft(4, '0')}-problem-$j',
            language: 'cpp',
            githubSyncState: 'none',
          ),
        );
      }

      expect(rows.length, 60);
      final stats = computeStatsFromActivities(rows, now: now);
      expect(stats.totalSolved, 46);
      expect(stats.easyCount + stats.mediumCount + stats.hardCount, 46);
      expect(stats.platformCounts['LeetCode'], 46);
      expect(stats.platformCounts.keys.length, 1);

      final summary = LeetCodeSyncSummary.fromDatabaseRows(
        activities: rows,
        account: ConnectedAccountEntry(
          id: 'lc',
          platform: 'leetcode',
          username: 'tester',
          mode: 'public',
          status: 'connected',
          lastSyncAddedCount: 0,
          importedCount: 46,
          createdAt: now,
          updatedAt: now,
          platformTotalSolved: 46,
        ),
        practiceEventCount: 60,
      );
      expect(summary.detectedTotal, 46);
      expect(summary.importedUniqueCount, 46);
      expect(summary.remainingUnfetchedCount, 0);
      expect(summary.practiceEventCount, 60);
      expect(summary.withSourceCodeCount, 30);
      expect(summary.needManualCodeCount, 16);
    });

    test('GitHubFileFormatter.buildRootReadme deduplicates canonical problems',
        () {
      final now = DateTime(2026, 12, 20);
      final readme = GitHubFileFormatter.buildRootReadme(
        solvedActivities: [
          ActivityEntry(
            id: '1',
            title: 'Ransom Note',
            platform: 'LeetCode',
            topic: 'Hash Table',
            difficulty: 'Easy',
            completionDate: now,
            createdAt: now,
            source: 'synced',
            slug: 'ransom-note',
            problemNumber: '383',
            language: 'python3',
            solutionCode: 'class Solution: pass',
            githubSyncState: 'synced',
          ),
          ActivityEntry(
            id: '2',
            title: '383. Ransom Note',
            platform: 'leetcode',
            topic: 'General',
            difficulty: 'Easy',
            completionDate: now,
            createdAt: now,
            source: 'manual',
            slug: '0383-ransom-note',
            githubSyncState: 'none',
          ),
        ],
      );

      expect(readme, contains('**Total Solved:** 1'));
      expect('| Ransom Note |'.allMatches(readme).length, 1);
    });

    test(
        'ExportService JSON import deduplicates case-insensitively and truncates >200 char titles',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final undo = UndoService(db);

      final payload = jsonEncode({
        'activities': [
          {
            'id': 'imp-1',
            'title': 'Maximum Product of Two Elements in an Array',
            'platform': 'leetcode',
            'topic': 'Arrays',
            'difficulty': 'Easy',
            'completionDate': '2026-12-10T10:00:00Z',
            'slug': 'maximum-product-of-two-elements-in-an-array',
          },
          {
            'id': 'imp-2',
            'title': 'Maximum Product of Two Elements in an Array',
            'platform': 'LeetCode',
            'topic': 'Arrays',
            'difficulty': 'Easy',
            'completionDate': '2026-12-11T10:00:00Z',
            'slug': '1464-maximum-product-of-two-elements-in-an-array',
          },
          {
            'id': 'imp-long',
            'title': 'X' * 250,
            'platform': 'Manual',
            'topic': 'Arrays',
            'difficulty': 'Medium',
            'completionDate': '2026-12-12T10:00:00Z',
          },
        ],
      });

      final res = await ExportService.importActivitiesFromJson(
        payload,
        db: db,
        undoService: undo,
      );
      expect(res.errors, isEmpty);
      expect(res.imported, 2);
      expect(res.skipped, 1);
      final all = await db.activityDao.getAllActivities();
      expect(all.length, 2);
      expect(
        all.firstWhere((e) => e.id == 'imp-long').title.length,
        200,
      );
    });
  });
}
