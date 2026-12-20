import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_client.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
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
/// Enforces problem-level deduplication by `titleSlug`, local timezone storage,
/// incremental checkpoints, rate-limit backoff, and transparent error messaging.
class SyncEngine {
  SyncEngine({
    required AppDatabase db,
    PlatformProvider? leetCodeClient,
    PlatformProvider? leetCodeAuthClient,
    PlatformProvider? codeforcesClient,
    SecureStore? secureStore,
    UndoService? undoService,
  })  : _db = db,
        _leetCodeClient = leetCodeClient ?? LeetCodePublicClient(),
        _leetCodeAuthClient = leetCodeAuthClient ?? LeetCodeAuthClient(),
        _codeforcesClient = codeforcesClient ?? CodeforcesClient(),
        _secureStore = secureStore ?? SecureStore(),
        _undoService = undoService ?? UndoService(db);

  final AppDatabase _db;
  final PlatformProvider _leetCodeClient;
  final PlatformProvider _leetCodeAuthClient;
  final PlatformProvider _codeforcesClient;
  final SecureStore _secureStore;
  final UndoService _undoService;
  static const _uuid = Uuid();
  final Map<String, Future<({bool success, int importedCount, String? error})>>
      _inFlightSyncs = {};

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
          message: 'Checking $platform account...',
        ),
      );

      final isValid = await provider.validateUser(username, operationId: opId);
      if (!isValid) {
        return (
          success: false,
          importedCount: 0,
          durationMs: sw.elapsedMilliseconds,
          error: 'Username "$username" was not found on $platform.',
        );
      }

      PlatformUserStats? userStats;
      try {
        userStats = await provider.fetchUserStats(username, operationId: opId);
      } catch (_) {}

      final normalizedPlatform = platform.toLowerCase();
      final existingAccount = await _db.connectedAccountDao
          .getAccountByPlatform(normalizedPlatform);
      final usernameChanged = existingAccount != null &&
          existingAccount.username.trim().toLowerCase() !=
              username.trim().toLowerCase();

      await _db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: normalizedPlatform,
          platform: normalizedPlatform,
          username: username,
          mode: Value(mode),
          status: const Value('syncing'),
          lastSyncAt:
              usernameChanged ? const Value(null) : const Value.absent(),
          lastSyncedSubmissionId:
              usernameChanged ? const Value(null) : const Value.absent(),
          platformTotalSolved: Value(userStats?.totalSolved),
          platformEasyCount: Value(userStats?.easySolved),
          platformMediumCount: Value(userStats?.mediumSolved),
          platformHardCount: Value(userStats?.hardSolved),
          platformStreak: Value(userStats?.currentStreak),
          platformActiveDays: Value(userStats?.totalActiveDays),
        ),
      );

      final syncResult = await syncAccount(
        platform: platform,
        onProgress: onProgress,
        operationId: opId,
        reconcileUnmatched: usernameChanged,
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
      final friendly = platform.toLowerCase() == 'leetcode'
          ? LeetCodeErrorMapper.toFriendlyMessage(e)
          : 'Could not connect to $platform right now.';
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
        errorMessage: friendly,
      );
      return (
        success: false,
        importedCount: 0,
        durationMs: sw.elapsedMilliseconds,
        error: friendly,
      );
    }
  }

  /// Synchronizes accepted submissions incrementally for a connected platform.
  /// Guarded single-flight per platform so concurrent callers join cleanly.
  Future<({bool success, int importedCount, String? error})> syncAccount({
    required String platform,
    void Function(SyncProgress progress)? onProgress,
    String? operationId,
    bool reconcileUnmatched = false,
  }) {
    final normalizedPlatform = platform.toLowerCase();
    final existing = _inFlightSyncs[normalizedPlatform];
    if (existing != null) return existing;

    final future = _syncAccountInternal(
      platform: platform,
      onProgress: onProgress,
      operationId: operationId,
      reconcileUnmatched: reconcileUnmatched,
    ).whenComplete(() {
      _inFlightSyncs.remove(normalizedPlatform);
    });
    _inFlightSyncs[normalizedPlatform] = future;
    return future;
  }

  Future<({bool success, int importedCount, String? error})>
      _syncAccountInternal({
    required String platform,
    void Function(SyncProgress progress)? onProgress,
    String? operationId,
    bool reconcileUnmatched = false,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final normalizedPlatform = platform.toLowerCase();
    final account =
        await _db.connectedAccountDao.getAccountByPlatform(normalizedPlatform);
    if (account == null) {
      return (success: false, importedCount: 0, error: 'Account not connected');
    }

    try {
      await _db.connectedAccountDao.updateSyncStatus(
        platform: normalizedPlatform,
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
      } catch (e) {
        if (normalizedPlatform == 'leetcode' && e is! FormatException) {
          rethrow;
        }
      }

      // Authenticated LeetCode full reconciliation fetches without since cutoff so full solved set is seen.
      final useFullLeetCodeFetch = normalizedPlatform == 'leetcode' &&
          (account.mode == 'authenticated' || reconcileUnmatched);
      final remoteSubs = await provider.fetchRecentAcceptedSubmissions(
        account.username,
        limit: useFullLeetCodeFetch ? 2000 : 100,
        since: useFullLeetCodeFetch ? null : account.lastSyncAt,
        operationId: opId,
      );

      // Process oldest-to-newest within incremental window so latest timestamp wins cleanly.
      final chronologicalSubs = List<PlatformSubmission>.from(remoteSubs)
        ..sort((a, b) => a.solvedAt.compareTo(b.solvedAt));

      final workingActivities =
          List<ActivityEntry>.from(await _db.activityDao.getAllActivities());
      final detailCache = <String, PlatformProblemDetail?>{};
      var importedDelta = 0;
      String? newestSubmissionId = account.lastSyncedSubmissionId;

      if (chronologicalSubs.isNotEmpty) {
        newestSubmissionId = chronologicalSubs.last.id;
      }

      final total = chronologicalSubs.length;
      for (var i = 0; i < total; i++) {
        final sub = chronologicalSubs[i];

        if (account.lastSyncedSubmissionId != null &&
            sub.id == account.lastSyncedSubmissionId) {
          continue;
        }

        onProgress?.call(
          SyncProgress(
            platform: platform,
            stage: 'processing',
            itemsProcessed: i + 1,
            totalItems: total,
            message: 'Syncing ${sub.problemTitle}...',
          ),
        );

        // Respect tombstones so user-deleted solves stay deleted.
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
            continue;
          }
        } catch (_) {}

        final evaluation = ActivityDeduplicator.evaluate(
          existingActivities: workingActivities,
          platform: sub.platform,
          externalId: sub.id,
          slug: sub.problemSlug,
          solvedAt: sub.solvedAt,
        );

        Future<PlatformProblemDetail?> loadDetail() async {
          if (normalizedPlatform != 'leetcode' || sub.problemSlug.isEmpty) {
            return null;
          }
          if (detailCache.containsKey(sub.problemSlug)) {
            return detailCache[sub.problemSlug];
          }
          final fetched = await provider.fetchProblemDetail(
            sub.problemSlug,
            operationId: opId,
          );
          detailCache[sub.problemSlug] = fetched;
          return fetched;
        }

        switch (evaluation.action) {
          case DeduplicationAction.skipDuplicate:
            break;

          case DeduplicationAction.mergeWithManual:
          case DeduplicationAction.updateSynced:
            final matched = evaluation.matchedEntry!;
            final incomingHasDate =
                sub.solvedAt.millisecondsSinceEpoch > 86400000;
            final existingHasDate =
                matched.completionDate.millisecondsSinceEpoch > 86400000 ||
                    (matched.solvedAt != null &&
                        matched.solvedAt!.millisecondsSinceEpoch > 86400000);
            final existingFirst = matched.firstAcceptedAt ??
                (existingHasDate ? matched.completionDate : null);
            final existingLatest = matched.solvedAt ??
                (existingHasDate ? matched.completionDate : null);
            final incomingLocal = sub.solvedAt.toLocal();

            final DateTime? firstAccepted;
            final DateTime? latestAccepted;
            if (incomingHasDate &&
                existingFirst != null &&
                existingLatest != null) {
              firstAccepted = incomingLocal.isBefore(existingFirst.toLocal())
                  ? incomingLocal
                  : existingFirst.toLocal();
              latestAccepted = incomingLocal.isAfter(existingLatest.toLocal())
                  ? incomingLocal
                  : existingLatest.toLocal();
            } else if (incomingHasDate) {
              firstAccepted = incomingLocal;
              latestAccepted = incomingLocal;
            } else {
              firstAccepted = existingFirst?.toLocal();
              latestAccepted = existingLatest?.toLocal();
            }

            final detail = (matched.difficulty == 'Unknown' ||
                    matched.tags == null ||
                    matched.problemNumber == null)
                ? await loadDetail()
                : null;

            final hasNewCode =
                sub.solutionCode != null && sub.solutionCode!.trim().isNotEmpty;
            await _db.activityDao.updateActivity(
              ActivitiesCompanion(
                id: Value(matched.id),
                source: Value(
                    evaluation.action == DeduplicationAction.mergeWithManual
                        ? matched.source
                        : 'synced'),
                externalId: Value(sub.id),
                slug: Value(sub.problemSlug),
                problemNumber: detail?.problemNumber != null &&
                        detail!.problemNumber.isNotEmpty
                    ? Value(detail.problemNumber)
                    : const Value.absent(),
                difficulty: detail != null
                    ? Value(detail.difficulty)
                    : (sub.difficulty.isNotEmpty &&
                            matched.difficulty == 'Unknown'
                        ? Value(sub.difficulty)
                        : const Value.absent()),
                firstAcceptedAt: firstAccepted != null
                    ? Value(firstAccepted)
                    : const Value.absent(),
                solvedAt: latestAccepted != null
                    ? Value(latestAccepted)
                    : const Value.absent(),
                completionDate: firstAccepted != null && !existingHasDate
                    ? Value(DateTime(firstAccepted.year, firstAccepted.month,
                        firstAccepted.day))
                    : const Value.absent(),
                language: sub.language != null
                    ? Value(sub.language)
                    : const Value.absent(),
                runtimeMs: sub.runtimeMs != null
                    ? Value(sub.runtimeMs)
                    : const Value.absent(),
                memoryBytes: sub.memoryBytes != null
                    ? Value(sub.memoryBytes)
                    : const Value.absent(),
                solutionCode:
                    hasNewCode ? Value(sub.solutionCode) : const Value.absent(),
                githubSyncState:
                    hasNewCode && matched.githubSyncState != 'synced'
                        ? const Value('pending')
                        : const Value.absent(),
              ),
              operationId: opId,
            );

            // Refresh working entry so same-batch re-solves also stay deduplicated.
            final idx = workingActivities.indexWhere((a) => a.id == matched.id);
            if (idx >= 0) {
              workingActivities[idx] = matched.copyWith(
                externalId: Value(sub.id),
                slug: Value(sub.problemSlug),
                firstAcceptedAt: Value(firstAccepted),
                solvedAt: Value(latestAccepted),
              );
            }

            if (evaluation.action == DeduplicationAction.mergeWithManual) {
              importedDelta++;
            }

          case DeduplicationAction.insertNew:
            ActivitiesCompanion companion;
            if (normalizedPlatform == 'leetcode') {
              final detail = await loadDetail();
              companion = LeetCodeMapper.toActivityCompanion(
                sub,
                detail: detail,
                firstAcceptedAt: sub.solvedAt,
                latestAcceptedAt: sub.solvedAt,
              );
            } else {
              companion = CodeforcesMapper.toActivityCompanion(sub);
            }

            await _db.activityDao.insertActivity(companion, operationId: opId);
            final inserted =
                await _db.activityDao.getActivityById(companion.id.value);
            if (inserted != null) {
              workingActivities.add(inserted);
            }
            importedDelta++;
        }
      }

      // Soft-delete unmatched synced LeetCode rows into tombstones when full history
      // was fetched, user switched username, or LeetCode reports 0 solved.
      final isCompleteLeetCodeSync = normalizedPlatform == 'leetcode' &&
          (reconcileUnmatched ||
              (userStats != null && userStats.totalSolved == 0) ||
              (provider is LeetCodeAuthClient &&
                  provider.lastFetchWasCompleteHistory));
      if (isCompleteLeetCodeSync) {
        final fetchedSlugs = remoteSubs
            .map(
              (s) => ActivityDeduplicator.normalizeSlug(
                s.problemSlug.isNotEmpty ? s.problemSlug : s.problemTitle,
              ),
            )
            .where((s) => s.isNotEmpty)
            .toSet();

        for (final row in List<ActivityEntry>.from(workingActivities)) {
          final isLeetCodeSynced = row.platform.toLowerCase() == 'leetcode' &&
              (row.source.toLowerCase() == 'synced' ||
                  row.source.toLowerCase() == 'leetcode');
          if (!isLeetCodeSynced) continue; // Manual solves stay untouched
          final rowSlug = ActivityDeduplicator.normalizeSlug(
            (row.slug != null && row.slug!.trim().isNotEmpty)
                ? row.slug!
                : row.title,
          );
          if (!fetchedSlugs.contains(rowSlug)) {
            await _undoService.softDeleteActivity(
              row,
              reason: 'Not found on your LeetCode account',
            );
            workingActivities.removeWhere((a) => a.id == row.id);
          }
        }
      }

      final privateNotice = (normalizedPlatform == 'leetcode' &&
              account.mode == 'public' &&
              userStats != null &&
              userStats.totalSolved > 0 &&
              remoteSubs.isEmpty &&
              account.importedCount == 0)
          ? 'This LeetCode profile may be private or has no recent public accepted solves.'
          : null;

      final actualPlatformSyncedCount = workingActivities.where((a) {
        final matchesPlatform = a.platform.toLowerCase() == normalizedPlatform;
        final isSynced = a.source.toLowerCase() == 'synced' ||
            a.source.toLowerCase() == normalizedPlatform;
        return matchesPlatform && isSynced;
      }).length;

      await (_db.update(_db.connectedAccounts)
            ..where((t) => t.platform.equals(normalizedPlatform)))
          .write(
        ConnectedAccountsCompanion(
          status: const Value('connected'),
          lastSyncAt: Value(DateTime.now()),
          lastSyncedSubmissionId: newestSubmissionId != null
              ? Value(newestSubmissionId)
              : const Value.absent(),
          lastSyncAddedCount: Value(importedDelta),
          importedCount: Value(actualPlatformSyncedCount),
          lastErrorCode:
              Value(privateNotice != null ? 'PRIVATE_PROFILE' : null),
          lastErrorMessage: Value(privateNotice),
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

      return (
        success: true,
        importedCount: importedDelta,
        error: privateNotice
      );
    } catch (e, stack) {
      final friendly = normalizedPlatform == 'leetcode'
          ? LeetCodeErrorMapper.toFriendlyMessage(e)
          : 'Could not sync $platform right now. Will retry.';
      AppLogger.instance.error(
        'sync_account_failed',
        operationId: opId,
        feature: 'sync_engine',
        error: e,
        stackTrace: stack,
      );

      await _db.connectedAccountDao.updateSyncStatus(
        platform: normalizedPlatform,
        status: 'needs_attention',
        errorCode: 'SYNC_ERROR',
        errorMessage: friendly,
      );

      return (success: false, importedCount: 0, error: friendly);
    }
  }

  /// Disconnects account and optionally deletes all data imported from that platform.
  Future<void> disconnectAccount({
    required String platform,
    required bool deleteImportedData,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final normalized = platform.toLowerCase();
    AppLogger.instance.info(
      'disconnect_account',
      operationId: opId,
      feature: 'sync_engine',
      message: 'Disconnecting $platform, deleteData: $deleteImportedData',
    );

    await _db.connectedAccountDao.deleteAccount(normalized);

    if (normalized == 'leetcode') {
      await _secureStore.deleteLeetCodeSession();
    }

    if (deleteImportedData) {
      final entries = await _db.activityDao.getAllActivities();
      for (final entry in entries) {
        final matchesPlatform = entry.platform.toLowerCase() == normalized;
        final isImportedSource = entry.source.toLowerCase() == 'synced' ||
            entry.source.toLowerCase() == normalized;
        if (matchesPlatform && isImportedSource) {
          await _db.activityDao.deleteActivity(entry.id, operationId: opId);
        }
      }
    }
  }
}
