import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_file_formatter.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Progress callback for multi-problem GitHub auto-push operations.
class GitHubPushProgress {
  const GitHubPushProgress({
    required this.currentIndex,
    required this.totalCount,
    required this.currentProblemTitle,
    this.isComplete = false,
  });

  final int currentIndex;
  final int totalCount;
  final String currentProblemTitle;
  final bool isComplete;
}

/// Orchestrates pushing problem solutions, READMEs, notes, sketches, and the
/// root index README to GitHub via the Contents API with retry-safe queuing.
class GitHubSyncPipeline {
  GitHubSyncPipeline({
    required AppDatabase db,
    required GitDataClient gitDataClient,
    required SecureStore secureStore,
    GitHubAuthClient? authClient,
    Future<void> Function(Duration)? delayFn,
  })  : _db = db,
        _gitDataClient = gitDataClient,
        _secureStore = secureStore,
        _authClient = authClient,
        _delayFn = delayFn ?? Future<void>.delayed;

  final AppDatabase _db;
  final GitDataClient _gitDataClient;
  final SecureStore _secureStore;
  final GitHubAuthClient? _authClient;
  final Future<void> Function(Duration) _delayFn;
  static const _uuid = Uuid();
  bool _retryRunning = false;

  Future<({String? name, String? email})> _resolveAuthor(String token) async {
    try {
      final client = _authClient ?? GitHubAuthClient();
      final user = await client.fetchAuthenticatedUser(token);
      final name = (user.name != null && user.name!.trim().isNotEmpty)
          ? user.name!.trim()
          : user.login;
      final email = (user.email != null && user.email!.trim().isNotEmpty)
          ? user.email!.trim()
          : '${user.login}@users.noreply.github.com';
      return (name: name, email: email);
    } catch (_) {
      return (name: null, email: null);
    }
  }

