import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/network/app_network_error.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:codeorbit/main.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _EmptySecureStore extends Fake implements SecureStore {
  @override
  Future<String?> getGitHubToken() async => null;

  @override
  Future<void> scrubLegacyLeetCodeSession() async {}
}

class _CountingCodeforcesProvider implements PlatformProvider {
  int calls = 0;
  Exception? errorToThrow;

  @override
  String get platformId => 'codeforces';

  @override
  Future<bool> validateUser(String username, {String? operationId}) async =>
      true;

  @override
  Future<PlatformUserStats> fetchUserStats(
    String username, {
    String? operationId,
  }) async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (errorToThrow != null) throw errorToThrow!;
    return PlatformUserStats(
      username: username,
      platform: 'Codeforces',
      totalSolved: 1,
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
  }) async =>
      {};

  @override
  Future<List<PlatformSubmission>> fetchRecentAcceptedSubmissions(
    String username, {
    int limit = 20,
    DateTime? since,
    String? operationId,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return [
      PlatformSubmission(
        id: 'cf-sub-1',
        platform: 'Codeforces',
        problemTitle: 'Watermelon',
        problemSlug: '4-a',
        difficulty: 'Easy',
        solvedAt: DateTime.utc(2026, 6, 1),
        problemUrl: 'https://codeforces.com/contest/4/problem/A',
      ),
    ];
  }

  @override
  Future<PlatformProblemDetail?> fetchProblemDetail(
    String problemSlugOrId, {
    String? operationId,
  }) async =>
      null;
}

void main() {
  group('Phase 5: Deduplicated Refresh & Error Classification', () {
    late AppDatabase db;
    late _CountingCodeforcesProvider provider;
    late _EmptySecureStore store;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      provider = _CountingCodeforcesProvider();
      store = _EmptySecureStore();

      await db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: 'codeforces',
          platform: 'codeforces',
          username: 'tester',
        ),
      );

      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          secureStoreProvider.overrideWithValue(store),
          syncEngineProvider.overrideWithValue(
            SyncEngine(
              db: db,
              codeforcesClient: provider,
              secureStore: store,
              undoService: UndoService(db),
            ),
          ),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test(
      '5 rapid refresh taps produce ONLY 1 network sync call, clear loader via finally, and advance lastSyncedAt on commit',
      () async {
        final coordinator = container.read(syncCoordinatorProvider);
        expect(container.read(lastSyncedAtProvider), isNull);

        final results = await Future.wait(
          List.generate(5, (_) => coordinator.refreshAllAndCheckStatus()),
        );

        expect(provider.calls, 1);
        for (final r in results) {
          expect(r.success, isTrue);
        }
        expect(container.read(isRefreshingProvider), isFalse);
        expect(container.read(lastSyncedAtProvider), isNotNull);
      },
    );

    test(
      'failed refresh does NOT advance lastSyncedAt, clears loader, and preserves typed non-internet error class',
      () async {
        final coordinator = container.read(syncCoordinatorProvider);
        provider.errorToThrow = DioException(
          requestOptions: RequestOptions(path: '/graphql'),
          response: Response(
            requestOptions: RequestOptions(path: '/graphql'),
            statusCode: 503,
          ),
          type: DioExceptionType.badResponse,
        );

        final res = await coordinator.refreshAllAndCheckStatus();
        expect(res.success, isFalse);
        expect(res.error, isA<ServerUnavailable>());
        expect(
          res.errorMessage?.toLowerCase().contains('internet'),
          isFalse,
        );
        expect(container.read(isRefreshingProvider), isFalse);
        expect(container.read(lastSyncedAtProvider), isNull);
      },
    );
  });
}
