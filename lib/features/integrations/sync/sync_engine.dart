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
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_importer.dart';
import 'package:codeorbit/features/integrations/data/hackerrank/hackerrank_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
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

/// Orchestrates synchronization between authorized remote platforms and local SQLite storage.
/// Enforces problem-level deduplication by canonical problem key, local timezone storage,
/// incremental checkpoints, rate-limit backoff, and transparent error messaging.
class SyncEngine {
  SyncEngine({
    required AppDatabase db,
    PlatformProvider? codeforcesClient,
    PlatformProvider? codeChefClient,
    PlatformProvider? hackerRankClient,
    SecureStore? secureStore,
    // ignore: avoid_unused_constructor_parameters, Retained for backwards compatibility with callers/tests.
    UndoService? undoService,
    CodeOrbitRepository? repository,
    GitHubAuthClient? gitHubAuthClient,
    GitHubRepoImporter? gitHubRepoImporter,
  })  : _db = db,
        _codeforcesClient = codeforcesClient ?? CodeforcesClient(),
        _codeChefClient = codeChefClient ?? CodeChefClient(),
        _hackerRankClient = hackerRankClient ?? HackerRankClient(),
        _secureStore = secureStore ?? SecureStore(),
        _repo = repository ?? CodeOrbitRepository(db),
        _gitHubAuthClient = gitHubAuthClient ?? GitHubAuthClient(),
        _customGitHubRepoImporter = gitHubRepoImporter;

  final AppDatabase _db;
  final PlatformProvider _codeforcesClient;
  final PlatformProvider _codeChefClient;
  final PlatformProvider _hackerRankClient;
  final SecureStore _secureStore;
  final CodeOrbitRepository _repo;
  final GitHubAuthClient _gitHubAuthClient;
  final GitHubRepoImporter? _customGitHubRepoImporter;
  static const _uuid = Uuid();
  final Map<String, Future<({bool success, int importedCount, String? error})>>
      _inFlightSyncs = {};
  final Map<String, bool> _cancelledPlatforms = {};

  GitHubRepoImporter get _gitHubRepoImporter =>
      _customGitHubRepoImporter ??
      GitHubRepoImporter(
        gitClient: GitDataClient(tokenProvider: _secureStore.getGitHubToken),
        db: _db,
      );

  PlatformProvider _getProvider(String platform) {
    switch (platform.toLowerCase()) {
      case 'codeforces':
        return _codeforcesClient;
      case 'codechef':
        return _codeChefClient;
      case 'hackerrank':
        return _hackerRankClient;
      default:
        throw ArgumentError(
            'Unsupported public scraping/API platform: $platform');
    }
  }

  /// Requests cancellation of an active synchronization for [platform].
  void cancelSync(String platform) {
    _cancelledPlatforms[platform.trim().toLowerCase()] = true;
  }