  /// Pushes a single activity to GitHub via Contents API (`PUT /repos/{owner}/{repo}/contents/{path}`).
  Future<
      ({
        bool success,
        bool skipped,
        String? commitSha,
        String? commitUrl,
        String? error,
      })> pushActivity(
    ActivityEntry activity, {
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final sw = Stopwatch()..start();

    AppLogger.instance.info(
      'github_push_start',
      operationId: opId,
      feature: 'github_sync_pipeline',
      message: 'Preparing GitHub push for ${activity.title} (${activity.id})',
    );

    try {
      // 1. Verify repository configuration
      final settings = await _db.repoSettingsDao.getSettings();
      if (settings.repoOwner.isEmpty || settings.repoName.isEmpty) {
        await _markPendingPush(activity.id, opId);
        return (
          success: false,
          skipped: false,
          commitSha: null,
          commitUrl: null,
          error: 'GitHub repository target is not configured.',
        );
      }

      // 2. Verify authentication
      final token = await _secureStore.getGitHubToken();
      if (token == null || token.isEmpty) {
        await _markPendingPush(activity.id, opId);
        return (
          success: false,
          skipped: false,
          commitSha: null,
          commitUrl: null,
          error: 'Sign in again',
        );
      }

      // 3. Gather notes and sketches
      final problemKey = activity.slug ?? activity.title;
      final note = await _db.scratchpadDao.getNote(problemKey);
      final sketches =
          await _db.scratchpadDao.getSketchesForProblem(problemKey);
      final sketchesMap = <String, String>{};
      for (final s in sketches) {
        if (s.svgData.trim().isNotEmpty) {
          sketchesMap[s.name] = s.svgData;
        }
      }

      // 4. Format problem files
      final formatted = GitHubFileFormatter.formatProblem(
        activity: activity,
        settings: settings,
        scratchpadMemo: note?.notes,
        sketchesByName: sketchesMap,
      );

      // 5. Idempotency: hash before push
      if (activity.lastPushedContentHash == formatted.contentHash &&
          activity.githubSyncState == 'synced') {
        AppLogger.instance.info(
          'github_push_skipped_unchanged',
          operationId: opId,
          feature: 'github_sync_pipeline',
          message:
              'Files identical to previous commit (hash: ${formatted.contentHash}). Skipping push.',
        );
        return (
          success: true,
          skipped: true,
          commitSha: activity.githubCommitSha,
          commitUrl: activity.githubCommitUrl,
          error: null,
        );
      }

      final textFilesToPush = Map<String, String>.from(formatted.textFiles);

      // 6. Include top-level README.md index table in the same commit sequence
      if (settings.syncReadme) {
        final allActivities = await _db.activityDao.getAllActivities();
        textFilesToPush['README.md'] = GitHubFileFormatter.buildRootReadme(
          solvedActivities: allActivities,
          repoOwner: settings.repoOwner,
          repoName: settings.repoName,
        );
      }

      final isUpdate = activity.githubCommitSha != null &&
          activity.githubCommitSha!.isNotEmpty;
      final commitMessage = GitHubFileFormatter.buildCommitMessage(
        problemNumber: activity.problemNumber,
        problemTitle: activity.title,
        difficulty: activity.difficulty,
        language: activity.language,
        isUpdate: isUpdate,
      );

      final author = await _resolveAuthor(token);

      var lastCommitSha = '';
      String? primaryCommitUrl;
      for (final entry in textFilesToPush.entries) {
        final res = await _gitDataClient.putFileContent(
          owner: settings.repoOwner,
          repo: settings.repoName,
          branch: settings.defaultBranch,
          path: entry.key,
          content: entry.value,
          message: commitMessage,
          authorName: author.name,
          authorEmail: author.email,
        );
        if (res.commitSha.isNotEmpty) {
          lastCommitSha = res.commitSha;
        }
        if (entry.key != 'README.md' &&
            (primaryCommitUrl == null || entry.key.endsWith('README.md') == false)) {
          primaryCommitUrl = res.commitUrl ??
              (lastCommitSha.isNotEmpty
                  ? 'https://github.com/${settings.repoOwner}/${settings.repoName}/commit/$lastCommitSha'
                  : null);
        }
      }

      final resolvedUrl = primaryCommitUrl ??
          (lastCommitSha.isNotEmpty
              ? 'https://github.com/${settings.repoOwner}/${settings.repoName}/commit/$lastCommitSha'
              : 'https://github.com/${settings.repoOwner}/${settings.repoName}');

      // 7. Update activity record with synced status & commit URL
      await _db.activityDao.updateActivity(
        ActivitiesCompanion(
          id: Value(activity.id),
          githubSyncState: const Value('synced'),
          githubCommitSha: Value(lastCommitSha),
          githubCommitUrl: Value(resolvedUrl),
          githubPath: Value(formatted.problemFolderPath),
          lastPushedContentHash: Value(formatted.contentHash),
        ),
        operationId: opId,
      );

      sw.stop();
      AppLogger.instance.info(
        'github_push_success',
        operationId: opId,
        feature: 'github_sync_pipeline',
        durationMs: sw.elapsedMilliseconds,
        message: 'Successfully pushed ${activity.title} (SHA: $lastCommitSha)',
      );

      return (
        success: true,
        skipped: false,
        commitSha: lastCommitSha,
        commitUrl: resolvedUrl,
        error: null,
      );
    } catch (e, stack) {
      sw.stop();
      final friendly = GitHubErrorMapper.toFriendlyMessage(e);
      AppLogger.instance.error(
        'github_push_error',
        operationId: opId,
        feature: 'github_sync_pipeline',
        durationMs: sw.elapsedMilliseconds,
        error: e,
        stackTrace: stack,
      );

      // Preserve solve cleanly as pending_push so nothing is lost.
      await _markPendingPush(activity.id, opId);

      return (
        success: false,
        skipped: false,
        commitSha: null,
        commitUrl: null,
        error: friendly,
      );
    }
  }

  Future<void> _markPendingPush(String activityId, String operationId) async {
    await _db.activityDao.updateActivity(
      ActivitiesCompanion(
        id: Value(activityId),
        githubSyncState: const Value('pending_push'),
      ),
      operationId: operationId,
    );
  }

  /// Pushes all activities waiting in `pending_push`, `pending`, or `failed`.
  Future<({int pushed, int skipped, int failed, List<String> errors})>
      pushAllPending({
    void Function(GitHubPushProgress progress)? onProgress,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final pending = await _db.activityDao.getPendingSyncActivities();

    var pushed = 0;
    var skipped = 0;
    var failed = 0;
    final errors = <String>[];

    for (var i = 0; i < pending.length; i++) {
      final act = pending[i];
      onProgress?.call(
        GitHubPushProgress(
          currentIndex: i + 1,
          totalCount: pending.length,
          currentProblemTitle: act.title,
        ),
      );

      final res = await pushActivity(act, operationId: opId);
      if (res.success) {
        if (res.skipped) {
          skipped++;
        } else {
          pushed++;
        }
      } else {
        failed++;
        if (res.error != null) {
          errors.add('${act.title}: ${res.error}');
        }
      }
    }

    onProgress?.call(
      GitHubPushProgress(
        currentIndex: pending.length,
        totalCount: pending.length,
        currentProblemTitle: '',
        isComplete: true,
      ),
    );

    AppLogger.instance.info(
      'github_push_batch_complete',
      operationId: opId,
      feature: 'github_sync_pipeline',
      message: 'Pushed: $pushed, Skipped: $skipped, Failed: $failed',
    );

    return (
      pushed: pushed,
      skipped: skipped,
      failed: failed,
      errors: errors,
    );
  }

  /// Schedules automatic exponential-backoff retry for `pending_push` items.
  Future<void> retryPendingWithBackoff({int maxAttempts = 3}) async {
    if (_retryRunning) return;
    _retryRunning = true;
    try {
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        final pending = await _db.activityDao.getPendingSyncActivities();
        if (pending.isEmpty) return;

        await _delayFn(Duration(seconds: 2 * (1 << attempt)));
        final res = await pushAllPending();
        if (res.failed == 0) return;
      }
    } finally {
      _retryRunning = false;
    }
  }
}
