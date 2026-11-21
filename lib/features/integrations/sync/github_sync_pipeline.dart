import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_file_formatter.dart';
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

/// Orchestrates atomic synchronization of problem solutions, READMEs, notes,
/// and sketches to GitHub using the low-level Git Data API.
/// Fulfills Bug-proofing 4 (atomic commit), 5 (hash before commit), and 6 (single error message).
class GitHubSyncPipeline {
  GitHubSyncPipeline({
    required AppDatabase db,
    required GitDataClient gitDataClient,
    required SecureStore secureStore,
  })  : _db = db,
        _gitDataClient = gitDataClient,
        _secureStore = secureStore;

  final AppDatabase _db;
  final GitDataClient _gitDataClient;
  final SecureStore _secureStore;
  static const _uuid = Uuid();

  /// Pushes a single activity to GitHub using an atomic commit.
  Future<({bool success, bool skipped, String? commitSha, String? error})>
      pushActivity(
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
        return (
          success: false,
          skipped: false,
          commitSha: null,
          error: 'GitHub repository target is not configured.',
        );
      }

      // 2. Verify authentication
      final token = await _secureStore.getGitHubToken();
      if (token == null || token.isEmpty) {
        await _db.activityDao.updateActivity(
          ActivitiesCompanion(
            id: Value(activity.id),
            githubSyncState: const Value('failed'),
          ),
          operationId: opId,
        );
        return (
          success: false,
          skipped: false,
          commitSha: null,
          error: 'GitHub account is not connected.',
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

      // 4. Format files
      final formatted = GitHubFileFormatter.formatProblem(
        activity: activity,
        settings: settings,
        scratchpadMemo: note?.notes,
        sketchesByName: sketchesMap,
      );

      // 5. Bug-proofing 5: Hash before commit check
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
          error: null,
        );
      }

      final textFilesToCommit = Map<String, String>.from(formatted.textFiles);

      // 6. Root README table update if enabled
      if (settings.syncReadme) {
        final allActivities = await _db.activityDao.getAllActivities();
        final rootReadme = GitHubFileFormatter.buildRootReadme(
          solvedActivities: allActivities,
          repoOwner: settings.repoOwner,
          repoName: settings.repoName,
        );
        textFilesToCommit['README.md'] = rootReadme;
      }

      // 7. Generate commit message
      var msg = settings.commitMessageTemplate;
      msg = msg.replaceAll('{platform}', activity.platform);
      msg = msg.replaceAll('{number}', activity.problemNumber ?? '');
      msg = msg.replaceAll('{problem}', activity.title);
      msg = msg.replaceAll('{difficulty}', activity.difficulty);
      msg = msg.replaceAll('  ', ' ').trim();
      if (msg.isEmpty) {
        msg = 'Solve ${activity.title} - Code Orbit';
      }

      // 8. Execute atomic commit via Git Data API
      final commitSha = await _gitDataClient.commitFilesAtomically(
        owner: settings.repoOwner,
        repo: settings.repoName,
        branch: settings.defaultBranch,
        commitMessage: msg,
        textFiles: textFilesToCommit,
        binaryBase64Files: formatted.binaryBase64Files,
        operationId: opId,
      );

      // 9. Update activity record with synced status
      await _db.activityDao.updateActivity(
        ActivitiesCompanion(
          id: Value(activity.id),
          githubSyncState: const Value('synced'),
          githubCommitSha: Value(commitSha),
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
        message: 'Successfully pushed ${activity.title} (SHA: $commitSha)',
      );

      return (
        success: true,
        skipped: false,
        commitSha: commitSha,
        error: null,
      );
    } catch (e, stack) {
      sw.stop();
      AppLogger.instance.error(
        'github_push_error',
        operationId: opId,
        feature: 'github_sync_pipeline',
        durationMs: sw.elapsedMilliseconds,
        error: e,
        stackTrace: stack,
      );

      // Record error on activity
      await _db.activityDao.updateActivity(
        ActivitiesCompanion(
          id: Value(activity.id),
          githubSyncState: const Value('failed'),
        ),
        operationId: opId,
      );

      return (
        success: false,
        skipped: false,
        commitSha: null,
        error: e.toString(),
      );
    }
  }

  /// Pushes all activities marked with `githubSyncState == 'pending'`.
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
        if (res.error != null) errors.add('${act.title}: ${res.error}');
      }
    }

    onProgress?.call(
      const GitHubPushProgress(
        currentIndex: 0,
        totalCount: 0,
        currentProblemTitle: '',
        isComplete: true,
      ),
    );

    return (pushed: pushed, skipped: skipped, failed: failed, errors: errors);
  }

  /// Pushes topic study notes, problem index, and templates to GitHub
  /// under `Topics/<topic>/`.
  Future<({bool success, String? commitSha, String? error})> syncTopic({
    required String topic,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();

    try {
      final token = await _secureStore.getGitHubToken();
      final settings = await _db.repoSettingsDao.getSettings();

      if (token == null ||
          token.isEmpty ||
          settings.repoOwner.isEmpty ||
          settings.repoName.isEmpty) {
        return (
          success: false,
          commitSha: null,
          error: 'GitHub repository is not configured.',
        );
      }

      final note = await _db.studyWorkspaceDao.getTopicNote(topic);
      final activities = await (_db.select(_db.activities)
            ..where((t) => t.tags.like('%$topic%')))
          .get();
      final templates = await _db.studyWorkspaceDao.getTemplatesForTopic(topic);

      final files = GitHubFileFormatter.formatTopicFiles(
        topic: topic,
        topicNoteMarkdown: note?.contentMarkdown ?? '',
        solvedActivities: activities,
        templates: templates,
      );

      final commitSha = await _gitDataClient.commitFilesAtomically(
        owner: settings.repoOwner,
        repo: settings.repoName,
        branch: settings.defaultBranch,
        commitMessage:
            'docs(topics): update study notes & templates for $topic - Code Orbit',
        textFiles: files,
        operationId: opId,
      );

      return (success: true, commitSha: commitSha, error: null);
    } catch (e) {
      AppLogger.instance.error(
        'github_topic_sync_failed',
        operationId: opId,
        feature: 'github_sync_pipeline',
        message: 'Failed to sync topic $topic: $e',
      );
      return (success: false, commitSha: null, error: e.toString());
    }
  }
}
