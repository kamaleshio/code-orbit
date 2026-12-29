import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_importer.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_envelope.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:codeorbit/main.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final secureStoreProvider = Provider<SecureStore>((ref) {
  return SecureStore();
});

final gitDataClientProvider = Provider<GitDataClient>((ref) {
  final store = ref.watch(secureStoreProvider);
  return GitDataClient(
    tokenProvider: store.getGitHubToken,
  );
});

final githubRepoImporterProvider = Provider<GitHubRepoImporter>((ref) {
  final db = ref.watch(databaseProvider);
  final gitClient = ref.watch(gitDataClientProvider);
  return GitHubRepoImporter(
    gitClient: gitClient,
    db: db,
  );
});

final githubAuthClientProvider = Provider<GitHubAuthClient>((ref) {
  return GitHubAuthClient();
});

final githubSyncPipelineProvider = Provider<GitHubSyncPipeline>((ref) {
  final db = ref.watch(databaseProvider);
  final gitClient = ref.watch(gitDataClientProvider);
  final store = ref.watch(secureStoreProvider);
  final authClient = ref.watch(githubAuthClientProvider);

  return GitHubSyncPipeline(
    db: db,
    gitDataClient: gitClient,
    secureStore: store,
    authClient: authClient,
  );
});

final repoSettingsStreamProvider = StreamProvider<RepoSettingsEntry>((ref) {
  final db = ref.watch(databaseProvider);
  return db.repoSettingsDao.watchSettings();
});

final gitHubLastPushSummaryProvider =
    FutureProvider<GitHubLastPushSummary>((ref) async {
  return GitHubSyncPipeline.loadLastPushSummary();
});

/// Count of activities eligible to be pushed to GitHub (`pending`, `pending_push`, `failed`).
final pendingGitHubPushCountProvider = Provider<int>((ref) {
  final activities =
      ref.watch(allActivitiesStreamProvider).valueOrNull ?? const [];
  return activities
      .where(
        (a) =>
            a.githubSyncState == 'pending' ||
            a.githubSyncState == 'pending_push' ||
            a.githubSyncState == 'failed',
      )
      .length;
});

/// Tracks whether a previously stored GitHub session was revoked or expired
/// (401 from `/user`), requiring the user to tap "Reconnect GitHub".
class GitHubReconnectRequiredNotifier extends StateNotifier<bool> {
  GitHubReconnectRequiredNotifier() : super(false) {
    unawaited(_load());
  }

  static const _prefKey = 'gh_reconnect_required';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        state = prefs.getBool(_prefKey) ?? false;
      }
    } catch (_) {}
  }

  Future<void> setRequired({required bool required}) async {
    state = required;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, required);
    } catch (_) {}
  }
}

final gitHubReconnectRequiredProvider =
    StateNotifierProvider<GitHubReconnectRequiredNotifier, bool>((ref) {
  return GitHubReconnectRequiredNotifier();
});

/// Tracks whether the user explicitly chose "Skip for now" after connecting GitHub.
class GitHubRepoSkippedNotifier extends StateNotifier<bool> {
  GitHubRepoSkippedNotifier() : super(false) {
    unawaited(_load());
  }

  static const _prefKey = 'gh_repo_skipped';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        state = prefs.getBool(_prefKey) ?? false;
      }
    } catch (_) {}
  }

  Future<void> setSkipped({required bool skipped}) async {
    state = skipped;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, skipped);
    } catch (_) {}
  }
}

final gitHubRepoSkippedProvider =
    StateNotifierProvider<GitHubRepoSkippedNotifier, bool>((ref) {
  return GitHubRepoSkippedNotifier();
});

