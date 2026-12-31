import 'dart:async';
import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/network/api_client.dart';
import 'package:codeorbit/core/network/app_network_error.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/codechef/codechef_client.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/data/hackerrank/hackerrank_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final codeforcesClientProvider = Provider<CodeforcesClient>((ref) {
  return CodeforcesClient();
});

final codeChefClientProvider = Provider<CodeChefClient>((ref) {
  return CodeChefClient();
});

final hackerRankClientProvider = Provider<HackerRankClient>((ref) {
  return HackerRankClient();
});

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final db = ref.watch(databaseProvider);
  final codeforces = ref.watch(codeforcesClientProvider);
  final codeChef = ref.watch(codeChefClientProvider);
  final hackerRank = ref.watch(hackerRankClientProvider);
  final secureStore = ref.watch(secureStoreProvider);
  final ghAuthClient = ref.watch(githubAuthClientProvider);
  final ghRepoImporter = ref.watch(githubRepoImporterProvider);
  return SyncEngine(
    db: db,
    codeforcesClient: codeforces,
    codeChefClient: codeChef,
    hackerRankClient: hackerRank,
    secureStore: secureStore,
    undoService: UndoService(db, ref),
    gitHubAuthClient: ghAuthClient,
    gitHubRepoImporter: ghRepoImporter,
  );
});

/// Reads persisted per-platform remote metadata (`rating`, `rank`, `topics`, `updatedAt`).
final platformMetadataProvider = FutureProvider.family<
    ({int? rating, String? rank, Map<String, int> topics}), String>(
  (ref, platform) async {
    ref.watch(connectedAccountsStreamProvider);
    final raw = await ref
        .watch(databaseProvider)
        .foundationDao
        .getPreference('platform_meta_${platform.toLowerCase()}');
    if (raw == null || raw.isEmpty) {
      return (rating: null, rank: null, topics: <String, int>{});
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final rawTopics = map['topics'] as Map<String, dynamic>? ?? const {};
      return (
        rating: (map['rating'] as num?)?.toInt(),
        rank: map['rank'] as String?,
        topics: {
          for (final e in rawTopics.entries) e.key: (e.value as num).toInt(),
        },
      );
    } catch (_) {
      return (rating: null, rank: null, topics: <String, int>{});
    }
  },
);

final connectedAccountsStreamProvider =
    StreamProvider<List<ConnectedAccountEntry>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.connectedAccountDao.watchAllAccounts();
});

/// Dashboard filter selection: 'all', 'leetcode', 'codeforces', 'manual'.
final platformFilterProvider = StateProvider<String>((ref) => 'all');

/// Tracks actively syncing platforms.
final activeSyncPlatformsProvider = StateProvider<Set<String>>((ref) => {});

const Duration kAutoSyncMinInterval = Duration(minutes: 5);

/// Per-account LeetCode import metadata tracking whether a full history import
/// method has completed and whether the partial-import banner was dismissed for
/// the current `(importedCount, totalSolved)` snapshot.
class LeetCodeImportPreferencesState {
  const LeetCodeImportPreferencesState({
    this.fullImportMethods = const {},
    this.dismissedSignatures = const {},
  });

  final Map<String, String> fullImportMethods;
  final Map<String, String> dismissedSignatures;

  String _norm(String username) => username.trim().toLowerCase();

  bool hasFullImport(String username) {
    final key = _norm(username);
    return (fullImportMethods[key] ?? '').isNotEmpty;
  }

  String? fullImportMethodFor(String username) =>
      fullImportMethods[_norm(username)];

  bool isDismissedForSnapshot({
    required String username,
    required int importedCount,
    required int totalSolved,
  }) {
    final key = _norm(username);
    final savedSig = dismissedSignatures[key];
    return savedSig == '${importedCount}_$totalSolved';
  }

  bool shouldShowPartialBanner({
    required String username,
    required int importedCount,
    required int totalSolved,
  }) {
    if (totalSolved <= 0) return false;
    if (importedCount >= totalSolved) return false;
    if (hasFullImport(username)) return false;
    return !isDismissedForSnapshot(
      username: username,
      importedCount: importedCount,
      totalSolved: totalSolved,
    );
  }
}

