import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/domain/deduplicator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ActivityDeduplicator', () {
    final existingActivity = ActivityEntry(
      id: 'existing-1',
      title: 'Two Sum',
      platform: 'LeetCode',
      topic: 'Array',
      difficulty: 'Easy',
      completionDate: DateTime(2026, 11, 20),
      createdAt: DateTime.now(),
      source: 'manual',
      externalId: null,
      problemNumber: '1',
      slug: 'two-sum',
      solvedAt: null,
      language: null,
      runtimeMs: null,
      runtimePercentile: null,
      memoryBytes: null,
      memoryPercentile: null,
      tags: null,
      solutionCode: null,
      githubSyncState: 'none',
      githubPath: null,
      githubCommitSha: null,
      lastPushedContentHash: null,
      notes: null,
      problemUrl: null,
      timeSpentMinutes: null,
    );

    final syncedActivity = ActivityEntry(
      id: 'synced-1',
      title: 'Two Sum',
      platform: 'LeetCode',
      topic: 'Array',
      difficulty: 'Easy',
      completionDate: DateTime(2026, 11, 20),
      createdAt: DateTime.now(),
      source: 'leetcode',
      externalId: 'ext-999',
      problemNumber: '1',
      slug: 'two-sum',
      solvedAt: DateTime(2026, 11, 20, 10, 30),
      language: 'python3',
      runtimeMs: 40,
      runtimePercentile: 95.5,
      memoryBytes: 15000000,
      memoryPercentile: 88.0,
      tags: '["Array","Hash Table"]',
      solutionCode: 'print(42)',
      githubSyncState: 'synced',
      githubPath: 'leetcode/Easy/0001-two-sum/two-sum.py',
      githubCommitSha: 'sha123',
      lastPushedContentHash: 'hash123',
      notes: null,
      problemUrl: null,
      timeSpentMinutes: null,
    );

    test('detects exact duplicate by platform + externalId (Idempotent)', () {
      final result = ActivityDeduplicator.evaluate(
        existingActivities: [syncedActivity],
        platform: 'LeetCode',
        externalId: 'ext-999',
        slug: 'two-sum',
        solvedAt: DateTime(2026, 11, 20, 10, 30),
      );

      expect(result.action, DeduplicationAction.skipDuplicate);
      expect(result.matchedEntry?.id, 'synced-1');
    });

    test('detects manual collision on same platform, slug, and calendar date',
        () {
      final result = ActivityDeduplicator.evaluate(
        existingActivities: [existingActivity],
        platform: 'LeetCode',
        externalId: 'ext-new-123',
        slug: 'two-sum',
        solvedAt: DateTime(2026, 11, 20, 15, 0),
      );

      expect(result.action, DeduplicationAction.mergeWithManual);
      expect(result.matchedEntry?.id, 'existing-1');
    });

    test('deduplicates re-solve on same problem by titleSlug via updateSynced',
        () {
      final result = ActivityDeduplicator.evaluate(
        existingActivities: [existingActivity],
        platform: 'LeetCode',
        externalId: 'ext-new-456',
        slug: 'two-sum',
        solvedAt: DateTime(2026, 11, 21, 10, 0),
      );

      expect(result.action, DeduplicationAction.updateSynced);
      expect(result.matchedEntry?.id, 'existing-1');
    });

    test('treats different platform on same slug as distinct solve', () {
      final result = ActivityDeduplicator.evaluate(
        existingActivities: [existingActivity],
        platform: 'Codeforces',
        externalId: 'cf-1234',
        slug: 'two-sum',
        solvedAt: DateTime(2026, 11, 20, 10, 0),
      );

      expect(result.action, DeduplicationAction.insertNew);
      expect(result.matchedEntry, isNull);
    });
  });
}