/// Validates a stored GitHub token on startup (`GET /user`). If invalid or
/// revoked (HTTP 401), deletes it from secure storage and flags reconnect.
Future<GitHubUser?> validateStoredGitHubToken(Ref ref) async {
  final store = ref.read(secureStoreProvider);
  final String? token;
  try {
    token = await store.getGitHubToken();
  } on SecureStorageCorruptionException catch (e) {
    AppLogger.instance.warning(
      'github_token_corrupted',
      feature: 'github_auth',
      error: e,
      message:
          'Stored GitHub token failed integrity check; reconnect required.',
    );
    await ref
        .read(gitHubReconnectRequiredProvider.notifier)
        .setRequired(required: true);
    return null;
  }
  if (token == null || token.isEmpty) return null;

  try {
    final client = ref.read(githubAuthClientProvider);
    final user = await client.fetchAuthenticatedUser(token);
    await ref
        .read(gitHubReconnectRequiredProvider.notifier)
        .setRequired(required: false);
    if (user.grantedScopes.isNotEmpty) {
      await store.saveGitHubScope(user.grantedScopes.join(' '));
      return user;
    }
    final storedScope = await store.getGitHubScope();
    if (storedScope != null && storedScope.isNotEmpty) {
      return GitHubUser(
        login: user.login,
        id: user.id,
        name: user.name,
        avatarUrl: user.avatarUrl,
        email: user.email,
        grantedScopes: GitHubAuthClient.parseScopeHeader(storedScope),
      );
    }
    return user;
  } catch (e) {
    if (e is GitHubAuthException && e.errorCode == '401') {
      await store.deleteGitHubToken();
      await ref
          .read(gitHubReconnectRequiredProvider.notifier)
          .setRequired(required: true);
      return null;
    }
    rethrow;
  }
}

/// Tracks whether GitHub is connected with an authenticated user profile + scopes.
final gitHubUserFutureProvider = FutureProvider<GitHubUser?>((ref) async {
  return validateStoredGitHubToken(ref);
});

enum DeviceFlowStatus {
  idle,
  requesting,
  codeReceived,
  polling,
  success,
  error
}

class GitHubDeviceFlowState {
  const GitHubDeviceFlowState({
    this.status = DeviceFlowStatus.idle,
    this.deviceCodeResponse,
    this.expiresAt,
    this.errorMessage,
    this.pollingStatus,
  });

  final DeviceFlowStatus status;
  final DeviceCodeResponse? deviceCodeResponse;
  final DateTime? expiresAt;
  final String? errorMessage;
  final String? pollingStatus;

  GitHubDeviceFlowState copyWith({
    DeviceFlowStatus? status,
    DeviceCodeResponse? deviceCodeResponse,
    DateTime? expiresAt,
    String? errorMessage,
    String? pollingStatus,
    bool clearError = false,
  }) {
    return GitHubDeviceFlowState(
      status: status ?? this.status,
      deviceCodeResponse: deviceCodeResponse ?? this.deviceCodeResponse,
      expiresAt: expiresAt ?? this.expiresAt,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      pollingStatus: pollingStatus ?? this.pollingStatus,
    );
  }
}

class GitHubDeviceFlowNotifier extends StateNotifier<GitHubDeviceFlowState> {
  GitHubDeviceFlowNotifier(this.ref) : super(const GitHubDeviceFlowState());

  final Ref ref;
  bool _cancelled = false;
  int _flowGeneration = 0;
  DeviceFlowPollSignal? _pollSignal;
  CancelToken? _activePollCancelToken;

  bool _isFlowStale(int flowGen) =>
      _cancelled || flowGen != _flowGeneration || !mounted;

  Future<void> startFlow({
    String? clientId,
    bool allowPrivateRepos = false,
  }) async {
    _cancelled = false;
    final flowGen = ++_flowGeneration;
    _activePollCancelToken?.cancel('Superseded by new sign-in flow');
    final cancelToken = CancelToken();
    _activePollCancelToken = cancelToken;
    _pollSignal = DeviceFlowPollSignal();
    state = state.copyWith(
      status: DeviceFlowStatus.requesting,
      clearError: true,
      pollingStatus: null,
    );

    try {
      final authClient = ref.read(githubAuthClientProvider);
      final response = await authClient.requestDeviceCode(
        clientId: clientId,
        allowPrivateRepos: allowPrivateRepos,
      );

      if (_isFlowStale(flowGen)) return;

      state = state.copyWith(
        status: DeviceFlowStatus.codeReceived,
        deviceCodeResponse: response,
        expiresAt: DateTime.now().add(Duration(seconds: response.expiresIn)),
        pollingStatus: 'Waiting for authorization on GitHub...',
        clearError: true,
      );

      unawaited(
        _pollForToken(
          response,
          flowGen: flowGen,
          cancelToken: cancelToken,
          clientId: clientId,
          requestedScope: allowPrivateRepos ? 'repo' : 'public_repo',
        ),
      );
    } catch (e) {
      if (!_isFlowStale(flowGen)) {
        state = state.copyWith(
          status: DeviceFlowStatus.error,
          errorMessage: GitHubErrorMapper.toFriendlyMessage(e),
        );
      }
    }
  }