class LeetCodeImportPreferencesNotifier
    extends StateNotifier<LeetCodeImportPreferencesState> {
  LeetCodeImportPreferencesNotifier()
      : super(const LeetCodeImportPreferencesState()) {
    unawaited(_loadFromPrefs());
  }

  static const _prefixFullMethod = 'lc_full_import_method_';
  static const _prefixDismissedSig = 'lc_banner_dismissed_sig_';

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final methods = <String, String>{};
      final dismissed = <String, String>{};
      for (final key in prefs.getKeys()) {
        if (key.startsWith(_prefixFullMethod)) {
          final user = key.substring(_prefixFullMethod.length);
          final val = prefs.getString(key);
          if (val != null && val.isNotEmpty) {
            methods[user] = val;
          }
        } else if (key.startsWith(_prefixDismissedSig)) {
          final user = key.substring(_prefixDismissedSig.length);
          final val = prefs.getString(key);
          if (val != null && val.isNotEmpty) {
            dismissed[user] = val;
          }
        }
      }
      if (mounted) {
        state = LeetCodeImportPreferencesState(
          fullImportMethods: methods,
          dismissedSignatures: dismissed,
        );
      }
    } catch (_) {}
  }

  Future<void> markFullImportUsed({
    required String username,
    required String method,
  }) async {
    final norm = username.trim().toLowerCase();
    if (norm.isEmpty) return;
    final nextMethods = Map<String, String>.from(state.fullImportMethods)
      ..[norm] = method;
    state = LeetCodeImportPreferencesState(
      fullImportMethods: nextMethods,
      dismissedSignatures: state.dismissedSignatures,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_prefixFullMethod$norm', method);
    } catch (_) {}
  }

  Future<void> clearFullImportUsed(String username) async {
    final norm = username.trim().toLowerCase();
    if (norm.isEmpty) return;
    final nextMethods = Map<String, String>.from(state.fullImportMethods)
      ..remove(norm);
    state = LeetCodeImportPreferencesState(
      fullImportMethods: nextMethods,
      dismissedSignatures: state.dismissedSignatures,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_prefixFullMethod$norm');
    } catch (_) {}
  }

  Future<void> dismissBannerForSnapshot({
    required String username,
    required int importedCount,
    required int totalSolved,
  }) async {
    final norm = username.trim().toLowerCase();
    if (norm.isEmpty) return;
    final sig = '${importedCount}_$totalSolved';
    final nextDismissed = Map<String, String>.from(state.dismissedSignatures)
      ..[norm] = sig;
    state = LeetCodeImportPreferencesState(
      fullImportMethods: state.fullImportMethods,
      dismissedSignatures: nextDismissed,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_prefixDismissedSig$norm', sig);
    } catch (_) {}
  }
}

final leetCodeImportPreferencesProvider = StateNotifierProvider<
    LeetCodeImportPreferencesNotifier, LeetCodeImportPreferencesState>((ref) {
  return LeetCodeImportPreferencesNotifier();
});

/// Background import state used when importing full authenticated LeetCode history
/// without blocking the UI.
class BackgroundImportState {
  const BackgroundImportState({
    this.isRunning = false,
    this.sourceLabel,
    this.message,
    this.processed = 0,
    this.total = 0,
    this.error,
    this.lastImportedCount,
  });

  final bool isRunning;
  final String? sourceLabel;
  final String? message;
  final int processed;
  final int total;
  final String? error;
  final int? lastImportedCount;

  double? get progressFraction =>
      total > 0 ? (processed / total).clamp(0.0, 1.0) : null;
}

class BackgroundImportNotifier extends StateNotifier<BackgroundImportState> {
  BackgroundImportNotifier(this._ref) : super(const BackgroundImportState());

  final Ref _ref;

  bool _cancelled = false;

  void clearStatus() {
    _cancelled = false;
    state = const BackgroundImportState();
  }

  void cancelActiveImport() {
    _cancelled = true;
    _ref.read(syncEngineProvider).cancelSync('leetcode');
  }

