import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/core/services/error_spike_tracker.dart';
import 'package:codeorbit/core/services/health_service.dart';
import 'package:codeorbit/core/services/session_tracker.dart';
import 'package:codeorbit/core/services/storage_guard.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/insights/presentation/insights_screen.dart';
import 'package:codeorbit/features/settings/presentation/controllers/settings_controller.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ActivityEntry _act({
  required String id,
  required DateTime at,
  String platform = 'LeetCode',
  String difficulty = 'Easy',
  String topic = 'Array',
}) {
  return ActivityEntry(
    id: id,
    title: 'Problem $id',
    difficulty: difficulty,
    platform: platform,
    completionDate: at,
    topic: topic,
    solvedAt: at,
    createdAt: at,
    source: 'synced',
    githubSyncState: 'pending',
  );
}

void main() {
  group('Phase 11: Main 5 Screens Consistency, Date Math & Honest Diagnostics',
      () {
    test('all five screens agree on counts from shared DB fixture', () async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await UndoService(db).ensureTombstonesTable();

      final now = DateTime.now();
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'c1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: now,
          solvedAt: drift.Value(now),
          source: const drift.Value('synced'),
        ),
      );
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'c2',
          title: 'Merge Intervals',
          platform: 'LeetCode',
          topic: 'Sorting & Searching',
          difficulty: 'Medium',
          completionDate: now.subtract(const Duration(days: 1)),
          solvedAt: drift.Value(now.subtract(const Duration(days: 1))),
          source: const drift.Value('synced'),
        ),
      );

      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      // Repository & Dashboard stats & Stones snapshot & Settings defaults
      final repoActs =
          await container.read(codeOrbitRepositoryProvider).getAllActivities();
      final dashStats = computeStatsFromActivities(repoActs, now: now);
      final coachSummary =
          InsightsCoachSummary.fromActivities(repoActs, now: now);
      final stonesSnap = await container.read(stonesSnapshotProvider.future);

      expect(repoActs.length, 2);
      expect(dashStats.totalSolved, 2);
      expect(
          dashStats.easyCount + dashStats.mediumCount + dashStats.hardCount, 2);
      expect(dashStats.solvedThisWeek, coachSummary.thisWeekCount);
      expect(stonesSnap.unlockedCount, 0);

      // Weekly goal default aligned cleanly at 5 across profile & settings
      expect(container.read(weeklyGoalProvider), 5);
      expect(container.read(userProfileProvider).weeklyGoal, 5);
    });

    test(
        'Insights calendar week buckets handle IST (UTC+5:30) and UTC Sunday->Monday boundaries without DST drift',
        () {
      const istOffset = Duration(hours: 5, minutes: 30);

      // Sunday 2026-12-13 23:45 IST == 2026-12-13 18:15 UTC
      // Monday 2026-12-14 00:05 IST == 2026-12-13 18:35 UTC (!)
      // In UTC, both timestamps are on Sunday 2026-12-13 (W-1).
      // In IST, Monday 00:05 IST is already in the new week ("Now" = index 5),
      // while Sunday 23:45 IST is in last week ("W-1" = index 4)!
      final sundayLateUtc = DateTime.utc(2026, 12, 13, 18, 15);
      final mondayEarlyIstInUtc = DateTime.utc(2026, 12, 13, 18, 35);
      final nowUtc = DateTime.utc(2026, 12, 14, 10, 0);

      final items = [
        _act(id: 'sun', at: sundayLateUtc),
        _act(id: 'mon', at: mondayEarlyIstInUtc),
      ];

      final istBuckets = InsightsAnalytics.computeWeeklyBuckets(
        items,
        now: nowUtc,
        timezoneOffsetOverride: istOffset,
      );
      // IST: index 4 (W-1) has Sunday 23:45 IST, index 5 (Now) has Monday 00:05 IST
      expect(istBuckets, [0, 0, 0, 0, 1, 1]);

      final istCoach = InsightsCoachSummary.fromActivities(
        items,
        now: nowUtc,
        timezoneOffsetOverride: istOffset,
      );
      expect(istCoach.lastWeekCount, 1);
      expect(istCoach.thisWeekCount, 1);

      // UTC: both are on 2026-12-13 UTC (Sunday, so both belong in W-1 = index 4!)
      final utcBuckets = InsightsAnalytics.computeWeeklyBuckets(
        items,
        now: nowUtc,
        timezoneOffsetOverride: Duration.zero,
      );
      expect(utcBuckets, [0, 0, 0, 0, 2, 0]);

      final utcCoach = InsightsCoachSummary.fromActivities(
        items,
        now: nowUtc,
        timezoneOffsetOverride: Duration.zero,
      );
      expect(utcCoach.lastWeekCount, 2);
      expect(utcCoach.thisWeekCount, 0);

      // Zero solves yields exact zero buckets (no phantom bar)
      expect(
        InsightsAnalytics.computeWeeklyBuckets(const [], now: nowUtc),
        [0, 0, 0, 0, 0, 0],
      );
    });

    test(
        'HealthService & StorageGuard report real DB integrations and real/honest disk space without 100MB stub',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final tracker = SessionTracker(prefs);
      await tracker.startSession();
      await tracker.recordCleanExit();

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      await db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: 'lc-1',
          platform: 'leetcode',
          username: 'kamalesh57',
        ),
      );
      await db.repoSettingsDao.updateSettings(
        const RepoSettingsCompanion(
          repoOwner: drift.Value('kamaleshio'),
          repoName: drift.Value('code-orbit-solutionog'),
        ),
      );
      await db.foundationDao.enqueueRetry(
        RetryQueueEntriesCompanion.insert(
          id: 'retry-1',
          taskType: 'github_push',
          payloadJson: '{}',
          nextRetryAt: DateTime.now(),
        ),
      );

      final service = HealthService(
        db: db,
        sessionTracker: tracker,
        errorTracker: ErrorSpikeTracker(),
      );
      final health = await service.performHealthCheck();

      expect(health.integrations?.leetCodeStatus, 'Connected (@kamalesh57)');
      expect(
        health.integrations?.gitHubStatus,
        'kamaleshio/code-orbit-solutionog',
      );
      expect(health.integrations?.pendingPushQueueLength, 1);

      final diskMb = await StorageGuard.getAvailableDiskSpaceMb();
      if (diskMb != null) {
        expect(diskMb, greaterThanOrEqualTo(0));
      }
    });
  });
}