  /// Wakes up the active Device Flow poller immediately when the app returns
  /// from the external browser (`WidgetsBindingObserver`).
  void pollNowOnResume() {
    if (state.status == DeviceFlowStatus.codeReceived ||
        state.status == DeviceFlowStatus.polling) {
      _pollSignal?.triggerNow();
    }
  }

  Future<void> _pollForToken(
    DeviceCodeResponse response, {
    required int flowGen,
    required CancelToken cancelToken,
    String? clientId,
    required String requestedScope,
  }) async {
    try {
      final authClient = ref.read(githubAuthClientProvider);
      final tokenResult = await authClient.pollForAccessTokenWithScope(
        deviceCode: response.deviceCode,
        interval: response.interval,
        expiresIn: response.expiresIn,
        clientId: clientId,
        isCancelled: () => _isFlowStale(flowGen),
        pollSignal: _pollSignal,
        cancelToken: cancelToken,
        onStatus: (statusMessage) {
          if (!_isFlowStale(flowGen)) {
            state = state.copyWith(
              status: DeviceFlowStatus.polling,
              pollingStatus: statusMessage,
            );
          }
        },
      );

      if (_isFlowStale(flowGen)) return;

      final store = ref.read(secureStoreProvider);
      await store.saveGitHubToken(tokenResult.accessToken);
      if (_isFlowStale(flowGen)) {
        await store.deleteGitHubToken();
        return;
      }

      final effectiveScope = tokenResult.scope.trim().isNotEmpty
          ? tokenResult.scope.trim()
          : requestedScope;
      await store.saveGitHubScope(effectiveScope);
      if (_isFlowStale(flowGen)) {
        await store.deleteGitHubToken();
        return;
      }

      if (!_isFlowStale(flowGen)) {
        await ref
            .read(gitHubReconnectRequiredProvider.notifier)
            .setRequired(required: false);
        await ref
            .read(gitHubRepoSkippedProvider.notifier)
            .setSkipped(skipped: false);
        state = state.copyWith(
          status: DeviceFlowStatus.success,
          clearError: true,
        );
        ref.invalidate(gitHubUserFutureProvider);
      }
    } catch (e) {
      if (!_isFlowStale(flowGen)) {
        state = state.copyWith(
          status: DeviceFlowStatus.error,
          errorMessage: GitHubErrorMapper.toFriendlyMessage(e),
        );
      }
    }
  }

  void cancel() {
    _cancelled = true;
    _flowGeneration++;
    _activePollCancelToken?.cancel('Sign-in cancelled by user');
    _activePollCancelToken = null;
    _pollSignal?.triggerNow();
    state = const GitHubDeviceFlowState();
  }

  Future<void> disconnect() async {
    _cancelled = true;
    _flowGeneration++;
    _activePollCancelToken?.cancel('Account disconnected');
    _activePollCancelToken = null;
    _pollSignal?.triggerNow();
    if (mounted) {
      state = const GitHubDeviceFlowState();
    }

    final store = ref.read(secureStoreProvider);
    await store.deleteGitHubToken();
    await ref
        .read(gitHubReconnectRequiredProvider.notifier)
        .setRequired(required: false);
    await ref
        .read(gitHubRepoSkippedProvider.notifier)
        .setSkipped(skipped: false);

    final db = ref.read(databaseProvider);
    await db.repoSettingsDao.updateSettings(
      const RepoSettingsCompanion(
        repoOwner: Value(''),
        repoName: Value(''),
      ),
    );

    ref.invalidate(gitHubUserFutureProvider);
    ref.invalidate(repoSettingsStreamProvider);
    ref.invalidate(gitHubLastPushSummaryProvider);
  }

  /// Signs out of the current GitHub account and resets state so the user can
  /// immediately pair with a different GitHub account.
  Future<void> switchAccount() async {
    await disconnect();
  }

  /// Marks post-sign-in repository configuration as deferred so Code Orbit keeps
  /// working smoothly offline/locally without a GitHub repository.
  Future<void> skipRepoSelection() async {
    await ref
        .read(gitHubRepoSkippedProvider.notifier)
        .setSkipped(skipped: true);
  }
}

final githubDeviceFlowProvider = StateNotifierProvider.autoDispose<
    GitHubDeviceFlowNotifier, GitHubDeviceFlowState>((ref) {
  return GitHubDeviceFlowNotifier(ref);
});