  /// Connects LeetCode via the user's authorized GitHub OAuth repository.
  Future<({bool success, int importedCount, int durationMs, String? error})>
      connectLeetCodeViaGitHub({
    required String owner,
    required String repo,
    String branch = 'main',
    bool forceFullSync = false,
    void Function(SyncProgress progress)? onProgress,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final sw = Stopwatch()..start();

    try {
      await _secureStore.scrubLegacyLeetCodeSession();
      final token = await _secureStore.getGitHubToken();
      if (token == null || token.trim().isEmpty) {
        sw.stop();
        return (
          success: false,
          importedCount: 0,
          durationMs: sw.elapsedMilliseconds,
          error: 'Sign in with GitHub first to authorize repository sync.',
        );
      }

      onProgress?.call(
        const SyncProgress(
          platform: 'leetcode',
          stage: 'validating',
          itemsProcessed: 0,
          totalItems: 0,
          message: 'Verifying GitHub OAuth authorization...',
        ),
      );

      final user = await _gitHubAuthClient.fetchAuthenticatedUser(
        token,
        operationId: opId,
      );

      await _db.repoSettingsDao.updateSettings(
        RepoSettingsCompanion(
          repoOwner: Value(owner.trim()),
          repoName: Value(repo.trim()),
          defaultBranch: Value(branch.trim().isEmpty ? 'main' : branch.trim()),
        ),
      );

      await _db.connectedAccountDao.markValidatedConnected(
        platform: 'leetcode',
        username: user.login,
        mode: 'github_oauth',
        status: 'connected',
      );

      final syncResult = await syncAccount(
        platform: 'leetcode',
        onProgress: onProgress,
        operationId: opId,
        forceFullSync: forceFullSync,
      );

      sw.stop();
      return (
        success: syncResult.success,
        importedCount: syncResult.importedCount,
        durationMs: sw.elapsedMilliseconds,
        error: syncResult.error,
      );
    } on GitHubAuthException catch (e) {
      sw.stop();
      if (e.errorCode == '401') {
        await _secureStore.deleteGitHubToken();
        await _db.connectedAccountDao.updateSyncStatus(
          platform: 'leetcode',
          status: 'session_expired',
          errorCode: 'SESSION_EXPIRED',
          errorMessage:
              'GitHub OAuth token expired. Reconnect GitHub to continue.',
        );
      }
      return (
        success: false,
        importedCount: 0,
        durationMs: sw.elapsedMilliseconds,
        error: e.message,
      );
    } catch (e) {
      sw.stop();
      return (
        success: false,
        importedCount: 0,
        durationMs: sw.elapsedMilliseconds,
        error: LeetCodeErrorMapper.toFriendlyMessage(e),
      );
    }
  }

  /// Configures LeetCode for manual logging & offline file export without external sync.
  Future<({bool success, String? error})> enableManualLeetCodeTracking({
    String label = 'Manual',
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    await _secureStore.scrubLegacyLeetCodeSession();
    final cleanLabel = label.trim().isEmpty ? 'Manual' : label.trim();

    await _db.connectedAccountDao.markValidatedConnected(
      platform: 'leetcode',
      username: cleanLabel,
      mode: 'manual_only',
      status: 'manual_only',
    );
    await _db.connectedAccountDao.updateSyncStatus(
      platform: 'leetcode',
      status: 'manual_only',
      errorCode: null,
      errorMessage: null,
    );

    try {
      await _db.foundationDao.insertSecurityAuditEvent(
        id: opId,
        eventType: 'leetcode_manual_mode_enabled',
        feature: 'sync_engine',
        status: 'success',
        metadata: const {'mode': 'manual_only'},
      );
    } catch (_) {}

    return (success: true, error: null);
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
    final normalizedPlatform = platform.toLowerCase();

    if (normalizedPlatform == 'leetcode') {
      final normalizedMode = mode.trim().toLowerCase();
      if (normalizedMode == 'github_oauth' || normalizedMode == 'github') {
        final settings = await _db.repoSettingsDao.getSettings();
        if (settings.repoOwner.trim().isEmpty ||
            settings.repoName.trim().isEmpty) {
          sw.stop();
          return (
            success: false,
            importedCount: 0,
            durationMs: sw.elapsedMilliseconds,
            error:
                'Select a GitHub repository in GitHub Sync settings to import LeetCode solutions.',
          );
        }
        return connectLeetCodeViaGitHub(
          owner: settings.repoOwner,
          repo: settings.repoName,
          branch: settings.defaultBranch,
          forceFullSync: true,
          onProgress: onProgress,
          operationId: opId,
        );
      }
      if (normalizedMode == 'manual_only') {
        final res = await enableManualLeetCodeTracking(
          label: username,
          operationId: opId,
        );
        sw.stop();
        return (
          success: res.success,
          importedCount: 0,
          durationMs: sw.elapsedMilliseconds,
          error: res.error,
        );
      }
      sw.stop();
      return (
        success: false,
        importedCount: 0,
        durationMs: sw.elapsedMilliseconds,
        error:
            'Username-only and session-cookie LeetCode connections have been removed. Use GitHub OAuth sync or import a JSON/CSV export.',
      );
    }

    AppLogger.instance.info(
      'sync_connect_start',
      operationId: opId,
      feature: 'sync_engine',
      message: 'Connecting $platform account for $username in $mode mode.',
    );

    try {
      final provider = _getProvider(platform);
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
    _cancelledPlatforms[normalizedPlatform] = false;

    final account =
        await _db.connectedAccountDao.getAccountByPlatform(normalizedPlatform);
    if (account == null) {
      return (success: false, importedCount: 0, error: 'Account not connected');
    }

    if (normalizedPlatform == 'leetcode') {
      return _syncLeetCodeAccount(
        account: account,
        onProgress: onProgress,
        operationId: opId,
        forceFullSync: forceFullSync || reconcileUnmatched,
      );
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

      final provider = _getProvider(platform);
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
        if ((normalizedPlatform == 'codechef' ||
                normalizedPlatform == 'hackerrank') &&
            e is! FormatException) {
          rethrow;
        }
      }

      final workingActivities =
          List<ActivityEntry>.from(await _db.activityDao.getAllActivities());
      final detailCache = <String, PlatformProblemDetail?>{};
      var importedDelta = 0;
      var rawFetchedCount = 0;
      var uniqueTargetCount = 0;
      String? newestSubmissionId = account.lastSyncedSubmissionId;

      final effectiveSince = (!forceFullSync && account.lastSyncAt != null)
          ? account.lastSyncAt!.toUtc().subtract(const Duration(minutes: 5))
          : null;

      final List<PlatformSubmission> remoteSubs =
          await provider.fetchRecentAcceptedSubmissions(
        account.username,
        limit: forceFullSync ? 2000 : 100,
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

      final chronologicalSubs = List<PlatformSubmission>.from(remoteSubs)
        ..sort((a, b) => a.solvedAt.compareTo(b.solvedAt));

      if (chronologicalSubs.isNotEmpty) {
        newestSubmissionId = chronologicalSubs.last.id;
      }

      final total = chronologicalSubs.length;
      for (var i = 0; i < total; i++) {
        if (_cancelledPlatforms[normalizedPlatform] ?? false) break;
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

      final isPartialPlatform = normalizedPlatform == 'codechef' ||
          normalizedPlatform == 'hackerrank';
      final partialNotice = isPartialPlatform
          ? (normalizedPlatform == 'codechef'
              ? 'CodeChef profile stats synced. Full historical solve list & code require manual logging.'
              : 'HackerRank profile, badges & recent public challenges synced. Older solves & code require manual logging.')
          : null;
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
          lastErrorCode: const Value(null),
          lastErrorMessage: Value(partialNotice),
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
        error: partialNotice,
      );
    } catch (e, stack) {
      final classified = ApiClient.classifyError(e);
      final isRateLimited = classified.errorClassName == 'RateLimitError';
      final isNetworkErr = classified.errorClassName == 'NetworkFailure';
      final friendly = classified.userMessage;
      AppLogger.instance.error(
        'sync_account_failed',
        operationId: opId,
        feature: 'sync_engine',
        error: e,
        stackTrace: stack,
      );

      final failureStatus = isRateLimited
          ? 'rate_limited'
          : (isNetworkErr ? 'network_error' : 'sync_failed');
      final failureCode = isRateLimited
          ? 'RATE_LIMITED'
          : (isNetworkErr ? 'NETWORK_ERROR' : classified.errorClassName);

      if (isRateLimited || isNetworkErr) {
        await _enqueueSyncRetry(
          normalizedPlatform,
          classified.errorClassName,
          isRateLimited
              ? const Duration(minutes: 5)
              : const Duration(minutes: 2),
        );
      }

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
        errorClass: classified.errorClassName,
        errorMessage: friendly,
      );

      return (success: false, importedCount: 0, error: friendly);
    }
  }

  Future<({bool success, int importedCount, String? error})>
      _syncLeetCodeAccount({
    required ConnectedAccountEntry account,
    void Function(SyncProgress progress)? onProgress,
    required String operationId,
    bool forceFullSync = false,
  }) async {
    try {
      await _secureStore.scrubLegacyLeetCodeSession();
    } catch (_) {}

    final normalizedMode = account.mode.trim().toLowerCase();
    final uniqueLocalCount = await _countUniqueLeetCodeSolves();

    if (normalizedMode == 'manual_only' || normalizedMode == 'local_export') {
      final targetStatus =
          normalizedMode == 'local_export' ? 'synced' : 'manual_only';
      await (_db.update(_db.connectedAccounts)
            ..where((t) => t.platform.equals('leetcode')))
          .write(
        ConnectedAccountsCompanion(
          status: Value(targetStatus),
          importedCount: Value(uniqueLocalCount),
          lastErrorCode: const Value(null),
          lastErrorMessage: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return (success: true, importedCount: 0, error: null);
    }

    if (normalizedMode != 'github_oauth' && normalizedMode != 'github') {
      final repoSettings = await _db.repoSettingsDao.getSettings();
      final token = await _secureStore.getGitHubToken();
      if (repoSettings.repoOwner.trim().isNotEmpty &&
          repoSettings.repoName.trim().isNotEmpty &&
          token != null &&
          token.trim().isNotEmpty) {
        await _db.connectedAccountDao.markValidatedConnected(
          platform: 'leetcode',
          username: account.username,
          mode: 'github_oauth',
          status: 'connected',
        );
      } else {
        await (_db.update(_db.connectedAccounts)
              ..where((t) => t.platform.equals('leetcode')))
            .write(
          ConnectedAccountsCompanion(
            mode: const Value('manual_only'),
            status: const Value('manual_only'),
            importedCount: Value(uniqueLocalCount),
            lastErrorCode: const Value(null),
            lastErrorMessage: const Value(
              'Legacy LeetCode username/cookie sync was retired. Connect GitHub OAuth or import a file export; your existing solves are preserved.',
            ),
            updatedAt: Value(DateTime.now()),
          ),
        );
        return (
          success: true,
          importedCount: 0,
          error:
              'Legacy LeetCode username/cookie sync was retired. Connect GitHub OAuth or import a file export; your existing solves are preserved.',
        );
      }
    }

    try {
      await _db.connectedAccountDao.updateSyncStatus(
        platform: 'leetcode',
        status: 'syncing',
        errorCode: null,
        errorMessage: null,
      );
      await _repo.recordSyncAttempt(
        source: 'leetcode',
        status: 'syncing',
        attemptAt: DateTime.now(),
      );

      final token = await _secureStore.getGitHubToken();
      if (token == null || token.trim().isEmpty) {
        const msg =
            'GitHub OAuth authorization expired or missing. Reconnect GitHub to sync LeetCode.';
        await _db.connectedAccountDao.updateSyncStatus(
          platform: 'leetcode',
          status: 'session_expired',
          errorCode: 'SESSION_EXPIRED',
          errorMessage: msg,
        );
        await _repo.recordSyncAttempt(
          source: 'leetcode',
          status: 'error',
          attemptAt: DateTime.now(),
          errorClass: 'AuthFailure',
          errorMessage: msg,
        );
        return (success: false, importedCount: 0, error: msg);
      }

      onProgress?.call(
        const SyncProgress(
          platform: 'leetcode',
          stage: 'validating',
          itemsProcessed: 0,
          totalItems: 0,
          message: 'Validating GitHub OAuth session...',
        ),
      );

      try {
        final ghUser = await _gitHubAuthClient.fetchAuthenticatedUser(
          token,
          operationId: operationId,
        );
        if (account.username != ghUser.login) {
          await (_db.update(_db.connectedAccounts)
                ..where((t) => t.platform.equals('leetcode')))
              .write(
            ConnectedAccountsCompanion(
              username: Value(ghUser.login),
              updatedAt: Value(DateTime.now()),
            ),
          );
        }
      } on GitHubAuthException catch (e) {
        if (e.errorCode == '401' || e.errorCode == '403') {
          await _secureStore.deleteGitHubToken();
          const msg =
              'GitHub OAuth authorization expired or was revoked. Reconnect GitHub to sync LeetCode — your imported solves are safe.';
          await _db.connectedAccountDao.updateSyncStatus(
            platform: 'leetcode',
            status: 'session_expired',
            errorCode: 'SESSION_EXPIRED',
            errorMessage: msg,
          );
          await _repo.recordSyncAttempt(
            source: 'leetcode',
            status: 'error',
            attemptAt: DateTime.now(),
            errorClass: 'AuthFailure',
            errorMessage: msg,
          );
          return (success: false, importedCount: 0, error: msg);
        }
        rethrow;
      }

      final settings = await _db.repoSettingsDao.getSettings();
      if (settings.repoOwner.trim().isEmpty ||
          settings.repoName.trim().isEmpty) {
        const msg =
            'No GitHub repository configured. Choose your repository in GitHub Sync settings.';
        await _db.connectedAccountDao.updateSyncStatus(
          platform: 'leetcode',
          status: 'sync_failed',
          errorCode: 'SYNC_FAILED',
          errorMessage: msg,
        );
        await _repo.recordSyncAttempt(
          source: 'leetcode',
          status: 'error',
          attemptAt: DateTime.now(),
          errorClass: 'InvalidResponse',
          errorMessage: msg,
        );
        return (success: false, importedCount: 0, error: msg);
      }

      final importRes = await _gitHubRepoImporter.importFromRepository(
        owner: settings.repoOwner.trim(),
        repo: settings.repoName.trim(),
        branch: settings.defaultBranch.trim().isEmpty
            ? 'main'
            : settings.defaultBranch.trim(),
        forceFullSync: forceFullSync,
        updateConnectedAccount: true,
        isCancelled: () => _cancelledPlatforms['leetcode'] ?? false,
        onProgress: (msg, cur, tot) {
          onProgress?.call(
            SyncProgress(
              platform: 'leetcode',
              stage: 'importing',
              itemsProcessed: cur,
              totalItems: tot,
              message: msg,
            ),
          );
        },
        operationId: operationId,
      );

      final updatedUniqueCount = await _countUniqueLeetCodeSolves();
      if (importRes.importedCount > 0 || importRes.updatedCount > 0) {
        await _db.recalculateAndPersistStreak();
      }

      if (importRes.cancelled) {
        final msg = importRes.message ??
            'Sync paused. ${importRes.importedCount + importRes.updatedCount} solves saved safely.';
        await (_db.update(_db.connectedAccounts)
              ..where((t) => t.platform.equals('leetcode')))
            .write(
          ConnectedAccountsCompanion(
            mode: const Value('github_oauth'),
            status: const Value('partial_sync'),
            importedCount: Value(updatedUniqueCount),
            lastErrorCode: const Value('PARTIAL_SYNC'),
            lastErrorMessage: Value(msg),
            updatedAt: Value(DateTime.now()),
          ),
        );
        await _repo.recordSyncAttempt(
          source: 'leetcode',
          status: 'partial',
          attemptAt: DateTime.now(),
          errorMessage: msg,
        );
        return (
          success: false,
          importedCount: importRes.importedCount,
          error: msg,
        );
      }

      if (!importRes.success) {
        final msg = importRes.error ??
            importRes.message ??
            'Could not import LeetCode solutions from GitHub.';
        final isNetwork = msg.toLowerCase().contains('internet') ||
            msg.toLowerCase().contains('network') ||
            msg.toLowerCase().contains('timed out');
        final isRate = msg.toLowerCase().contains('rate limit');
        if (isNetwork || isRate) {
          await _enqueueSyncRetry(
            'leetcode',
            isRate ? 'RateLimitError' : 'NetworkFailure',
            isRate ? const Duration(minutes: 5) : const Duration(minutes: 2),
          );
        }
        await _db.connectedAccountDao.updateSyncStatus(
          platform: 'leetcode',
          status: isRate
              ? 'rate_limited'
              : (isNetwork ? 'network_error' : 'sync_failed'),
          errorCode: isRate
              ? 'RATE_LIMITED'
              : (isNetwork ? 'NETWORK_ERROR' : 'SYNC_FAILED'),
          errorMessage: msg,
        );
        await _repo.recordSyncAttempt(
          source: 'leetcode',
          status: 'error',
          attemptAt: DateTime.now(),
          errorClass: isRate
              ? 'RateLimited'
              : (isNetwork ? 'NetworkFailure' : 'SyncFailed'),
          errorMessage: msg,
        );
        return (success: false, importedCount: 0, error: msg);
      }

      final completedAt = DateTime.now();
      final isPartial = importRes.isPartial;
      await (_db.update(_db.connectedAccounts)
            ..where((t) => t.platform.equals('leetcode')))
          .write(
        ConnectedAccountsCompanion(
          mode: const Value('github_oauth'),
          status: Value(isPartial ? 'partial_sync' : 'synced'),
          lastSyncAt: Value(completedAt),
          lastSyncAddedCount: Value(importRes.importedCount),
          importedCount: Value(updatedUniqueCount),
          platformTotalSolved: importRes.totalProblemsInRepo > 0
              ? Value(importRes.totalProblemsInRepo)
              : const Value.absent(),
          lastErrorCode: Value(isPartial ? 'PARTIAL_SYNC' : null),
          lastErrorMessage: Value(isPartial ? importRes.message : null),
          updatedAt: Value(DateTime.now()),
        ),
      );

      await _repo.recordSyncAttempt(
        source: 'leetcode',
        status: isPartial ? 'partial' : 'idle',
        attemptAt: completedAt,
        successAt: isPartial ? null : completedAt,
      );

      return (
        success: true,
        importedCount: importRes.importedCount,
        error: isPartial ? importRes.message : null,
      );
    } catch (e, stack) {
      final classified = ApiClient.classifyError(e);
      final ghRate = (e is GitHubAuthException &&
              (e.errorCode == '429' ||
                  e.message.toLowerCase().contains('rate limit'))) ||
          (e is GitDataException &&
              (e.statusCode == 429 ||
                  e.message.toLowerCase().contains('rate limit')));
      final ghNetwork = (e is GitHubAuthException &&
              (e.errorCode == 'NETWORK_ERROR' || e.errorCode == 'TIMEOUT')) ||
          (e is GitDataException && e.statusCode == 408);
      final isRateLimited =
          ghRate || classified.errorClassName == 'RateLimitError';
      final isNetworkErr =
          ghNetwork || classified.errorClassName == 'NetworkFailure';
      final friendly = e is GitHubAuthException
          ? e.message
          : LeetCodeErrorMapper.toFriendlyMessage(e);

      AppLogger.instance.error(
        'sync_leetcode_github_failed',
        operationId: operationId,
        feature: 'sync_engine',
        error: e,
        stackTrace: stack,
      );

      if (isRateLimited || isNetworkErr) {
        await _enqueueSyncRetry(
          'leetcode',
          isRateLimited ? 'RateLimitError' : 'NetworkFailure',
          isRateLimited
              ? const Duration(minutes: 5)
              : const Duration(minutes: 2),
        );
      }

      await _db.connectedAccountDao.updateSyncStatus(
        platform: 'leetcode',
        status: isRateLimited
            ? 'rate_limited'
            : (isNetworkErr ? 'network_error' : 'sync_failed'),
        errorCode: isRateLimited
            ? 'RATE_LIMITED'
            : (isNetworkErr ? 'NETWORK_ERROR' : classified.errorClassName),
        errorMessage: friendly,
      );
      await _repo.recordSyncAttempt(
        source: 'leetcode',
        status: 'error',
        attemptAt: DateTime.now(),
        errorClass: classified.errorClassName,
        errorMessage: friendly,
      );

      return (success: false, importedCount: 0, error: friendly);
    }
  }

  Future<int> _countUniqueLeetCodeSolves() async {
    final activities = await _db.activityDao.getAllActivities();
    return activities
        .where((a) => a.platform.trim().toLowerCase() == 'leetcode')
        .map(CanonicalProblemIdentity.computeKeyForEntry)
        .toSet()
        .length;
  }

  Future<void> _enqueueSyncRetry(
    String platform,
    String errorClass,
    Duration delay,
  ) async {
    try {
      await _db.foundationDao.enqueueRetry(
        RetryQueueEntriesCompanion.insert(
          id: 'sync_$platform',
          taskType: 'platform_sync',
          payloadJson: jsonEncode({'platform': platform}),
          attempts: const Value(1),
          nextRetryAt: DateTime.now().add(delay),
          lastErrorClass: Value(errorClass),
        ),
      );
    } catch (_) {}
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
      await _secureStore.scrubLegacyLeetCodeSession();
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