  Future<bool> startGitHubImport({
    required String owner,
    required String repo,
    String branch = 'main',
    bool forceFullSync = false,
  }) async {
    if (state.isRunning) return false;
    _cancelled = false;
    state = const BackgroundImportState(
      isRunning: true,
      sourceLabel: 'GitHub',
      message: 'Reading repository tree...',
    );

    try {
      final importer = _ref.read(githubRepoImporterProvider);
      final res = await importer
          .importFromRepository(
            owner: owner,
            repo: repo,
            branch: branch,
            forceFullSync: forceFullSync,
            updateConnectedAccount: true,
            isCancelled: () => _cancelled,
            onProgress: (msg, cur, tot) {
              if (!mounted) return;
              state = BackgroundImportState(
                isRunning: true,
                sourceLabel: 'GitHub',
                message: tot > 0 ? '$msg ($cur/$tot)' : msg,
                processed: cur,
                total: tot,
              );
            },
          )
          .timeout(const Duration(seconds: 90));

      final db = _ref.read(databaseProvider);
      if (res.importedCount > 0 || res.updatedCount > 0) {
        await db.recalculateAndPersistStreak();
      }
      _ref.invalidate(allActivitiesStreamProvider);
      _ref.invalidate(connectedAccountsStreamProvider);
      _ref.invalidate(rewardsProvider);
      _ref.invalidate(stonesSnapshotProvider);
      unawaited(_ref.read(pagedActivitiesProvider.notifier).loadFirstPage());

      if (!mounted) return res.success;
      if (res.success) {
        final lcAcct =
            await db.connectedAccountDao.getAccountByPlatform('leetcode');
        if (lcAcct != null) {
          await _ref
              .read(leetCodeImportPreferencesProvider.notifier)
              .markFullImportUsed(
                username: lcAcct.username,
                method: 'github_oauth',
              );
        }

        state = BackgroundImportState(
          isRunning: false,
          sourceLabel: 'GitHub',
          message: res.message ??
              'Imported ${res.importedCount} new solves from $owner/$repo.',
          lastImportedCount: res.importedCount,
        );
        return true;
      } else {
        state = BackgroundImportState(
          isRunning: false,
          sourceLabel: 'GitHub',
          error: res.error ??
              res.message ??
              'Could not import repository right now.',
        );
        return false;
      }
    } on TimeoutException {
      if (mounted) {
        state = const BackgroundImportState(
          isRunning: false,
          sourceLabel: 'GitHub',
          error: 'Import timed out. Please check your connection and retry.',
        );
      }
      return false;
    } catch (e) {
      if (mounted) {
        state = BackgroundImportState(
          isRunning: false,
          sourceLabel: 'GitHub',
          error: GitHubErrorMapper.toFriendlyMessage(e),
        );
      }
      return false;
    }
  }

  /// Synchronizes LeetCode history from the connected GitHub OAuth repository.
  Future<bool> syncLeetCodeViaGitHub({
    required String owner,
    required String repo,
    String branch = 'main',
    bool forceFullSync = false,
    bool forceRestart = false,
  }) async {
    if (state.isRunning && !forceRestart) return false;
    _cancelled = false;
    state = const BackgroundImportState(
      isRunning: true,
      sourceLabel: 'LeetCode (GitHub)',
      message: 'Validating GitHub OAuth session...',
    );

    try {
      final engine = _ref.read(syncEngineProvider);
      final res = await engine.connectLeetCodeViaGitHub(
        owner: owner,
        repo: repo,
        branch: branch,
        forceFullSync: forceFullSync,
        onProgress: (p) {
          if (!mounted) return;
          state = BackgroundImportState(
            isRunning: true,
            sourceLabel: 'LeetCode (GitHub)',
            message: p.totalItems > 0
                ? '${p.message ?? 'Syncing'} (${p.itemsProcessed}/${p.totalItems})'
                : (p.message ?? 'Syncing LeetCode solves via GitHub...'),
            processed: p.itemsProcessed,
            total: p.totalItems,
          );
        },
      );

      _ref.invalidate(allActivitiesStreamProvider);
      _ref.invalidate(connectedAccountsStreamProvider);
      _ref.invalidate(rewardsProvider);
      _ref.invalidate(stonesSnapshotProvider);
      unawaited(_ref.read(pagedActivitiesProvider.notifier).loadFirstPage());

      if (!mounted) return res.success;
      if (res.success) {
        final db = _ref.read(databaseProvider);
        final lcAcct =
            await db.connectedAccountDao.getAccountByPlatform('leetcode');
        if (lcAcct != null) {
          await _ref
              .read(leetCodeImportPreferencesProvider.notifier)
              .markFullImportUsed(
                username: lcAcct.username,
                method: 'github_oauth',
              );
        }
        final completedAt = DateTime.now();
        _ref.read(lastSyncedAtProvider.notifier).state = completedAt;
        state = BackgroundImportState(
          isRunning: false,
          sourceLabel: 'LeetCode (GitHub)',
          message: res.error ??
              (res.importedCount > 0
                  ? 'Synced ${res.importedCount} new LeetCode solve(s).'
                  : 'LeetCode repository sync is up to date.'),
          lastImportedCount: res.importedCount,
        );
        return true;
      } else {
        state = BackgroundImportState(
          isRunning: false,
          sourceLabel: 'LeetCode (GitHub)',
          error: res.error ?? 'Could not import LeetCode history.',
        );
        return false;
      }
    } catch (e) {
      if (mounted) {
        state = BackgroundImportState(
          isRunning: false,
          sourceLabel: 'LeetCode (GitHub)',
          error: LeetCodeErrorMapper.toFriendlyMessage(e),
        );
      }
      return false;
    }
  }
}

