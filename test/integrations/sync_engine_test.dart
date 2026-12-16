import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeSecureStore extends Fake implements SecureStore {
  @override
  Future<void> deleteLeetCodeSession() async {}
}

class FakePlatformProvider implements PlatformProvider {
  FakePlatformProvider({
    required this.platformId,
    this.validUser = true,
    this.submissions = const [],
    this.problemDetail,
  });

  @override
  final String platformId;
  final bool validUser;
  final List<PlatformSubmission> submissions;
  final PlatformProblemDetail? problemDetail;

  @override
  Future<bool> validateUser(String username, {String? operationId}) async {
    return validUser;
  }

  @override
  Future<PlatformUserStats> fetchUserStats(String username,
      {String? operationId}) async {
    return PlatformUserStats(
      username: username,
      platform: platformId,
      totalSolved: submissions.length,
      easySolved: 1,
      mediumSolved: 0,
      hardSolved: 0,
      currentStreak: 1,
      totalActiveDays: 1,
    );
  }

  @override
  Future<Map<DateTime, int>> fetchSubmissionCalendar(
    String username, {
    String? operationId,
  }) async {
    return {};
  }

  @override
  Future<List<PlatformSubmission>> fetchRecentAcceptedSubmissions(
    String username, {
    int limit = 20,
    DateTime? since,
    String? operationId,
  }) async {
    return submissions;
  }

  @override
  Future<PlatformProblemDetail?> fetchProblemDetail(String problemSlug,
      {String? operationId}) async {
    return problemDetail;
  }
}

