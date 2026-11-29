import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_importer.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// Tracks whether GitHub is connected with an authenticated user profile.
final gitHubUserFutureProvider = FutureProvider<GitHubUser?>((ref) async {
  final store = ref.watch(secureStoreProvider);
  final token = await store.getGitHubToken();
  if (token == null || token.isEmpty) return null;

  try {
    final client = ref.watch(githubAuthClientProvider);
    return await client.fetchAuthenticatedUser(token);
  } catch (_) {
    return null;
  }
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
    this.errorMessage,
    this.pollingStatus,
  });

  final DeviceFlowStatus status;
  final DeviceCodeResponse? deviceCodeResponse;
  final String? errorMessage;
  final String? pollingStatus;

  GitHubDeviceFlowState copyWith({
    DeviceFlowStatus? status,
    DeviceCodeResponse? deviceCodeResponse,
    String? errorMessage,
    String? pollingStatus,
    bool clearError = false,
  }) {
    return GitHubDeviceFlowState(
      status: status ?? this.status,
      deviceCodeResponse: deviceCodeResponse ?? this.deviceCodeResponse,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      pollingStatus: pollingStatus ?? this.pollingStatus,
    );
  }
}

class GitHubDeviceFlowNotifier extends StateNotifier<GitHubDeviceFlowState> {
  GitHubDeviceFlowNotifier(this.ref) : super(const GitHubDeviceFlowState());

  final Ref ref;
  bool _cancelled = false;

  Future<void> startFlow({String? clientId, bool publicOnly = false}) async {
    _cancelled = false;
    state = state.copyWith(
      status: DeviceFlowStatus.requesting,
      clearError: true,
      pollingStatus: null,
    );

    try {
      final authClient = ref.read(githubAuthClientProvider);
      final response = await authClient.requestDeviceCode(
        clientId: clientId,
        publicOnly: publicOnly,
      );

      state = state.copyWith(
        status: DeviceFlowStatus.codeReceived,
        deviceCodeResponse: response,
        pollingStatus: 'Waiting for authorization on GitHub...',
        clearError: true,
      );

      // Immediately begin polling in background
      unawaited(_pollForToken(response, clientId: clientId));
    } catch (e) {
      state = state.copyWith(
        status: DeviceFlowStatus.error,
        errorMessage: GitHubErrorMapper.toFriendlyMessage(e),
      );
    }
  }

  Future<void> _pollForToken(DeviceCodeResponse response,
      {String? clientId}) async {
    try {
      final authClient = ref.read(githubAuthClientProvider);
      final token = await authClient.pollForAccessToken(
        deviceCode: response.deviceCode,
        interval: response.interval,
        expiresIn: response.expiresIn,
        clientId: clientId,
        isCancelled: () => _cancelled,
        onStatus: (statusMessage) {
          if (!_cancelled && mounted) {
            state = state.copyWith(
              status: DeviceFlowStatus.polling,
              pollingStatus: statusMessage,
            );
          }
        },
      );

      // Save token securely
      final store = ref.read(secureStoreProvider);
      await store.saveGitHubToken(token);

      state =
          state.copyWith(status: DeviceFlowStatus.success, clearError: true);
      ref.invalidate(gitHubUserFutureProvider);
    } catch (e) {
      if (!_cancelled) {
        state = state.copyWith(
          status: DeviceFlowStatus.error,
          errorMessage: GitHubErrorMapper.toFriendlyMessage(e),
        );
      }
    }
  }

  void cancel() {
    _cancelled = true;
    state = const GitHubDeviceFlowState();
  }

  Future<void> disconnect() async {
    final store = ref.read(secureStoreProvider);
    await store.deleteGitHubToken();

    final db = ref.read(databaseProvider);
    await db.repoSettingsDao.updateSettings(
      const RepoSettingsCompanion(
        repoOwner: Value(''),
        repoName: Value(''),
      ),
    );

    ref.invalidate(gitHubUserFutureProvider);
    ref.invalidate(repoSettingsStreamProvider);
  }
}

final githubDeviceFlowProvider = StateNotifierProvider.autoDispose<
    GitHubDeviceFlowNotifier, GitHubDeviceFlowState>((ref) {
  return GitHubDeviceFlowNotifier(ref);
});