final backgroundImportProvider =
    StateNotifierProvider<BackgroundImportNotifier, BackgroundImportState>(
        (ref) {
  return BackgroundImportNotifier(ref);
});

/// Emits the most recent successful sync timestamp for subtle UI display.
final lastSyncedAtProvider = StateProvider<DateTime?>((ref) => null);

/// Emits true while a deduplicated refresh/sync cycle is actively running.
final isRefreshingProvider = StateProvider<bool>((ref) => false);

typedef RefreshResult = ({
  bool success,
  String? errorMessage,
  AppNetworkError? error,
});

/// Single-flight coordinator for throttled app-open/resume auto-sync,
/// pull-to-refresh, and Home quick sync actions.
class SyncCoordinator {
  SyncCoordinator(this._ref) {
    unawaited(_loadLastSyncTime());
  }

  final Ref _ref;
  static const _prefLastAutoSyncMs = 'auto_sync_last_at_ms';
  Future<void>? _autoSyncInFlight;
  Future<RefreshResult>? _refreshInFlight;
  DateTime? _lastAutoSyncAt;

  Future<void> _loadLastSyncTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastMs = prefs.getInt(_prefLastAutoSyncMs);
      if (lastMs != null) {
        final dt = DateTime.fromMillisecondsSinceEpoch(lastMs);
        _lastAutoSyncAt = dt;
        _ref.read(lastSyncedAtProvider.notifier).state = dt;
      }
    } catch (_) {}
  }

  Future<void> _recordSuccessfulSyncTimestamp(DateTime timestamp) async {
    _lastAutoSyncAt = timestamp;
    _ref.read(lastSyncedAtProvider.notifier).state = timestamp;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefLastAutoSyncMs, timestamp.millisecondsSinceEpoch);
    } catch (_) {}
  }

  Future<void> syncIfDue() {
    if (_autoSyncInFlight != null) return _autoSyncInFlight!;
    final job = _syncIfDueInternal().whenComplete(() {
      _autoSyncInFlight = null;
    });
    _autoSyncInFlight = job;
    return job;
  }

  Future<void> _syncIfDueInternal() async {
    final now = DateTime.now();
    if (_lastAutoSyncAt != null &&
        now.difference(_lastAutoSyncAt!) < kAutoSyncMinInterval) {
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastMs = prefs.getInt(_prefLastAutoSyncMs);
      if (lastMs != null) {
        final last = DateTime.fromMillisecondsSinceEpoch(lastMs);
        if (now.difference(last) < kAutoSyncMinInterval) {
          _lastAutoSyncAt = last;
          _ref.read(lastSyncedAtProvider.notifier).state = last;
          return;
        }
      }
      final db = _ref.read(databaseProvider);
      final accounts = await db.connectedAccountDao.getAllAccounts();
      if (accounts.isEmpty) return;

      await refreshAllAndCheckStatus();
    } catch (_) {}
  }

  Future<({bool success, int importedCount, String? error})> syncPlatform(
    String platform, {
    bool reconcileUnmatched = false,
  }) async {
    final normalized = platform.toLowerCase();
    final active = _ref.read(activeSyncPlatformsProvider);
    if (active.contains(normalized)) {
      return (
        success: false,
        importedCount: 0,
        error: 'Sync already in progress.',
      );
    }

    _ref.read(activeSyncPlatformsProvider.notifier).state = {
      ...active,
      normalized,
    };
    try {
      final engine = _ref.read(syncEngineProvider);
      final res = await engine.syncAccount(
        platform: normalized,
        reconcileUnmatched: reconcileUnmatched,
      );
      return res;
    } on TimeoutException {
      return (
        success: false,
        importedCount: 0,
        error: 'Request timed out after 15 seconds. Please try again.',
      );
    } finally {
      final current = Set<String>.from(_ref.read(activeSyncPlatformsProvider));
      current.remove(normalized);
      _ref.read(activeSyncPlatformsProvider.notifier).state = current;
    }
  }

  Future<Map<String, ({bool success, int importedCount, String? error})>>
      syncAllNow() async {
    final db = _ref.read(databaseProvider);
    final accounts = await db.connectedAccountDao.getAllAccounts();
    final results =
        <String, ({bool success, int importedCount, String? error})>{};
    for (final acct in accounts) {
      final plat = acct.platform.toLowerCase();
      if (plat == 'leetcode' ||
          plat == 'codeforces' ||
          plat == 'codechef' ||
          plat == 'hackerrank') {
        results[plat] = await syncPlatform(plat);
      }
    }
    return results;
  }

  /// Deduplicated pull-to-refresh routine shared across Dashboard, History,
  /// Collection, Insights, and Settings:
  /// - 5 rapid taps share ONE single-flight future
  /// - Loader (`isRefreshingProvider`) always clears in `finally`
  /// - `lastSyncedAtProvider` advances ONLY when sync & status checks commit cleanly
  /// - Errors classify into typed [AppNetworkError] instead of generic messages
  Future<RefreshResult> refreshAllAndCheckStatus() {
    final existing = _refreshInFlight;
    if (existing != null) return existing;

    final job = _refreshInternal().whenComplete(() {
      _refreshInFlight = null;
    });
    _refreshInFlight = job;
    return job;
  }

  Future<RefreshResult> _refreshInternal() async {
    _ref.read(isRefreshingProvider.notifier).state = true;
    try {
      final results = await syncAllNow();

      // Refresh GitHub connection/user status if a token is stored.
      AppNetworkError? gitHubTypedError;
      String? gitHubError;
      try {
        final store = _ref.read(secureStoreProvider);
        final token = await store.getGitHubToken();
        if (token != null && token.isNotEmpty) {
          final client = _ref.read(githubAuthClientProvider);
          await client
              .fetchAuthenticatedUser(token)
              .timeout(AsyncTimeout.networkTimeout);
          await _ref
              .read(gitHubReconnectRequiredProvider.notifier)
              .setRequired(required: false);
          _ref.invalidate(gitHubUserFutureProvider);
          _ref.invalidate(gitHubLastPushSummaryProvider);
        }
      } on GitHubAuthException catch (e) {
        if (e.errorCode == '401') {
          await _ref.read(secureStoreProvider).deleteGitHubToken();
          await _ref
              .read(gitHubReconnectRequiredProvider.notifier)
              .setRequired(required: true);
          _ref.invalidate(gitHubUserFutureProvider);
          gitHubTypedError = const AuthFailure(
            401,
            'GitHub session expired. Reconnect GitHub in Settings.',
          );
          gitHubError = gitHubTypedError.userMessage;
        } else {
          gitHubTypedError = ApiClient.classifyError(e);
          gitHubError = GitHubErrorMapper.toFriendlyMessage(e);
        }
      } catch (e) {
        gitHubTypedError = ApiClient.classifyError(e);
        gitHubError = GitHubErrorMapper.toFriendlyMessage(e);
      }

      _ref.invalidate(allActivitiesStreamProvider);
      _ref.invalidate(connectedAccountsStreamProvider);
      _ref.invalidate(rewardsProvider);
      _ref.invalidate(stonesSnapshotProvider);
      try {
        await _ref.read(pagedActivitiesProvider.notifier).loadFirstPage();
      } catch (_) {}

      final failedAccount =
          results.entries.where((e) => !e.value.success).toList();
      if (failedAccount.isNotEmpty) {
        final firstKey = failedAccount.first.key;
        final syncRow = await _ref
            .read(databaseProvider)
            .foundationDao
            .getSyncState(firstKey);
        final errMsg =
            failedAccount.first.value.error ?? 'Could not refresh $firstKey.';
        final typedErr = _errorFromClassName(syncRow?.lastErrorClass, errMsg);
        return (success: false, errorMessage: errMsg, error: typedErr);
      }
      if (gitHubError != null) {
        return (
          success: false,
          errorMessage: gitHubError,
          error: gitHubTypedError,
        );
      }

      await _recordSuccessfulSyncTimestamp(DateTime.now());
      return (success: true, errorMessage: null, error: null);
    } on TimeoutException {
      final err = Timeout(AsyncTimeout.networkTimeout);
      return (success: false, errorMessage: err.userMessage, error: err);
    } catch (e) {
      final typed = ApiClient.classifyError(e);
      return (success: false, errorMessage: typed.userMessage, error: typed);
    } finally {
      _ref.read(isRefreshingProvider.notifier).state = false;
    }
  }

  static AppNetworkError _errorFromClassName(String? name, String message) {
    return switch (name) {
      'DeviceOffline' => DeviceOffline(message),
      'DnsFailure' => DnsFailure('leetcode.com', message),
      'Timeout' => Timeout(AsyncTimeout.networkTimeout, message),
      'ServerUnavailable' => ServerUnavailable(503, message),
      'AuthFailure' => AuthFailure(401, message),
      'RateLimited' => RateLimited(null, message),
      'InvalidResponse' => InvalidResponse(message),
      'LocalDatabaseFailure' => LocalDatabaseFailure(message),
      _ => InvalidResponse(message),
    };
  }
}

final syncCoordinatorProvider = Provider<SyncCoordinator>((ref) {
  return SyncCoordinator(ref);
});
