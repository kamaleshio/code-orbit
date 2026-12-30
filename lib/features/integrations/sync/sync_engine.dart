import 'dart:async';
import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/core/network/api_client.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';
import 'package:codeorbit/features/integrations/data/codechef/codechef_client.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_client.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_mapper.dart';
import 'package:codeorbit/features/integrations/data/hackerrank/hackerrank_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/data/secure_store/session_wipe_service.dart';
import 'package:codeorbit/features/integrations/domain/deduplicator.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:dio/dio.dart';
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
    PlatformProvider? codeChefClient,
    PlatformProvider? hackerRankClient,
    SecureStore? secureStore,
    UndoService? undoService,
    CodeOrbitRepository? repository,
  })  : _db = db,
        _leetCodeClient = leetCodeClient ?? LeetCodePublicClient(),
        _leetCodeAuthClient = leetCodeAuthClient ?? LeetCodeAuthClient(),
        _codeforcesClient = codeforcesClient ?? CodeforcesClient(),
        _codeChefClient = codeChefClient ?? CodeChefClient(),
        _hackerRankClient = hackerRankClient ?? HackerRankClient(),
        _secureStore = secureStore ?? SecureStore(),
        _undoService = undoService ?? UndoService(db),
        _repo = repository ?? CodeOrbitRepository(db);

  final AppDatabase _db;
  final PlatformProvider _leetCodeClient;
  final PlatformProvider _leetCodeAuthClient;
  final PlatformProvider _codeforcesClient;
  final PlatformProvider _codeChefClient;
  final PlatformProvider _hackerRankClient;
  final SecureStore _secureStore;
  final UndoService _undoService;
  final CodeOrbitRepository _repo;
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
      case 'codechef':
        return _codeChefClient;
      case 'hackerrank':
        return _hackerRankClient;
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
          lastErrorCode: const Value(null),
          lastErrorMessage: const Value(null),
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
      if (userStats != null) {
        await _persistPlatformMeta(normalizedPlatform, userStats);
      }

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
    bool forceFullSync = false,
  }) {
    final normalizedPlatform = platform.toLowerCase();
    final existing = _inFlightSyncs[normalizedPlatform];
    if (existing != null) return existing;

    final future = _syncAccountInternal(
      platform: platform,
      onProgress: onProgress,
      operationId: operationId,
      reconcileUnmatched: reconcileUnmatched,
      forceFullSync: forceFullSync,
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
    bool forceFullSync = false,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final normalizedPlatform = platform.toLowerCase();
    final account =
        await _db.connectedAccountDao.getAccountByPlatform(normalizedPlatform);
    if (account == null) {
      return (success: false, importedCount: 0, error: 'Account not connected');
    }
    if (account.mode.toLowerCase() == 'manual_only') {
      return (success: true, importedCount: 0, error: null);
    }

    try {
      await _db.connectedAccountDao.updateSyncStatus(
        platform: normalizedPlatform,
        status: 'syncing',
        errorCode: null,
        errorMessage: null,
      );
      await _repo.recordSyncAttempt(
        source: normalizedPlatform,
        status: 'syncing',
        attemptAt: DateTime.now(),
      );

      final provider = _getProvider(platform, mode: account.mode);
      onProgress?.call(
        SyncProgress(
          platform: platform,
          stage: 'fetching',
          itemsProcessed: 0,
          totalItems: 0,
          message: 'Fetching $platform profile & solves...',
        ),
      );

      PlatformUserStats? userStats;
      try {
        userStats =
            await provider.fetchUserStats(account.username, operationId: opId);
        await _persistPlatformMeta(normalizedPlatform, userStats);
      } catch (e) {
        if ((normalizedPlatform == 'leetcode' ||
                normalizedPlatform == 'codechef' ||
                normalizedPlatform == 'hackerrank') &&
            e is! FormatException) {
          rethrow;
        }
      }

      // Authenticated LeetCode full reconciliation runs once per username/switch
      // (or when forced/incomplete), then switches to incremental since-cursor fetches.
      final fullDoneKey =
          'lc_full_history_done_${account.username.trim().toLowerCase()}';
      final fullDoneFlag =
          (await _db.foundationDao.getPreference(fullDoneKey)) == 'true';
      final useFullLeetCodeFetch = normalizedPlatform == 'leetcode' &&
          (forceFullSync ||
              reconcileUnmatched ||
              (account.mode == 'authenticated' && !fullDoneFlag));

      final workingActivities =
          List<ActivityEntry>.from(await _db.activityDao.getAllActivities());
      final detailCache = <String, PlatformProblemDetail?>{};
      var importedDelta = 0;
      var rawFetchedCount = 0;
      var uniqueTargetCount = 0;
      String? newestSubmissionId = account.lastSyncedSubmissionId;

      final effectiveSince =
          (!useFullLeetCodeFetch && account.lastSyncAt != null)
              ? account.lastSyncAt!.toUtc().subtract(const Duration(minutes: 5))
              : null;
      var hadDetailFetchFailure = false;

      final List<PlatformSubmission> remoteSubs;
      if (provider is LeetCodeAuthClient) {
        final validation = await provider.validateSession(operationId: opId);
        if (!validation.isValid) {
          provider.lastFetchWasCompleteHistory = false;
          if (validation.errorCode == 'SESSION_EXPIRED') {
            throw const LeetCodeSyncException(
              'Your LeetCode session expired. Sign in to LeetCode again — your imported solves are safe.',
              code: 'SESSION_EXPIRED',
            );
          }
          throw LeetCodeSyncException(
            validation.message ??
                'Could not reach LeetCode right now. Your session remains saved.',
            code: validation.errorCode ?? 'NETWORK_ERROR',
          );
        }

        final existingCodeByExtId = <String, ActivityEntry>{
          for (final a in workingActivities)
            if (a.platform.toLowerCase() == 'leetcode' &&
                a.externalId != null &&
                a.externalId!.isNotEmpty &&
                a.solutionCode != null &&
                a.solutionCode!.trim().isNotEmpty)
              a.externalId!: a,
        };

        final rawAccepted = await provider.fetchAllAcceptedSubmissions(
          maxPages: useFullLeetCodeFetch ? null : 10,
          pageSize: 20,
          since: effectiveSince,
          operationId: opId,
          onProgress: (count) {
            onProgress?.call(
              SyncProgress(
                platform: platform,
                stage: 'fetching',
                itemsProcessed: 0,
                totalItems: 0,
                message:
                    'Scanning LeetCode submissions ($count accepted found)...',
              ),
            );
          },
        );
        rawFetchedCount = rawAccepted.length;

        // Preserve every accepted attempt in practice_events without inflating unique solves.
        for (final rawSub in rawAccepted) {
          final eventKey = CanonicalProblemIdentity.computeKey(
            platform: normalizedPlatform,
            slug: rawSub.problemSlug,
            problemNumber: rawSub.problemNumber,
            url: rawSub.problemUrl,
            title: rawSub.problemTitle,
            externalId: rawSub.id,
          );
          await _db.foundationDao.recordPracticeEvent(
            PracticeEventsCompanion.insert(
              id: _uuid.v4(),
              canonicalKey: eventKey,
              platform: normalizedPlatform,
              externalSubmissionId: Value(rawSub.id),
              occurredAt: rawSub.solvedAt,
              language: Value(rawSub.language ?? 'unknown'),
              status: const Value('accepted'),
              runtimeMs: Value(rawSub.runtimeMs),
              memoryBytes: Value(rawSub.memoryBytes),
              source: const Value('leetcode_auth'),
            ),
          );
        }

        final deduped =
            LeetCodeAuthClient.deduplicateByProblemAndLanguage(rawAccepted);
        final targets = deduped.latestPerProblemAndLang;
        uniqueTargetCount = targets
            .map(
              (s) => CanonicalProblemIdentity.computeKey(
                platform: normalizedPlatform,
                slug: s.problemSlug,
                problemNumber: s.problemNumber,
                url: s.problemUrl,
                title: s.problemTitle,
                externalId: s.id,
              ),
            )
            .toSet()
            .length;
        final earliestBySlug = deduped.earliestSolvedAtBySlug;
        final enrichedList = <PlatformSubmission>[];
        final totalTargets = targets.length;

        for (var i = 0; i < totalTargets; i++) {
          final rawSub = targets[i];
          final slugKey = rawSub.problemSlug.trim().toLowerCase();
          final earliestAt = earliestBySlug[slugKey] ?? rawSub.solvedAt;

          onProgress?.call(
            SyncProgress(
              platform: platform,
              stage: 'processing',
              itemsProcessed: i + 1,
              totalItems: totalTargets,
              message: 'Importing ${rawSub.problemTitle}...',
            ),
          );

          final alreadyWithCode = existingCodeByExtId[rawSub.id];
          PlatformSubmission subToPersist;
          if (alreadyWithCode != null) {
            subToPersist = rawSub.copyWith(
              solutionCode: alreadyWithCode.solutionCode,
              language: alreadyWithCode.language ?? rawSub.language,
              runtimeMs: alreadyWithCode.runtimeMs ?? rawSub.runtimeMs,
              memoryBytes: alreadyWithCode.memoryBytes ?? rawSub.memoryBytes,
              notes: alreadyWithCode.notes ?? rawSub.notes,
            );
          } else {
            final subIdInt = int.tryParse(rawSub.id);
            if (subIdInt != null) {
              if (i > 0) {
                await Future<void>.delayed(const Duration(milliseconds: 200));
              }
              try {
                final details = await provider.fetchSubmissionDetails(
                  subIdInt,
                  operationId: opId,
                );
                subToPersist = rawSub.copyWith(
                  solutionCode: details.code,
                  language: details.language ?? rawSub.language,
                  runtimeMs: details.runtimeMs ?? rawSub.runtimeMs,
                  runtimePercentile: details.runtimePercentile,
                  memoryBytes: details.memoryBytes ?? rawSub.memoryBytes,
                  memoryPercentile: details.memoryPercentile,
                  tags: details.tags.isNotEmpty ? details.tags : rawSub.tags,
                  notes: details.notes ?? rawSub.notes,
                );
              } on LeetCodeSyncException {
                rethrow;
              } on DioException catch (e) {
                final status = e.response?.statusCode;
                if (status == 429 || status == 401 || status == 403) {
                  rethrow;
                }
                hadDetailFetchFailure = true;
                AppLogger.instance.warning(
                  'sync_submission_detail_transient_failure',
                  operationId: opId,
                  feature: 'sync_engine',
                  message:
                      'Skipping detail fetch for submission=$subIdInt (${LogRecord.describeErrorSafely(e)}).',
                );
                subToPersist = rawSub;
              } on FormatException catch (e) {
                hadDetailFetchFailure = true;
                AppLogger.instance.warning(
                  'sync_submission_detail_parse_failure',
                  operationId: opId,
                  feature: 'sync_engine',
                  message:
                      'Malformed detail response for submission=$subIdInt (${e.message}).',
                );
                subToPersist = rawSub;
              }
            } else {
              subToPersist = rawSub;
            }
          }

          enrichedList.add(subToPersist);
          final added = await _upsertSingleSubmission(
            sub: subToPersist,
            normalizedPlatform: normalizedPlatform,
            provider: provider,
            workingActivities: workingActivities,
            detailCache: detailCache,
            opId: opId,
            overrideFirstAccepted: earliestAt,
          );
          if (added) importedDelta++;

          // Incremental resume checkpoint every 10 problems so partial progress survives interruption.
          if ((i + 1) % 10 == 0 || i + 1 == totalTargets) {
            newestSubmissionId = subToPersist.id;
            await (_db.update(_db.connectedAccounts)
                  ..where((t) => t.platform.equals(normalizedPlatform)))
                .write(
              ConnectedAccountsCompanion(
                lastSyncedSubmissionId: Value(newestSubmissionId),
                importedCount: Value(
                  _countPlatformSyncedActivities(
                      workingActivities, normalizedPlatform),
                ),
                updatedAt: Value(DateTime.now()),
              ),
            );
          }
        }
        if (hadDetailFetchFailure) {
          provider.lastFetchWasCompleteHistory = false;
        }
        remoteSubs = enrichedList;
      } else {
        remoteSubs = await provider.fetchRecentAcceptedSubmissions(
          account.username,
          limit: useFullLeetCodeFetch ? 2000 : 100,
          since: effectiveSince,
          operationId: opId,
        );
        rawFetchedCount = remoteSubs.length;
        uniqueTargetCount = remoteSubs
            .map(
              (s) => CanonicalProblemIdentity.computeKey(
                platform: normalizedPlatform,
                slug: s.problemSlug,
                problemNumber: s.problemNumber,
                url: s.problemUrl,
                title: s.problemTitle,
                externalId: s.id,
              ),
            )
            .toSet()
            .length;

        // Process oldest-to-newest within incremental window so latest timestamp wins cleanly.
        final chronologicalSubs = List<PlatformSubmission>.from(remoteSubs)
          ..sort((a, b) => a.solvedAt.compareTo(b.solvedAt));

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

          final added = await _upsertSingleSubmission(
            sub: sub,
            normalizedPlatform: normalizedPlatform,
            provider: provider,
            workingActivities: workingActivities,
            detailCache: detailCache,
            opId: opId,
          );
          if (added) importedDelta++;
        }
      }

      // Soft-delete unmatched synced LeetCode rows into tombstones ONLY when
      // completeness of the fetched set is verified (never after partial/capped fetches).
      final providerProvesCompleteHistory = provider is LeetCodeAuthClient
          ? (provider.lastFetchWasCompleteHistory && !hadDetailFetchFailure)
          : provider is LeetCodePublicClient
              ? (!provider.lastPublicCapDetected &&
                  (userStats == null ||
                      remoteSubs.length >= userStats.totalSolved ||
                      userStats.totalSolved == 0))
              : (userStats == null ||
                  remoteSubs.length >= userStats.totalSolved ||
                  userStats.totalSolved == 0);
      final isCompleteLeetCodeSync = normalizedPlatform == 'leetcode' &&
          providerProvesCompleteHistory &&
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

      final actualPlatformSyncedCount = _countPlatformSyncedActivities(
        workingActivities,
        normalizedPlatform,
      );

      AppLogger.instance.info(
        'sync_reconcile_summary',
        operationId: opId,
        feature: 'sync_engine',
        message:
            'reconcile: fetched=$rawFetchedCount -> unique=$uniqueTargetCount -> stored=$importedDelta -> visible=$actualPlatformSyncedCount',
      );

      if (normalizedPlatform == 'leetcode' &&
          provider is LeetCodeAuthClient &&
          provider.lastFetchWasCompleteHistory) {
        await _db.foundationDao.setPreference(fullDoneKey, 'true');
      }

      final isPartialPlatform = normalizedPlatform == 'codechef' ||
          normalizedPlatform == 'hackerrank';
      final partialNotice = isPartialPlatform
          ? (normalizedPlatform == 'codechef'
              ? 'CodeChef profile stats synced. Full historical solve list & code require manual logging.'
              : 'HackerRank profile, badges & recent public challenges synced. Older solves & code require manual logging.')
          : null;
      final effectiveNotice = privateNotice ?? partialNotice;
      final completedStatus =
          isPartialPlatform ? 'partially_supported' : 'connected';

      final completedAt = DateTime.now();
      await (_db.update(_db.connectedAccounts)
            ..where((t) => t.platform.equals(normalizedPlatform)))
          .write(
        ConnectedAccountsCompanion(
          status: Value(completedStatus),
          lastSyncAt: Value(completedAt),
          lastSyncedSubmissionId: newestSubmissionId != null
              ? Value(newestSubmissionId)
              : const Value.absent(),
          lastSyncAddedCount: Value(importedDelta),
          importedCount: Value(actualPlatformSyncedCount),
          lastErrorCode:
              Value(privateNotice != null ? 'PRIVATE_PROFILE' : null),
          lastErrorMessage: Value(effectiveNotice),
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

      await _repo.recordSyncAttempt(
        source: normalizedPlatform,
        status: 'idle',
        attemptAt: completedAt,
        successAt: completedAt,
        cursor: newestSubmissionId,
      );

      return (
        success: true,
        importedCount: importedDelta,
        error: effectiveNotice
      );
    } catch (e, stack) {
      final classified = ApiClient.classifyError(e);
      final lcSyncCode = e is LeetCodeSyncException ? e.code : null;
      final isSessionExpired =
          normalizedPlatform == 'leetcode' && lcSyncCode == 'SESSION_EXPIRED';
      final isRateLimited = lcSyncCode == 'RATE_LIMITED' ||
          classified.errorClassName == 'RateLimitError';
      final isNetworkErr = lcSyncCode == 'NETWORK_ERROR' ||
          classified.errorClassName == 'NetworkFailure';
      if (isSessionExpired) {
        try {
          await _secureStore.deleteLeetCodeSession();
        } catch (_) {}
        try {
          await _db.foundationDao.insertSecurityAuditEvent(
            id: _uuid.v4(),
            eventType: 'auth_session_expired',
            feature: 'sync_engine',
            status: 'failure',
            metadata: {'platform': normalizedPlatform},
          );
        } catch (_) {}
      }
      final friendly = normalizedPlatform == 'leetcode'
          ? LeetCodeErrorMapper.toFriendlyMessage(e)
          : classified.userMessage;
      AppLogger.instance.error(
        'sync_account_failed',
        operationId: opId,
        feature: 'sync_engine',
        error: e,
        stackTrace: stack,
      );

      final failureStatus = isSessionExpired
          ? 'session_expired'
          : (isRateLimited
              ? 'rate_limited'
              : (isNetworkErr ? 'network_error' : 'sync_failed'));
      final failureCode = isSessionExpired
          ? 'SESSION_EXPIRED'
          : (isRateLimited
              ? 'RATE_LIMITED'
              : (isNetworkErr ? 'NETWORK_ERROR' : classified.errorClassName));

      await _db.connectedAccountDao.updateSyncStatus(
        platform: normalizedPlatform,
        status: failureStatus,
        errorCode: failureCode,
        errorMessage: friendly,
      );
      await _repo.recordSyncAttempt(
        source: normalizedPlatform,
        status: 'error',
        attemptAt: DateTime.now(),
        errorClass:
            isSessionExpired ? 'AuthFailure' : classified.errorClassName,
        errorMessage: friendly,
      );

      return (success: false, importedCount: 0, error: friendly);
    }
  }

  Future<void> _persistPlatformMeta(
    String normalizedPlatform,
    PlatformUserStats stats,
  ) async {
    try {
      final payload = jsonEncode({
        'rating': stats.rating,
        'rank': stats.rank,
        'totalSolved': stats.totalSolved,
        'topics': stats.topicCounts,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      await _db.foundationDao.setPreference(
        'platform_meta_$normalizedPlatform',
        payload,
      );
    } catch (_) {}
  }

  int _countPlatformSyncedActivities(
    List<ActivityEntry> list,
    String normalizedPlatform,
  ) {
    return list.where((a) {
      final matchesPlatform = a.platform.toLowerCase() == normalizedPlatform;
      final src = a.source.toLowerCase();
      final isSynced = src == 'synced' ||
          src == normalizedPlatform ||
          src == '${normalizedPlatform}_api' ||
          src == '${normalizedPlatform}_github';
      return matchesPlatform && isSynced;
    }).length;
  }

  Future<bool> _upsertSingleSubmission({
    required PlatformSubmission sub,
    required String normalizedPlatform,
    required PlatformProvider provider,
    required List<ActivityEntry> workingActivities,
    required Map<String, PlatformProblemDetail?> detailCache,
    required String opId,
    DateTime? overrideFirstAccepted,
  }) async {
    // Respect tombstones so user-deleted solves stay deleted.
    try {
      final cleanSlug = sub.problemSlug.trim();
      final isTombstoned = cleanSlug.isNotEmpty
          ? await _db.customSelect(
              'SELECT id FROM tombstones WHERE platform = ? AND (external_id = ? OR slug = ?) LIMIT 1;',
              variables: [
                Variable.withString(sub.platform.toLowerCase()),
                Variable.withString(sub.id),
                Variable.withString(cleanSlug),
              ],
            ).get()
          : await _db.customSelect(
              'SELECT id FROM tombstones WHERE platform = ? AND external_id = ? LIMIT 1;',
              variables: [
                Variable.withString(sub.platform.toLowerCase()),
                Variable.withString(sub.id),
              ],
            ).get();
      if (isTombstoned.isNotEmpty) {
        return false;
      }
    } catch (e) {
      AppLogger.instance.warning(
        'tombstone_lookup_failed',
        operationId: opId,
        feature: 'sync_engine',
        message:
            'Tombstone check failed (${LogRecord.describeErrorSafely(e)}).',
      );
    }

    final canonicalKey = CanonicalProblemIdentity.computeKey(
      platform: sub.platform,
      slug: sub.problemSlug,
      problemNumber: sub.problemNumber,
      url: sub.problemUrl,
      title: sub.problemTitle,
      externalId: sub.id,
    );

    final evaluation = ActivityDeduplicator.evaluate(
      existingActivities: workingActivities,
      platform: sub.platform,
      externalId: sub.id,
      slug: sub.problemSlug,
      solvedAt: sub.solvedAt,
      title: sub.problemTitle,
      problemNumber: sub.problemNumber,
      url: sub.problemUrl,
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

    Future<void> logPracticeEvent() {
      return _db.foundationDao.recordPracticeEvent(
        PracticeEventsCompanion.insert(
          id: _uuid.v4(),
          canonicalKey: canonicalKey,
          platform: normalizedPlatform,
          externalSubmissionId: Value(sub.id),
          occurredAt: sub.solvedAt,
          language: Value(sub.language ?? 'unknown'),
          status: const Value('accepted'),
          runtimeMs: Value(sub.runtimeMs),
          memoryBytes: Value(sub.memoryBytes),
          source: Value('${normalizedPlatform}_sync'),
        ),
      );
    }

    switch (evaluation.action) {
      case DeduplicationAction.skipDuplicate:
        // Still allow enriching notes/code if missing without duplicating row.
        await _db.transaction(() async {
          await logPracticeEvent();
          final matched = evaluation.matchedEntry;
          if (matched != null) {
            final missingNotes =
                matched.notes == null || matched.notes!.trim().isEmpty;
            final hasNotes = sub.notes != null && sub.notes!.trim().isNotEmpty;
            final missingCode = matched.solutionCode == null ||
                matched.solutionCode!.trim().isEmpty;
            final hasCode =
                sub.solutionCode != null && sub.solutionCode!.trim().isNotEmpty;
            if ((missingNotes && hasNotes) || (missingCode && hasCode)) {
              await _db.activityDao.updateActivity(
                ActivitiesCompanion(
                  id: Value(matched.id),
                  canonicalKey: Value(matched.canonicalKey ?? canonicalKey),
                  notes: (missingNotes && hasNotes)
                      ? Value(sub.notes!.trim())
                      : const Value.absent(),
                  solutionCode: (missingCode && hasCode)
                      ? Value(sub.solutionCode)
                      : const Value.absent(),
                  githubSyncState: (missingCode &&
                          hasCode &&
                          matched.githubSyncState != 'synced')
                      ? const Value('pending')
                      : const Value.absent(),
                ),
                operationId: opId,
              );
            }
          }
        });
        return false;

      case DeduplicationAction.mergeWithManual:
      case DeduplicationAction.updateSynced:
        final matched = evaluation.matchedEntry!;
        final incomingEarliest = overrideFirstAccepted ?? sub.solvedAt;
        final incomingHasDate = sub.solvedAt.millisecondsSinceEpoch > 86400000;
        final earliestHasDate =
            incomingEarliest.millisecondsSinceEpoch > 86400000;
        final existingHasDate =
            matched.completionDate.millisecondsSinceEpoch > 86400000 ||
                (matched.solvedAt != null &&
                    matched.solvedAt!.millisecondsSinceEpoch > 86400000);
        final existingFirst = matched.firstAcceptedAt ??
            (existingHasDate ? matched.completionDate : null);
        final existingLatest = matched.solvedAt ??
            (existingHasDate ? matched.completionDate : null);
        final incomingLocal = sub.solvedAt.toLocal();
        final incomingEarliestLocal = incomingEarliest.toLocal();

        final DateTime? firstAccepted;
        final DateTime? latestAccepted;
        if (earliestHasDate && existingFirst != null) {
          firstAccepted =
              incomingEarliestLocal.isBefore(existingFirst.toLocal())
                  ? incomingEarliestLocal
                  : existingFirst.toLocal();
        } else if (earliestHasDate) {
          firstAccepted = incomingEarliestLocal;
        } else {
          firstAccepted = existingFirst?.toLocal();
        }

        if (incomingHasDate && existingLatest != null) {
          latestAccepted = incomingLocal.isAfter(existingLatest.toLocal())
              ? incomingLocal
              : existingLatest.toLocal();
        } else if (incomingHasDate) {
          latestAccepted = incomingLocal;
        } else {
          latestAccepted = existingLatest?.toLocal();
        }

        final detail = (matched.difficulty == 'Unknown' ||
                matched.tags == null ||
                matched.problemNumber == null)
            ? await loadDetail()
            : null;

        final isManualSource = matched.source.toLowerCase() == 'manual';
        final existingHasCode = matched.solutionCode != null &&
            matched.solutionCode!.trim().isNotEmpty;
        final pid = detail?.problemNumber.isNotEmpty ?? false
            ? detail!.problemNumber
            : (matched.problemNumber != null &&
                    matched.problemNumber!.trim().isNotEmpty
                ? matched.problemNumber!.trim()
                : (sub.problemSlug.isNotEmpty ? sub.problemSlug : sub.id));
        final problemKey = '$normalizedPlatform::$pid';
        final normLang = (sub.language == null || sub.language!.trim().isEmpty)
            ? 'unknown'
            : sub.language!.trim().toLowerCase();

        var allowCodeUpdate = false;
        var preserveExistingNotes = true;
        final hasImportedNotes =
            sub.notes != null && sub.notes!.trim().isNotEmpty;

        await _db.transaction(() async {
          await logPracticeEvent();
          final existingSolve =
              await _db.foundationDao.getSolveRecord(problemKey, normLang);
          final allSolvesForProblem =
              await _db.foundationDao.getSolveRecordsForProblem(problemKey);
          final hasLocalEditedCode = existingSolve != null
              ? (existingSolve.codeLocallyEditedAt != null ||
                  existingSolve.codeSource == 'manual')
              : (allSolvesForProblem.isEmpty &&
                  isManualSource &&
                  existingHasCode);

          preserveExistingNotes = isManualSource ||
              (matched.notes != null && matched.notes!.trim().isNotEmpty);
          final hasNewCode =
              sub.solutionCode != null && sub.solutionCode!.trim().isNotEmpty;
          allowCodeUpdate = hasNewCode && !hasLocalEditedCode;

          if (allSolvesForProblem.isEmpty &&
              isManualSource &&
              existingHasCode) {
            await _repo.upsertProblemAndSolve(
              platform: normalizedPlatform,
              platformProblemId: pid,
              titleSlug: sub.problemSlug,
              title: matched.title,
              difficulty: matched.difficulty,
              url: matched.problemUrl,
              solvedAt: matched.solvedAt ?? matched.completionDate,
              language: matched.language,
              code: matched.solutionCode,
              notes: matched.notes,
              isManualEdit: true,
            );
          }

          await _db.activityDao.updateActivity(
            ActivitiesCompanion(
              id: Value(matched.id),
              source: Value(isManualSource ? matched.source : 'synced'),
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
              completionDate: !isManualSource && firstAccepted != null
                  ? Value(DateTime(
                      firstAccepted.year,
                      firstAccepted.month,
                      firstAccepted.day,
                    ))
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
              notes: (!preserveExistingNotes && hasImportedNotes)
                  ? Value(sub.notes!.trim())
                  : const Value.absent(),
              solutionCode: allowCodeUpdate
                  ? Value(sub.solutionCode)
                  : const Value.absent(),
              githubSyncState:
                  allowCodeUpdate && matched.githubSyncState != 'synced'
                      ? const Value('pending')
                      : const Value.absent(),
            ),
            operationId: opId,
          );

          await _repo.upsertProblemAndSolve(
            platform: normalizedPlatform,
            platformProblemId: detail?.problemNumber.isNotEmpty ?? false
                ? detail!.problemNumber
                : (sub.problemSlug.isNotEmpty ? sub.problemSlug : sub.id),
            titleSlug: sub.problemSlug,
            title: detail?.title.isNotEmpty ?? false
                ? detail!.title
                : sub.problemTitle,
            difficulty: detail?.difficulty ??
                (sub.difficulty.isEmpty ? matched.difficulty : sub.difficulty),
            topics: detail?.tags ?? sub.tags,
            url: sub.problemUrl,
            solvedAt: latestAccepted ?? sub.solvedAt,
            language: sub.language,
            code: allowCodeUpdate ? sub.solutionCode : null,
            codeSource: allowCodeUpdate ? 'remote' : 'none',
            notes: hasImportedNotes ? sub.notes!.trim() : null,
            runtimeMs: sub.runtimeMs,
            memoryBytes: sub.memoryBytes,
            isManualEdit: false,
          );
        });

        final idx = workingActivities.indexWhere((a) => a.id == matched.id);
        if (idx >= 0) {
          workingActivities[idx] = matched.copyWith(
            source: isManualSource ? matched.source : 'synced',
            externalId: Value(sub.id),
            slug: Value(sub.problemSlug),
            firstAcceptedAt: Value(firstAccepted),
            solvedAt: Value(latestAccepted),
            notes: (!preserveExistingNotes && hasImportedNotes)
                ? Value(sub.notes!.trim())
                : Value(matched.notes),
            solutionCode: allowCodeUpdate
                ? Value(sub.solutionCode)
                : Value(matched.solutionCode),
          );
        }

        return evaluation.action == DeduplicationAction.mergeWithManual;

      case DeduplicationAction.insertNew:
        final firstAt = overrideFirstAccepted ?? sub.solvedAt;
        ActivitiesCompanion companion;
        PlatformProblemDetail? detail;
        if (normalizedPlatform == 'leetcode') {
          detail = await loadDetail();
          companion = LeetCodeMapper.toActivityCompanion(
            sub,
            detail: detail,
            firstAcceptedAt: firstAt,
            latestAcceptedAt: sub.solvedAt,
          );
        } else {
          companion = CodeforcesMapper.toActivityCompanion(sub);
        }

        await _db.transaction(() async {
          await logPracticeEvent();
          await _db.activityDao.insertActivity(companion, operationId: opId);
          await _repo.upsertProblemAndSolve(
            platform: normalizedPlatform,
            platformProblemId: detail?.problemNumber.isNotEmpty ?? false
                ? detail!.problemNumber
                : (sub.problemSlug.isNotEmpty ? sub.problemSlug : sub.id),
            titleSlug: sub.problemSlug,
            title: detail?.title.isNotEmpty ?? false
                ? detail!.title
                : sub.problemTitle,
            difficulty: detail?.difficulty ??
                (sub.difficulty.isEmpty ? 'Unknown' : sub.difficulty),
            topics: detail?.tags ?? sub.tags,
            url: sub.problemUrl,
            solvedAt: sub.solvedAt,
            language: sub.language,
            code: sub.solutionCode,
            codeSource: (sub.solutionCode != null &&
                    sub.solutionCode!.trim().isNotEmpty)
                ? 'remote'
                : 'none',
            notes: sub.notes,
            runtimeMs: sub.runtimeMs,
            memoryBytes: sub.memoryBytes,
            isManualEdit: false,
          );
        });
        final inserted =
            await _db.activityDao.getActivityById(companion.id.value) ??
                await _db.activityDao.getActivityByCanonicalKey(canonicalKey);
        if (inserted != null) {
          final existingIdx =
              workingActivities.indexWhere((a) => a.id == inserted.id);
          if (existingIdx >= 0) {
            workingActivities[existingIdx] = inserted;
          } else {
            workingActivities.add(inserted);
            return true;
          }
        }
        return inserted == null;
    }
  }

  /// Clears only the stored LeetCode session cookies while keeping the account
  /// connected in public profile mode and preserving imported solves.
  Future<void> disconnectLeetCodeSession() async {
    await _secureStore.deleteLeetCodeSession();
    try {
      await SessionWipeService(secureStore: _secureStore).clearWebViewData();
    } catch (_) {}
    final existing =
        await _db.connectedAccountDao.getAccountByPlatform('leetcode');
    if (existing != null) {
      await (_db.update(_db.connectedAccounts)
            ..where((t) => t.platform.equals('leetcode')))
          .write(
        ConnectedAccountsCompanion(
          mode: const Value('public'),
          status: const Value('connected'),
          lastErrorCode: const Value(null),
          lastErrorMessage: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
    try {
      await _db.foundationDao.insertSecurityAuditEvent(
        id: _uuid.v4(),
        eventType: 'leetcode_session_disconnected',
        feature: 'sync_engine',
        status: 'success',
        metadata: {'mode_after': 'public'},
      );
    } catch (_) {}
  }

  /// Links a manual-tracking platform handle (e.g. CodeChef, HackerRank)
  /// without faking unsupported remote sync APIs.
  Future<({bool success, String? error})> connectManualProfile({
    required String platform,
    required String username,
    String status = 'linked',
    String? statusNote,
    String? operationId,
  }) async {
    final normalized = platform.trim().toLowerCase();
    final cleanHandle = username.trim();
    final opId = operationId ?? _uuid.v4();

    if (!RegExp(r'^[a-zA-Z0-9_.\-]{2,40}$').hasMatch(cleanHandle)) {
      return (
        success: false,
        error:
            'Enter a valid handle (2–40 characters: letters, numbers, _, ., -).',
      );
    }

    await _db.connectedAccountDao.upsertAccount(
      ConnectedAccountsCompanion(
        id: Value(normalized),
        platform: Value(normalized),
        username: Value(cleanHandle),
        mode: const Value('manual_only'),
        status: Value(status),
        lastErrorCode: const Value(null),
        lastErrorMessage: Value(statusNote),
        updatedAt: Value(DateTime.now()),
      ),
    );

    try {
      await _db.foundationDao.insertSecurityAuditEvent(
        id: opId,
        eventType: 'manual_profile_linked',
        feature: 'sync_engine',
        status: 'success',
        metadata: {'platform': normalized},
      );
    } catch (_) {}

    return (success: true, error: null);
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

    final existingAcct =
        await _db.connectedAccountDao.getAccountByPlatform(normalized);

    await _db.transaction(() async {
      await _db.connectedAccountDao.deleteAccount(normalized);
      await (_db.delete(_db.syncStates)
            ..where((t) => t.source.equals(normalized)))
          .go();
      await _db.foundationDao.deletePreference('platform_meta_$normalized');
      if (normalized == 'leetcode' && existingAcct != null) {
        final fullDoneKey =
            'lc_full_history_done_${existingAcct.username.trim().toLowerCase()}';
        await _db.foundationDao.deletePreference(fullDoneKey);
      }

      if (deleteImportedData) {
        final entries = await _db.activityDao.getAllActivities();
        var deletedAny = false;
        for (final entry in entries) {
          final matchesPlatform = entry.platform.toLowerCase() == normalized;
          final src = entry.source.toLowerCase();
          final isImportedSource = src == 'synced' ||
              src == normalized ||
              src == '${normalized}_api' ||
              src == '${normalized}_github';
          if (matchesPlatform && isImportedSource) {
            await _db.activityDao.deleteActivity(entry.id, operationId: opId);
            deletedAny = true;
          }
        }
        if (deletedAny) {
          await _db.recalculateAndPersistStreak();
        }
      }
    });

    if (normalized == 'leetcode') {
      await _secureStore.deleteLeetCodeSession();
      try {
        await SessionWipeService(secureStore: _secureStore).clearWebViewData();
      } catch (_) {}
    }

    try {
      await _db.foundationDao.insertSecurityAuditEvent(
        id: _uuid.v4(),
        eventType: 'account_disconnected',
        feature: 'sync_engine',
        status: 'success',
        metadata: {
          'platform': normalized,
          'deleted_imported_data': deleteImportedData,
        },
      );
    } catch (_) {}
  }
}
