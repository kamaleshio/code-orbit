import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_file_formatter.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

/// Persisted summary of the most recent GitHub push attempt.
class GitHubLastPushSummary {
  const GitHubLastPushSummary({
    this.pushedCount = 0,
    this.pushedAt,
    this.lastError,
    this.needsPrivateReauth = false,
  });

  final int pushedCount;
  final DateTime? pushedAt;
  final String? lastError;
  final bool needsPrivateReauth;
}

/// Summary returned from a single `pushAllPending` batch run.
class GitHubBatchPushResult {
  const GitHubBatchPushResult({
    required this.pushed,
    required this.skipped,
    required this.failed,
    required this.codeMissingCount,
    required this.codeMissingTitles,
    required this.errors,
    this.needsPrivateReauth = false,
    this.repoFullName = '',
  });

  final int pushed;
  final int skipped;
  final int failed;
  final int codeMissingCount;
  final List<String> codeMissingTitles;
  final List<String> errors;
  final bool needsPrivateReauth;
  final String repoFullName;
}

/// Single-writer serialized GitHub push engine using the Git Data API
/// (`blobs -> tree -> commit -> updateRef`).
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

  static const _prefLastCount = 'gh_last_push_count';
  static const _prefLastAtMs = 'gh_last_push_at_ms';
  static const _prefLastError = 'gh_last_push_error';
  static const _prefNeedsPrivateReauth = 'gh_last_push_needs_private_reauth';

  Future<void> _queueTail = Future<void>.value();
  DateTime _lastWriteTime = DateTime.fromMillisecondsSinceEpoch(0);
  bool _retryRunning = false;

  Future<T> _enqueue<T>(Future<T> Function() job) {
    final completer = Completer<T>();
    _queueTail = _queueTail.then((_) async {
      try {
        final result = await job();
        completer.complete(result);
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  Future<void> _enforceWriteSpacing() async {
    const minSpacing = Duration(seconds: 1);
    final elapsed = DateTime.now().difference(_lastWriteTime);
    if (elapsed < minSpacing) {
      await _delayFn(minSpacing - elapsed);
    }
    _lastWriteTime = DateTime.now();
  }

  static Future<GitHubLastPushSummary> loadLastPushSummary() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final count = prefs.getInt(_prefLastCount) ?? 0;
      final atMs = prefs.getInt(_prefLastAtMs);
      final err = prefs.getString(_prefLastError);
      final needsPrivate = prefs.getBool(_prefNeedsPrivateReauth) ?? false;
      return GitHubLastPushSummary(
        pushedCount: count,
        pushedAt:
            atMs != null ? DateTime.fromMillisecondsSinceEpoch(atMs) : null,
        lastError: err,
        needsPrivateReauth: needsPrivate,
      );
    } catch (_) {
      return const GitHubLastPushSummary();
    }
  }

  static Future<void> _saveLastPushSummary({
    int? pushedCount,
    DateTime? pushedAt,
    String? lastError,
    bool needsPrivateReauth = false,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (pushedCount != null && pushedCount > 0) {
        await prefs.setInt(_prefLastCount, pushedCount);
        await prefs.setInt(
          _prefLastAtMs,
          (pushedAt ?? DateTime.now()).millisecondsSinceEpoch,
        );
      }
      if (lastError == null || lastError.isEmpty) {
        await prefs.remove(_prefLastError);
      } else {
        await prefs.setString(_prefLastError, lastError);
      }
      await prefs.setBool(_prefNeedsPrivateReauth, needsPrivateReauth);
    } catch (_) {}
  }

  Future<({String? name, String? email})> _resolveAuthor(String token) async {
    try {
      final client = _authClient ?? GitHubAuthClient();
      final user = await client.fetchAuthenticatedUser(token);
      final name = (user.name != null && user.name!.trim().isNotEmpty)
          ? user.name!.trim()
          : user.login;
      return (name: name, email: user.noreplyCommitEmail);
    } catch (_) {
      return (name: null, email: null);
    }
  }

  bool _hasValidCode(ActivityEntry activity) =>
      activity.solutionCode != null && activity.solutionCode!.trim().isNotEmpty;

  Future<void> _setSyncState(
    String activityId,
    String state,
    String operationId,
  ) async {
    await _db.activityDao.updateActivity(
      ActivitiesCompanion(
        id: Value(activityId),
        githubSyncState: Value(state),
      ),
      operationId: operationId,
    );
  }

  /// Pushes a single activity to GitHub atomically through the serialized writer queue.
  Future<
      ({
        bool success,
        bool skipped,
        bool codeMissing,
        String? commitSha,
        String? commitUrl,
        String? error,
      })> pushActivity(
    ActivityEntry activity, {
    String? operationId,
  }) {
    return _enqueue(
      () => _pushSingleInternal(activity, operationId: operationId),
    );
  }

  Future<
      ({
        bool success,
        bool skipped,
        bool codeMissing,
        String? commitSha,
        String? commitUrl,
        String? error,
      })> _pushSingleInternal(
    ActivityEntry activity, {
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final sw = Stopwatch()..start();

    if (!_hasValidCode(activity)) {
      await _setSyncState(activity.id, 'code_missing', opId);
      return (
        success: false,
        skipped: false,
        codeMissing: true,
        commitSha: null,
        commitUrl: null,
        error: 'Solution code is missing for ${activity.title}.',
      );
    }

    try {
      final settings = await _db.repoSettingsDao.getSettings();
      if (settings.repoOwner.isEmpty || settings.repoName.isEmpty) {
        await _setSyncState(activity.id, 'pending_push', opId);
        return (
          success: false,
          skipped: false,
          codeMissing: false,
          commitSha: null,
          commitUrl: null,
          error: 'GitHub repository target is not configured.',
        );
      }

      final token = await _secureStore.getGitHubToken();
      if (token == null || token.isEmpty) {
        await _setSyncState(activity.id, 'pending_push', opId);
        return (
          success: false,
          skipped: false,
          codeMissing: false,
          commitSha: null,
          commitUrl: null,
          error: 'Sign in again',
        );
      }

      final prepared = await _prepareFormatted(activity, settings);
      if (activity.lastPushedContentHash == prepared.contentHash &&
          activity.githubSyncState == 'synced') {
        return (
          success: true,
          skipped: true,
          codeMissing: false,
          commitSha: activity.githubCommitSha,
          commitUrl: activity.githubCommitUrl,
          error: null,
        );
      }

      await _setSyncState(activity.id, 'pushing', opId);
      final textFilesToPush = Map<String, String>.from(prepared.textFiles);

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
      await _enforceWriteSpacing();

      final commitRes = await _gitDataClient.commitFilesAtomically(
        owner: settings.repoOwner,
        repo: settings.repoName,
        branch: settings.defaultBranch,
        commitMessage: commitMessage,
        textFiles: textFilesToPush,
        binaryBase64Files: prepared.binaryBase64Files,
        authorName: author.name,
        authorEmail: author.email,
        authorDate: activity.solvedAt ?? activity.completionDate,
        operationId: opId,
      );

      await _db.activityDao.updateActivity(
        ActivitiesCompanion(
          id: Value(activity.id),
          githubSyncState: const Value('synced'),
          githubCommitSha: Value(commitRes.commitSha),
          githubCommitUrl: Value(commitRes.commitUrl),
          githubPath: Value(prepared.problemFolderPath),
          lastPushedContentHash: Value(prepared.contentHash),
        ),
        operationId: opId,
      );

      await _saveLastPushSummary(pushedCount: 1);

      sw.stop();
      AppLogger.instance.info(
        'github_push_success',
        operationId: opId,
        feature: 'github_sync_pipeline',
        durationMs: sw.elapsedMilliseconds,
        message:
            'Pushed ${activity.title} in single commit (${commitRes.commitSha})',
      );

      return (
        success: true,
        skipped: false,
        codeMissing: false,
        commitSha: commitRes.commitSha,
        commitUrl: commitRes.commitUrl,
        error: null,
      );
    } catch (e, stack) {
      sw.stop();
      final isUnauthorized =
          (e is DioException && e.response?.statusCode == 401) ||
              (e is GitDataException && e.statusCode == 401) ||
              (e is GitHubAuthException && e.errorCode == '401');
      if (isUnauthorized) {
        try {
          await _secureStore.deleteGitHubToken();
        } catch (_) {}
      }
      final friendly = isUnauthorized
          ? 'Sign in again'
          : GitHubErrorMapper.toFriendlyMessage(e);
      await _setSyncState(activity.id, 'failed', opId);
      final scope = await _secureStore.getGitHubScope() ?? '';
      final is404 = friendly.contains('private repos need private access');
      await _saveLastPushSummary(
        lastError: friendly,
        needsPrivateReauth: is404 && !GitHubAuthClient.scopeIncludesRepo(scope),
      );
      AppLogger.instance.error(
        'github_push_error',
        operationId: opId,
        feature: 'github_sync_pipeline',
        durationMs: sw.elapsedMilliseconds,
        error: e,
        stackTrace: stack,
      );
      return (
        success: false,
        skipped: false,
        codeMissing: false,
        commitSha: null,
        commitUrl: null,
        error: friendly,
      );
    }
  }

  Future<FormattedProblemFiles> _prepareFormatted(
    ActivityEntry activity,
    RepoSettingsEntry settings,
  ) async {
    final problemKey = activity.slug ?? activity.title;
    final note = await _db.scratchpadDao.getNote(problemKey);
    final sketches = await _db.scratchpadDao.getSketchesForProblem(problemKey);
    final sketchesMap = <String, String>{};
    for (final s in sketches) {
      if (s.svgData.trim().isNotEmpty) {
        sketchesMap[s.name] = s.svgData;
      }
    }
    return GitHubFileFormatter.formatProblem(
      activity: activity,
      settings: settings,
      scratchpadMemo: note?.notes,
      sketchesByName: sketchesMap,
    );
  }

  /// Pushes all pending activities through the serialized writer queue:
  /// - Missing code -> marked `code_missing` (never pushed with placeholders)
  /// - 5 or fewer -> 1 commit per solution
  /// - > 5 -> batched in groups of up to 20 per atomic commit
  Future<GitHubBatchPushResult> pushAllPending({
    void Function(GitHubPushProgress progress)? onProgress,
    String? operationId,
  }) {
    return _enqueue(
      () => _pushAllInternal(onProgress: onProgress, operationId: operationId),
    );
  }

  Future<GitHubBatchPushResult> _pushAllInternal({
    void Function(GitHubPushProgress progress)? onProgress,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final settings = await _db.repoSettingsDao.getSettings();
    final repoFullName =
        (settings.repoOwner.isNotEmpty && settings.repoName.isNotEmpty)
            ? '${settings.repoOwner}/${settings.repoName}'
            : '';

    final pending = await _db.activityDao.getPendingSyncActivities();
    var pushed = 0;
    var skipped = 0;
    var failed = 0;
    final errors = <String>[];
    final codeMissingTitles = <String>[];

    // Check repository & token up front
    if (repoFullName.isEmpty) {
      const msg = 'GitHub repository target is not configured.';
      await _saveLastPushSummary(lastError: msg);
      return GitHubBatchPushResult(
        pushed: 0,
        skipped: 0,
        failed: pending.length,
        codeMissingCount: 0,
        codeMissingTitles: const [],
        errors: [msg],
      );
    }

    final token = await _secureStore.getGitHubToken();
    if (token == null || token.isEmpty) {
      const msg = 'Sign in again';
      await _saveLastPushSummary(lastError: msg);
      return GitHubBatchPushResult(
        pushed: 0,
        skipped: 0,
        failed: pending.length,
        codeMissingCount: 0,
        codeMissingTitles: const [],
        errors: [msg],
        repoFullName: repoFullName,
      );
    }

    // Separate code_missing and unchanged solves cleanly first.
    final actionable = <({ActivityEntry entry, FormattedProblemFiles files})>[];
    for (final act in pending) {
      if (!_hasValidCode(act)) {
        await _setSyncState(act.id, 'code_missing', opId);
        codeMissingTitles.add(act.title);
        continue;
      }
      final formatted = await _prepareFormatted(act, settings);
      if (act.lastPushedContentHash == formatted.contentHash &&
          act.githubSyncState == 'synced') {
        skipped++;
        continue;
      }
      actionable.add((entry: act, files: formatted));
    }

    if (actionable.isEmpty) {
      onProgress?.call(
        const GitHubPushProgress(
          currentIndex: 0,
          totalCount: 0,
          currentProblemTitle: '',
          isComplete: true,
        ),
      );
      return GitHubBatchPushResult(
        pushed: 0,
        skipped: skipped,
        failed: 0,
        codeMissingCount: codeMissingTitles.length,
        codeMissingTitles: codeMissingTitles,
        errors: const [],
        repoFullName: repoFullName,
      );
    }

    final author = await _resolveAuthor(token);
    var needsPrivateReauth = false;

    if (actionable.length <= 5) {
      for (var i = 0; i < actionable.length; i++) {
        final item = actionable[i];
        onProgress?.call(
          GitHubPushProgress(
            currentIndex: i + 1,
            totalCount: actionable.length,
            currentProblemTitle: item.entry.title,
          ),
        );
        final res = await _pushSingleInternal(item.entry, operationId: opId);
        if (res.success) {
          if (res.skipped) {
            skipped++;
          } else {
            pushed++;
          }
        } else if (res.codeMissing) {
          codeMissingTitles.add(item.entry.title);
        } else {
          failed++;
          if (res.error != null) {
            errors.add('${item.entry.title}: ${res.error}');
            if (res.error!.contains('private repos need private access')) {
              needsPrivateReauth = true;
            }
          }
        }
      }
    } else {
      // > 5 pending: push in batches of up to 20 per commit
      const batchSize = 20;
      final allActivities = await _db.activityDao.getAllActivities();
      for (var offset = 0; offset < actionable.length; offset += batchSize) {
        final end = (offset + batchSize).clamp(0, actionable.length);
        final batch = actionable.sublist(offset, end);

        onProgress?.call(
          GitHubPushProgress(
            currentIndex: end,
            totalCount: actionable.length,
            currentProblemTitle: batch.first.entry.title,
          ),
        );

        final mergedTextFiles = <String, String>{};
        final mergedBinaryFiles = <String, String>{};
        final platforms = <String>{};
        for (final item in batch) {
          await _setSyncState(item.entry.id, 'pushing', opId);
          mergedTextFiles.addAll(item.files.textFiles);
          mergedBinaryFiles.addAll(item.files.binaryBase64Files);
          platforms.add(item.entry.platform);
        }

        if (settings.syncReadme) {
          mergedTextFiles['README.md'] = GitHubFileFormatter.buildRootReadme(
            solvedActivities: allActivities,
            repoOwner: settings.repoOwner,
            repoName: settings.repoName,
          );
        }

        final platformLabel =
            platforms.length == 1 ? platforms.first : 'Code Orbit';
        final message =
            'Sync: add ${batch.length} solutions from $platformLabel';

        try {
          await _enforceWriteSpacing();
          final commitRes = await _gitDataClient.commitFilesAtomically(
            owner: settings.repoOwner,
            repo: settings.repoName,
            branch: settings.defaultBranch,
            commitMessage: message,
            textFiles: mergedTextFiles,
            binaryBase64Files: mergedBinaryFiles,
            authorName: author.name,
            authorEmail: author.email,
            authorDate:
                batch.last.entry.solvedAt ?? batch.last.entry.completionDate,
            operationId: opId,
          );

          for (final item in batch) {
            await _db.activityDao.updateActivity(
              ActivitiesCompanion(
                id: Value(item.entry.id),
                githubSyncState: const Value('synced'),
                githubCommitSha: Value(commitRes.commitSha),
                githubCommitUrl: Value(commitRes.commitUrl),
                githubPath: Value(item.files.problemFolderPath),
                lastPushedContentHash: Value(item.files.contentHash),
              ),
              operationId: opId,
            );
            pushed++;
          }
        } catch (e) {
          final isUnauthorized =
              (e is DioException && e.response?.statusCode == 401) ||
                  (e is GitDataException && e.statusCode == 401) ||
                  (e is GitHubAuthException && e.errorCode == '401');
          if (isUnauthorized) {
            try {
              await _secureStore.deleteGitHubToken();
            } catch (_) {}
          }
          final friendly = isUnauthorized
              ? 'Sign in again'
              : GitHubErrorMapper.toFriendlyMessage(e);
          if (friendly.contains('private repos need private access')) {
            needsPrivateReauth = true;
          }
          for (final item in batch) {
            await _setSyncState(item.entry.id, 'failed', opId);
            failed++;
          }
          errors.add(friendly);
        }
      }
    }

    onProgress?.call(
      GitHubPushProgress(
        currentIndex: actionable.length,
        totalCount: actionable.length,
        currentProblemTitle: '',
        isComplete: true,
      ),
    );

    final scope = await _secureStore.getGitHubScope() ?? '';
    final finalNeedsPrivate =
        needsPrivateReauth && !GitHubAuthClient.scopeIncludesRepo(scope);

    await _saveLastPushSummary(
      pushedCount: pushed > 0 ? pushed : null,
      lastError: errors.isNotEmpty ? errors.first : null,
      needsPrivateReauth: finalNeedsPrivate,
    );

    AppLogger.instance.info(
      'github_push_batch_complete',
      operationId: opId,
      feature: 'github_sync_pipeline',
      message:
          'Pushed: $pushed, Skipped: $skipped, CodeMissing: ${codeMissingTitles.length}, Failed: $failed',
    );

    return GitHubBatchPushResult(
      pushed: pushed,
      skipped: skipped,
      failed: failed,
      codeMissingCount: codeMissingTitles.length,
      codeMissingTitles: codeMissingTitles,
      errors: errors,
      needsPrivateReauth: finalNeedsPrivate,
      repoFullName: repoFullName,
    );
  }

  /// Schedules automatic exponential-backoff retry for `pending_push` / `failed` items.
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