void main() {
  late AppDatabase db;
  late FakeSecureStore fakeSecureStore;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    fakeSecureStore = FakeSecureStore();
  });

  tearDown(() async {
    await db.close();
  });

  group('SyncEngine Integration Tests (Bug-proofing 1, 2, 8)', () {
    test('initial connect and import persists account and activities',
        () async {
      final now = DateTime(2026, 11, 20, 10, 30);
      final fakeSub = PlatformSubmission(
        id: 'lc-1001',
        platform: 'leetcode',
        problemTitle: 'Two Sum',
        problemSlug: 'two-sum',
        problemNumber: '0001',
        difficulty: 'Easy',
        solvedAt: now,
        language: 'python3',
        problemUrl: 'https://leetcode.com/problems/two-sum',
      );

      final fakeProvider = FakePlatformProvider(
        platformId: 'leetcode',
        submissions: [fakeSub],
      );

      final engine = SyncEngine(
        db: db,
        leetCodeClient: fakeProvider,
        secureStore: fakeSecureStore,
      );

      final result = await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'test_user',
      );

      expect(result.success, isTrue);
      expect(result.importedCount, 1);
      expect(result.durationMs, greaterThanOrEqualTo(0));

      // Verify connected account in DB
      final account =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      expect(account, isNotNull);
      expect(account!.username, 'test_user');
      expect(account.status, 'connected');

      // Verify activity in DB
      final activities = await db.activityDao.getAllActivities();
      expect(activities.length, 1);
      expect(activities.first.title, 'Two Sum');
      expect(activities.first.externalId, 'lc-1001');
      expect(activities.first.source, 'synced');
    });

    test('re-sync is strictly idempotent and creates zero duplicates',
        () async {
      final now = DateTime(2026, 11, 20, 10, 30);
      final fakeSub = PlatformSubmission(
        id: 'cf-2001',
        platform: 'codeforces',
        problemTitle: 'Watermelon',
        problemSlug: '4-a',
        problemNumber: '4A',
        difficulty: 'Easy',
        solvedAt: now,
        language: 'GNU C++17',
        problemUrl: 'https://codeforces.com/contest/4/problem/A',
      );

      final fakeProvider = FakePlatformProvider(
        platformId: 'codeforces',
        submissions: [fakeSub],
      );

      final engine = SyncEngine(
        db: db,
        codeforcesClient: fakeProvider,
      );

      // First sync
      final first = await engine.connectAndInitialImport(
        platform: 'codeforces',
        username: 'tourist',
      );
      expect(first.importedCount, 1);

      // Second sync with identical submission
      final second = await engine.syncAccount(platform: 'codeforces');
      expect(second.success, isTrue);
      expect(second.importedCount, 0,
          reason: 'Idempotency must reject already-imported submission');

      final activities = await db.activityDao.getAllActivities();
      expect(activities.length, 1,
          reason: 'Zero duplicate activities should exist in database');
    });

    test('sync merges remote metadata into matching manual entry on same day',
        () async {
      final solveDate = DateTime(2026, 11, 20, 9);

      // User manually logged Two Sum
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'manual-entry-1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: solveDate,
          source: const Value('manual'),
          slug: const Value('two-sum'),
        ),
      );

      // Remote sync brings Two Sum with code details & externalId
      final remoteSub = PlatformSubmission(
        id: 'remote-lc-555',
        platform: 'leetcode',
        problemTitle: 'Two Sum',
        problemSlug: 'two-sum',
        difficulty: 'Easy',
        solvedAt: DateTime(2026, 11, 20, 14), // Same day, different time
        language: 'cpp',
        runtimeMs: 4,
        memoryBytes: 10485760,
      );

      final fakeProvider = FakePlatformProvider(
        platformId: 'leetcode',
        submissions: [remoteSub],
      );

      final engine = SyncEngine(
        db: db,
        leetCodeClient: fakeProvider,
        secureStore: fakeSecureStore,
      );

      await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'coder',
      );

      final activities = await db.activityDao.getAllActivities();
      // Should have merged into the 1 manual record, not created a 2nd record
      expect(activities.length, 1);
      final merged = activities.first;
      expect(merged.id, 'manual-entry-1');
      expect(merged.externalId, 'remote-lc-555');
      expect(merged.language, 'cpp');
      expect(merged.runtimeMs, 4);
    });

    test(
        'disconnect account without deleting imported data preserves activities',
        () async {
      final now = DateTime(2026, 11, 20, 10);
      final fakeSub = PlatformSubmission(
        id: 'lc-999',
        platform: 'leetcode',
        problemTitle: '3Sum',
        problemSlug: '3sum',
        difficulty: 'Medium',
        solvedAt: now,
      );

      final engine = SyncEngine(
        db: db,
        leetCodeClient: FakePlatformProvider(
          platformId: 'leetcode',
          submissions: [fakeSub],
        ),
        secureStore: FakeSecureStore(),
      );

      await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'coder',
      );

      // Disconnect with deleteImportedData: false
      await engine.disconnectAccount(
        platform: 'leetcode',
        deleteImportedData: false,
      );

      final account =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      expect(account, isNull);

      final activities = await db.activityDao.getAllActivities();
      expect(activities.length, 1);
      expect(activities.first.title, '3Sum');
    });

    test('disconnect account with deleteImportedData removes imported data',
        () async {
      final now = DateTime(2026, 11, 20, 10);

      // Manual entry
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'manual-1',
          title: 'Manual Problem',
          platform: 'CodeChef',
          topic: 'Math',
          difficulty: 'Easy',
          completionDate: now,
          source: const Value('manual'),
        ),
      );

      // LeetCode imported entry
      final fakeSub = PlatformSubmission(
        id: 'lc-888',
        platform: 'leetcode',
        problemTitle: 'LeetCode Problem',
        problemSlug: 'leetcode-problem',
        difficulty: 'Medium',
        solvedAt: now,
      );

      final engine = SyncEngine(
        db: db,
        leetCodeClient: FakePlatformProvider(
          platformId: 'leetcode',
          submissions: [fakeSub],
        ),
        secureStore: FakeSecureStore(),
      );

      await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'coder',
      );

      var activities = await db.activityDao.getAllActivities();
      expect(activities.length, 2);

      // Disconnect with deleteImportedData: true
      await engine.disconnectAccount(
        platform: 'leetcode',
        deleteImportedData: true,
      );

      activities = await db.activityDao.getAllActivities();
      expect(activities.length, 1);
      expect(activities.first.title, 'Manual Problem',
          reason: 'Manual entries must never be deleted by account disconnect');
    });

    test(
        'deduplicates multiple accepted submissions for the same titleSlug and preserves first/latest accepted dates',
        () async {
      final firstDate = DateTime.utc(2026, 11, 18, 22, 30);
      final latestDate = DateTime.utc(2026, 11, 22, 9, 15);
      final sub1 = PlatformSubmission(
        id: 'sub-old',
        platform: 'leetcode',
        problemTitle: 'Two Sum',
        problemSlug: 'two-sum',
        problemNumber: '1',
        difficulty: 'Easy',
        solvedAt: firstDate,
      );
      final sub2 = PlatformSubmission(
        id: 'sub-new',
        platform: 'leetcode',
        problemTitle: 'Two Sum',
        problemSlug: 'two-sum',
        problemNumber: '1',
        difficulty: 'Easy',
        solvedAt: latestDate,
      );

      final engine = SyncEngine(
        db: db,
        leetCodeClient: FakePlatformProvider(
          platformId: 'leetcode',
          submissions: [sub2, sub1],
        ),
        secureStore: fakeSecureStore,
      );

      final firstSync = await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'coder',
      );
      expect(firstSync.success, isTrue);
      expect(firstSync.importedCount, 1);

      final activities = await db.activityDao.getAllActivities();
      expect(activities.length, 1);
      expect(activities.first.source, 'synced');
      expect(activities.first.externalId, 'sub-new');
      expect(activities.first.firstAcceptedAt, firstDate.toLocal());
      expect(activities.first.solvedAt, latestDate.toLocal());

      final account =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      expect(account?.lastSyncedSubmissionId, 'sub-new');
      expect(account?.lastSyncAddedCount, 1);

      // Re-sync is idempotent and inserts 0 duplicates
      final secondSync = await engine.syncAccount(platform: 'leetcode');
      expect(secondSync.success, isTrue);
      expect(secondSync.importedCount, 0);
      expect((await db.activityDao.getAllActivities()).length, 1);
    });

    test(
        'records friendly private-profile notice when totalSolved > 0 and recent list empty',
        () async {
      final engine = SyncEngine(
        db: db,
        leetCodeClient: _PrivateProfileFakeProvider(),
        secureStore: fakeSecureStore,
      );

      final result = await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'private_coder',
      );

      expect(result.success, isTrue);
      expect(result.importedCount, 0);
      expect(result.error, contains('private'));
    });

    test(
        'records friendly offline message instead of raw exception when LeetCode unreachable',
        () async {
      final engine = SyncEngine(
        db: db,
        leetCodeClient: _OfflineFakeProvider(),
        secureStore: fakeSecureStore,
      );

      final result = await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'coder',
      );

      expect(result.success, isFalse);
      expect(result.error, contains('Cannot reach LeetCode'));
    });

    test(
        'Step A2(h): stores solvedAt=null when unknown, counts in totals, excludes from streak/trends',
        () async {
      final unknownDateSub = PlatformSubmission(
        id: 'lc-unknown-date',
        platform: 'leetcode',
        problemTitle: 'Merge Intervals',
        problemSlug: 'merge-intervals',
        difficulty: 'Medium',
        solvedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );
      final datedSub = PlatformSubmission(
        id: 'lc-dated',
        platform: 'leetcode',
        problemTitle: 'Two Sum',
        problemSlug: 'two-sum',
        difficulty: 'Easy',
        solvedAt: DateTime.now(),
      );

      final engine = SyncEngine(
        db: db,
        leetCodeClient: FakePlatformProvider(
          platformId: 'leetcode',
          submissions: [unknownDateSub, datedSub],
        ),
        secureStore: fakeSecureStore,
      );

      final res = await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'Kamalesh57',
      );
      expect(res.success, isTrue);
      expect(res.importedCount, 2);

      final rows = await db.activityDao.getAllActivities();
      expect(rows.length, 2);
      final unknownRow = rows.firstWhere((r) => r.slug == 'merge-intervals');
      expect(unknownRow.solvedAt, isNull);

      final stats = computeStatsFromActivities(rows, now: DateTime.now());
      expect(stats.totalSolved, 2);
      expect(stats.easyCount, 1);
      expect(stats.mediumCount, 1);
      expect(stats.datesWithSolves.length, 1);
      expect(stats.currentStreak, 1);
    });

    test(
        'Step A2(h): soft-deletes unmatched synced LeetCode rows to tombstones with reason while keeping manual solves',
        () async {
      final now = DateTime(2026, 11, 20, 10);
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'manual-keep',
          title: 'Manual Custom Problem',
          platform: 'LeetCode',
          topic: 'DP',
          difficulty: 'Hard',
          completionDate: now,
          source: const Value('manual'),
          slug: const Value('manual-custom'),
        ),
      );

      final engineOld = SyncEngine(
        db: db,
        leetCodeClient: FakePlatformProvider(
          platformId: 'leetcode',
          submissions: [
            PlatformSubmission(
              id: 'old-1',
              platform: 'leetcode',
              problemTitle: 'Old Problem',
              problemSlug: 'old-problem',
              difficulty: 'Easy',
              solvedAt: now,
            ),
          ],
        ),
        secureStore: fakeSecureStore,
      );

      await engineOld.connectAndInitialImport(
        platform: 'leetcode',
        username: 'old_user',
      );
      expect((await db.activityDao.getAllActivities()).length, 2);

      final engineNew = SyncEngine(
        db: db,
        leetCodeClient: FakePlatformProvider(
          platformId: 'leetcode',
          submissions: [
            PlatformSubmission(
              id: 'new-1',
              platform: 'leetcode',
              problemTitle: 'Two Sum',
              problemSlug: 'two-sum',
              difficulty: 'Easy',
              solvedAt: now,
            ),
          ],
        ),
        secureStore: fakeSecureStore,
      );

      // Switching username triggers full unmatched reconciliation.
      await engineNew.connectAndInitialImport(
        platform: 'leetcode',
        username: 'Kamalesh57',
      );

      final remaining = await db.activityDao.getAllActivities();
      expect(remaining.any((a) => a.id == 'manual-keep'), isTrue,
          reason: 'Manual solves must stay untouched');
      expect(remaining.any((a) => a.slug == 'two-sum'), isTrue);
      expect(remaining.any((a) => a.slug == 'old-problem'), isFalse);

      final undoService = UndoService(db);
      final deleted = await undoService.getRecentlyDeleted();
      expect(deleted.length, 1);
      expect(deleted.first.slug, 'old-problem');
      expect(deleted.first.reason, 'Not found on your LeetCode account');

      // Restore puts the activity back cleanly.
      final restored = await undoService.restore(deleted.first.id);
      expect(restored, isTrue);
      final afterRestore = await db.activityDao.getAllActivities();
      expect(afterRestore.any((a) => a.slug == 'old-problem'), isTrue);
    });

    test(
        'merges by problem slug, preserves manual notes and original solve date, and recalculates cleanly',
        () async {
      final originalDate = DateTime(2026, 5, 10, 14, 0);
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'manual-1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 5, 10),
          slug: const Value('two-sum'),
          source: const Value('manual'),
          notes: const Value('My manual approach notes'),
        ),
      );

      final fakeProvider = FakePlatformProvider(
        platformId: 'leetcode',
        submissions: [
          PlatformSubmission(
            id: 'lc-501',
            platform: 'LeetCode',
            problemTitle: 'Two Sum',
            problemSlug: 'two-sum',
            problemNumber: '1',
            difficulty: 'Easy',
            solvedAt: originalDate,
            language: 'python3',
            solutionCode: 'class Solution: pass',
            notes: 'Imported submission notes should not clobber manual notes',
            problemUrl: 'https://leetcode.com/problems/two-sum/',
          ),
          PlatformSubmission(
            id: 'lc-502',
            platform: 'LeetCode',
            problemTitle: 'Two Sum',
            problemSlug: 'two-sum',
            problemNumber: '1',
            difficulty: 'Easy',
            solvedAt: DateTime(2026, 5, 12, 9, 0),
            language: 'cpp',
            solutionCode: 'class Solution {};',
            notes: 'Another language solve',
            problemUrl: 'https://leetcode.com/problems/two-sum/',
          ),
        ],
      );

      final engine = SyncEngine(
        db: db,
        leetCodeClient: fakeProvider,
        secureStore: fakeSecureStore,
      );

      await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'alex',
      );

      final all = await db.activityDao.getAllActivities();
      expect(all.length, 1);
      final entry = all.first;
      expect(entry.source, 'manual');
      expect(entry.notes, 'My manual approach notes');
      expect(entry.completionDate, DateTime(2026, 5, 10));
      expect(entry.solutionCode, 'class Solution {};');
    });
  });
}

class _PrivateProfileFakeProvider extends FakePlatformProvider {
  _PrivateProfileFakeProvider() : super(platformId: 'leetcode');

  @override
  Future<PlatformUserStats> fetchUserStats(String username,
      {String? operationId}) async {
    return PlatformUserStats(
      username: username,
      platform: 'LeetCode',
      totalSolved: 42,
      easySolved: 20,
      mediumSolved: 20,
      hardSolved: 2,
      currentStreak: 3,
      totalActiveDays: 10,
    );
  }
}

class _OfflineFakeProvider extends FakePlatformProvider {
  _OfflineFakeProvider() : super(platformId: 'leetcode');

  @override
  Future<bool> validateUser(String username, {String? operationId}) async {
    throw DioException(
      requestOptions: RequestOptions(path: '/graphql'),
      type: DioExceptionType.connectionError,
    );
  }
}
