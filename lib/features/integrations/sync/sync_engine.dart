import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_client.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/deduplicator.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Progress state emitted during synchronization.
class SyncProgress {
  const SyncProgress({
    required this.platform,
    required this.stage,
    required this.itemsProcessed,
    required this.totalItems,
    this.message,
  });

  final String platform;
  final String stage;
  final int itemsProcessed;
  final int totalItems;
  final String? message;
}

/// Orchestrates synchronization between remote platforms and local SQLite storage.
/// Enforces Idempotency (Bug-proofing 1), Accepted Only (Bug-proofing 2), and Merge Logic (Bug-proofing 8).
class SyncEngine {
  SyncEngine({
    required AppDatabase db,
    PlatformProvider? leetCodeClient,
    PlatformProvider? leetCodeAuthClient,
    PlatformProvider? codeforcesClient,
    SecureStore? secureStore,
  })  : _db = db,
        _leetCodeClient = leetCodeClient ?? LeetCodePublicClient(),
        _leetCodeAuthClient = leetCodeAuthClient ?? LeetCodeAuthClient(),
        _codeforcesClient = codeforcesClient ?? CodeforcesClient(),
        _secureStore = secureStore ?? SecureStore();

  final AppDatabase _db;
  final PlatformProvider _leetCodeClient;
  final PlatformProvider _leetCodeAuthClient;
  final PlatformProvider _codeforcesClient;
  final SecureStore _secureStore;
  static const _uuid = Uuid();

  PlatformProvider _getProvider(String platform, {String mode = 'public'}) {
    switch (platform.toLowerCase()) {
      case 'leetcode':
        if (mode.toLowerCase() == 'authenticated') {
          return _leetCodeAuthClient;
        }
        return _leetCodeClient;
      case 'codeforces':
        return _codeforcesClient;
      default:
        throw ArgumentError('Unsupported platform: $platform');
    }
  }

