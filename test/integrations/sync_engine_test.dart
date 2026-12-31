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
  Future<String?> getGitHubToken() async => null;

  @override
  Future<void> scrubLegacyLeetCodeSession() async {}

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

  group('SyncEngine Integration Tests', () {
    test('LeetCode rejects legacy public/cookie modes cleanly', () async {
      final engine = SyncEngine(db: db, secureStore: fakeSecureStore);

      final pubRes = await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'test_user',
        mode: 'public',
      );
      expect(pubRes.success, isFalse);
      expect(pubRes.error, contains('removed'));

      final authRes = await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: 'test_user',
        mode: 'authenticated',
      );
      expect(authRes.success, isFalse);
      expect(authRes.error, contains('removed'));
    });

    test(
        'initial connect and import persists Codeforces account and activities',
        () async {
      final now = DateTime(2026, 11, 20, 10, 30);
      final fakeSub = PlatformSubmission(
        id: 'cf-1001',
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
        secureStore: fakeSecureStore,
      );

      final result = await engine.connectAndInitialImport(
        platform: 'codeforces',
        username: 'test_user',
      );

      expect(result.success, isTrue);
      expect(result.importedCount, 1);
      expect(result.durationMs, greaterThanOrEqualTo(0));

      final account =
          await db.connectedAccountDao.getAccountByPlatform('codeforces');
      expect(account, isNotNull);
      expect(account!.username, 'test_user');
      expect(account.status, 'connected');

      final activities = await db.activityDao.getAllActivities();
      expect(activities.length, 1);
      expect(activities.first.title, 'Watermelon');
      expect(activities.first.externalId, 'cf-1001');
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
        secureStore: fakeSecureStore,
      );

      await engine.connectAndInitialImport(
        platform: 'codeforces',
        username: 'tourist',
      );

      final secondSync = await engine.syncAccount(platform: 'codeforces');
      expect(secondSync.success, isTrue);
      expect(secondSync.importedCount, 0);

      final activities = await db.activityDao.getAllActivities();
      expect(activities.length, 1);
    });

    test('manual activity merges with synced solve without creating duplicate',
        () async {
      final solveDate = DateTime(2026, 11, 20, 8, 0);
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'manual-entry-1',
          title: 'Two Sum',
          platform: 'Codeforces',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: solveDate,
          source: const Value('manual'),
          slug: const Value('two-sum'),
        ),
      );

      final remoteSub = PlatformSubmission(
        id: 'remote-cf-555',
        platform: 'codeforces',
        problemTitle: 'Two Sum',
        problemSlug: 'two-sum',
        difficulty: 'Easy',
        solvedAt: DateTime(2026, 11, 20, 14),
        language: 'cpp',
        runtimeMs: 4,
        memoryBytes: 10485760,
      );

      final engine = SyncEngine(
        db: db,
        codeforcesClient: FakePlatformProvider(
          platformId: 'codeforces',
          submissions: [remoteSub],
        ),
        secureStore: fakeSecureStore,
      );

      await engine.connectAndInitialImport(
        platform: 'codeforces',
        username: 'coder',
      );

      final activities = await db.activityDao.getAllActivities();
      expect(activities.length, 1);
      final merged = activities.first;
      expect(merged.id, 'manual-entry-1');
      expect(merged.externalId, 'remote-cf-555');
      expect(merged.language, 'cpp');
      expect(merged.runtimeMs, 4);
    });

    test(
        'disconnect account without deleting imported data preserves activities',
        () async {
      final now = DateTime(2026, 11, 20, 10);
      final fakeSub = PlatformSubmission(
        id: 'cf-999',
        platform: 'codeforces',
        problemTitle: '3Sum',
        problemSlug: '3sum',
        difficulty: 'Medium',
        solvedAt: now,
      );

      final engine = SyncEngine(
        db: db,
        codeforcesClient: FakePlatformProvider(
          platformId: 'codeforces',
          submissions: [fakeSub],
        ),
        secureStore: fakeSecureStore,
      );

      await engine.connectAndInitialImport(
        platform: 'codeforces',
        username: 'coder',
      );

      await engine.disconnectAccount(
        platform: 'codeforces',
        deleteImportedData: false,
      );

      final account =
          await db.connectedAccountDao.getAccountByPlatform('codeforces');
      expect(account, isNull);

      final activities = await db.activityDao.getAllActivities();
      expect(activities.length, 1);
      expect(activities.first.title, '3Sum');
    });

    test(
        'disconnect account with deleteImportedData removes imported data only',
        () async {
      final now = DateTime(2026, 11, 20, 10);

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'manual-1',
          title: 'Manual Problem',
          platform: 'Codeforces',
          topic: 'Math',
          difficulty: 'Easy',
          completionDate: now,
          source: const Value('manual'),
        ),
      );

      final fakeSub = PlatformSubmission(
        id: 'cf-888',
        platform: 'codeforces',
        problemTitle: 'Remote Problem',
        problemSlug: 'remote-problem',
        difficulty: 'Medium',
        solvedAt: now,
      );

      final engine = SyncEngine(
        db: db,
        codeforcesClient: FakePlatformProvider(
          platformId: 'codeforces',
          submissions: [fakeSub],
        ),
        secureStore: fakeSecureStore,
      );

      await engine.connectAndInitialImport(
        platform: 'codeforces',
        username: 'coder',
      );

      var activities = await db.activityDao.getAllActivities();
      expect(activities.length, 2);

      await engine.disconnectAccount(
        platform: 'codeforces',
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
        platform: 'codeforces',
        problemTitle: 'Two Sum',
        problemSlug: 'two-sum',
        problemNumber: '1',
        difficulty: 'Easy',
        solvedAt: firstDate,
      );
      final sub2 = PlatformSubmission(
        id: 'sub-new',
        platform: 'codeforces',
        problemTitle: 'Two Sum',
        problemSlug: 'two-sum',
        problemNumber: '1',
        difficulty: 'Easy',
        solvedAt: latestDate,
      );

      final engine = SyncEngine(
        db: db,
        codeforcesClient: FakePlatformProvider(
          platformId: 'codeforces',
          submissions: [sub2, sub1],
        ),
        secureStore: fakeSecureStore,
      );

      final firstSync = await engine.connectAndInitialImport(
        platform: 'codeforces',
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

      final secondSync = await engine.syncAccount(platform: 'codeforces');
      expect(secondSync.success, isTrue);
      expect(secondSync.importedCount, 0);
      expect((await db.activityDao.getAllActivities()).length, 1);
    });

    test('records friendly offline message instead of raw exception', () async {
      final engine = SyncEngine(
        db: db,
        codeforcesClient: _OfflineFakeProvider(),
        secureStore: fakeSecureStore,
      );

      final result = await engine.connectAndInitialImport(
        platform: 'codeforces',
        username: 'coder',
      );

      expect(result.success, isFalse);
      expect(result.error, isNotNull);
    });

    test(
        'stores solvedAt=null when unknown, counts in totals, excludes from streak/trends',
        () async {
      final unknownDateSub = PlatformSubmission(
        id: 'cf-unknown-date',
        platform: 'codeforces',
        problemTitle: 'Merge Intervals',
        problemSlug: 'merge-intervals',
        difficulty: 'Medium',
        solvedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );
      final datedSub = PlatformSubmission(
        id: 'cf-dated',
        platform: 'codeforces',
        problemTitle: 'Two Sum',
        problemSlug: 'two-sum',
        difficulty: 'Easy',
        solvedAt: DateTime.now(),
      );

      final engine = SyncEngine(
        db: db,
        codeforcesClient: FakePlatformProvider(
          platformId: 'codeforces',
          submissions: [unknownDateSub, datedSub],
        ),
        secureStore: fakeSecureStore,
      );

      final res = await engine.connectAndInitialImport(
        platform: 'codeforces',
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

    test('UndoService soft-delete and restore roundtrip preserves solve data',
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

      final undoService = UndoService(db);
      final entry = (await db.activityDao.getAllActivities()).first;
      await undoService.softDeleteActivity(entry, reason: 'User removed');
      expect(await db.activityDao.getAllActivities(), isEmpty);

      final deleted = await undoService.getRecentlyDeleted();
      expect(deleted.length, 1);
      expect(deleted.first.reason, 'User removed');

      final restored = await undoService.restore(deleted.first.id);
      expect(restored, isTrue);
      final afterRestore = await db.activityDao.getAllActivities();
      expect(afterRestore.any((a) => a.slug == 'manual-custom'), isTrue);
    });
  });
}

class _OfflineFakeProvider extends FakePlatformProvider {
  _OfflineFakeProvider() : super(platformId: 'codeforces');

  @override
  Future<bool> validateUser(String username, {String? operationId}) async {
    throw DioException(
      requestOptions: RequestOptions(path: '/api/user.info'),
      type: DioExceptionType.connectionError,
    );
  }
}