  /// Connects an account, validates the handle, runs the initial import, and updates storage.
  Future<({bool success, int importedCount, int durationMs, String? error})>
      connectAndInitialImport({
    required String platform,
    required String username,
    String mode = 'public',
    void Function(SyncProgress progress)? onProgress,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final sw = Stopwatch()..start();

    AppLogger.instance.info(
      'sync_connect_start',
      operationId: opId,
      feature: 'sync_engine',
      message: 'Connecting $platform account for $username in $mode mode.',
    );

    try {
      final provider = _getProvider(platform, mode: mode);
      onProgress?.call(
        SyncProgress(
          platform: platform,
          stage: 'validating',
          itemsProcessed: 0,
          totalItems: 0,
          message: 'Validating $platform handle...',
        ),
      );

      final isValid = await provider.validateUser(username, operationId: opId);
      if (!isValid) {
        return (
          success: false,
          importedCount: 0,
          durationMs: sw.elapsedMilliseconds,
          error: 'Username not found on $platform',
        );
      }

      PlatformUserStats? userStats;
      try {
        userStats = await provider.fetchUserStats(username, operationId: opId);
      } catch (_) {}

      // Upsert account record with platform-reported totals
      await _db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: platform.toLowerCase(),
          platform: platform.toLowerCase(),
          username: username,
          mode: Value(mode),
          status: const Value('syncing'),
          lastSyncAt: Value(DateTime.now()),
          platformTotalSolved: Value(userStats?.totalSolved),
          platformEasyCount: Value(userStats?.easySolved),
          platformMediumCount: Value(userStats?.mediumSolved),
          platformHardCount: Value(userStats?.hardSolved),
          platformStreak: Value(userStats?.currentStreak),
          platformActiveDays: Value(userStats?.totalActiveDays),
        ),
      );

      // Perform initial import
      final syncResult = await syncAccount(
        platform: platform,
        onProgress: onProgress,
        operationId: opId,
      );

      sw.stop();
      return (
        success: syncResult.success,
        importedCount: syncResult.importedCount,
        durationMs: sw.elapsedMilliseconds,
        error: syncResult.error,
      );
    } catch (e, stack) {
      sw.stop();
      AppLogger.instance.error(
        'sync_connect_failed',
        operationId: opId,
        feature: 'sync_engine',
        error: e,
        stackTrace: stack,
      );
      await _db.connectedAccountDao.updateSyncStatus(
        platform: platform.toLowerCase(),
        status: 'needs_attention',
        errorCode: 'CONNECT_FAILED',
        errorMessage: e.toString(),
      );
      return (
        success: false,
        importedCount: 0,
        durationMs: sw.elapsedMilliseconds,
        error: e.toString(),
      );
    }
  }

  /// Synchronizes submissions for a previously connected platform.
  Future<({bool success, int importedCount, String? error})> syncAccount({
    required String platform,
    void Function(SyncProgress progress)? onProgress,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final account = await _db.connectedAccountDao
        .getAccountByPlatform(platform.toLowerCase());
    if (account == null) {
      return (success: false, importedCount: 0, error: 'Account not connected');
    }

    try {
      await _db.connectedAccountDao.updateSyncStatus(
        platform: platform.toLowerCase(),
        status: 'syncing',
      );

      final provider = _getProvider(platform, mode: account.mode);
      onProgress?.call(
        SyncProgress(
          platform: platform,
          stage: 'fetching',
          itemsProcessed: 0,
          totalItems: 0,
          message: 'Fetching accepted solves...',
        ),
      );

      PlatformUserStats? userStats;
      try {
        userStats =
            await provider.fetchUserStats(account.username, operationId: opId);
      } catch (_) {}

      // Fetch remote submissions (since lastSyncAt for incremental sync)
      final remoteSubs = await provider.fetchRecentAcceptedSubmissions(
        account.username,
        limit: 100,
        operationId: opId,
      );

      final existingActivities = await _db.activityDao.getAllActivities();
      var importedDelta = 0;
      final total = remoteSubs.length;

      for (var i = 0; i < remoteSubs.length; i++) {
        final sub = remoteSubs[i];
        onProgress?.call(
          SyncProgress(
            platform: platform,
            stage: 'processing',
            itemsProcessed: i + 1,
            totalItems: total,
            message: 'Importing ${sub.problemTitle}...',
          ),
        );

        // Check if tombstoned by user
        try {
          final isTombstoned = await _db.customSelect(
            'SELECT id FROM tombstones WHERE platform = ? AND (external_id = ? OR slug = ?) LIMIT 1;',
            variables: [
              Variable.withString(sub.platform.toLowerCase()),
              Variable.withString(sub.id),
              Variable.withString(sub.problemSlug),
            ],
          ).get();
          if (isTombstoned.isNotEmpty) {
            continue; // Skip tombstoned items
          }
        } catch (_) {}

        final evaluation = ActivityDeduplicator.evaluate(
          existingActivities: existingActivities,
          platform: sub.platform,
          externalId: sub.id,
          slug: sub.problemSlug,
          solvedAt: sub.solvedAt,
        );

        switch (evaluation.action) {
          case DeduplicationAction.skipDuplicate:
            // Idempotent skip: zero duplicate entries created
            break;

          case DeduplicationAction.mergeWithManual:
            // Merge remote metadata into existing manual record without creating duplicate
            final matched = evaluation.matchedEntry!;
            await _db.activityDao.updateActivity(
              ActivitiesCompanion(
                id: Value(matched.id),
                externalId: Value(sub.id),
                slug: Value(sub.problemSlug),
                solvedAt: Value(sub.solvedAt),
                language: sub.language != null
                    ? Value(sub.language)
                    : const Value.absent(),
                runtimeMs: sub.runtimeMs != null
                    ? Value(sub.runtimeMs)
                    : const Value.absent(),
                memoryBytes: sub.memoryBytes != null
                    ? Value(sub.memoryBytes)
                    : const Value.absent(),
                githubSyncState: sub.solutionCode != null
                    ? const Value('pending')
                    : const Value('no_code'),
              ),
              operationId: opId,
            );
            importedDelta++;

          case DeduplicationAction.insertNew:
            // Insert fresh solve
            ActivitiesCompanion companion;
            if (platform.toLowerCase() == 'leetcode') {
              PlatformProblemDetail? detail;
              try {
                detail = await provider.fetchProblemDetail(
                  sub.problemSlug,
                  operationId: opId,
                );
              } catch (_) {
                // Non-fatal if statement detail fails
              }
              companion =
                  LeetCodeMapper.toActivityCompanion(sub, detail: detail);
            } else {
              companion = CodeforcesMapper.toActivityCompanion(sub);
            }

            await _db.activityDao.insertActivity(companion, operationId: opId);
            importedDelta++;
        }
      }

      await (_db.update(_db.connectedAccounts)
            ..where((t) => t.platform.equals(platform.toLowerCase())))
          .write(
        ConnectedAccountsCompanion(
          status: const Value('connected'),
          lastSyncAt: Value(DateTime.now()),
          importedCount: Value(account.importedCount + importedDelta),
          platformTotalSolved: userStats != null
              ? Value(userStats.totalSolved)
              : const Value.absent(),
          platformEasyCount: userStats != null
              ? Value(userStats.easySolved)
              : const Value.absent(),
          platformMediumCount: userStats != null
              ? Value(userStats.mediumSolved)
              : const Value.absent(),
          platformHardCount: userStats != null
              ? Value(userStats.hardSolved)
              : const Value.absent(),
          platformStreak: userStats != null
              ? Value(userStats.currentStreak)
              : const Value.absent(),
          platformActiveDays: userStats != null
              ? Value(userStats.totalActiveDays)
              : const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );

      return (success: true, importedCount: importedDelta, error: null);
    } catch (e, stack) {
      AppLogger.instance.error(
        'sync_account_failed',
        operationId: opId,
        feature: 'sync_engine',
        error: e,
        stackTrace: stack,
      );

      await _db.connectedAccountDao.updateSyncStatus(
        platform: platform.toLowerCase(),
        status: 'needs_attention',
        errorCode: 'SYNC_ERROR',
        errorMessage: e.toString(),
      );

      return (success: false, importedCount: 0, error: e.toString());
    }
  }

  /// Disconnects account and optionally deletes all data imported from that platform.
  Future<void> disconnectAccount({
    required String platform,
    required bool deleteImportedData,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    AppLogger.instance.info(
      'disconnect_account',
      operationId: opId,
      feature: 'sync_engine',
      message: 'Disconnecting $platform, deleteData: $deleteImportedData',
    );

    await _db.connectedAccountDao.deleteAccount(platform.toLowerCase());

    if (platform.toLowerCase() == 'leetcode') {
      await _secureStore.deleteLeetCodeSession();
    }

    if (deleteImportedData) {
      final entries = await _db.activityDao.getAllActivities();
      for (final entry in entries) {
        if (entry.source.toLowerCase() == platform.toLowerCase()) {
          await _db.activityDao.deleteActivity(entry.id, operationId: opId);
        }
      }
    }
  }
}
