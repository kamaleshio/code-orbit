import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/domain/deduplicator.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Parsed payload from LeetCode's `/submissions/detail/{id}/check/` response
/// or DOM observer.
class LeetCodeSubmissionCheckEvent {
  const LeetCodeSubmissionCheckEvent({
    required this.state,
    required this.statusMsg,
    required this.statusCode,
    this.submissionId,
    this.language,
    this.code,
    this.runtimeMs,
    this.runtimeDisplay,
    this.runtimePercentile,
    this.memoryBytes,
    this.memoryDisplay,
    this.memoryPercentile,
    this.timestampSeconds,
  });

  factory LeetCodeSubmissionCheckEvent.fromJson(Map<String, dynamic> json) {
    final state = (json['state'] as String? ?? '').toUpperCase();
    final statusMsg = (json['status_msg'] as String? ?? '').trim();
    final statusCode = (json['status_code'] as num?)?.toInt() ?? 0;

    final rawRuntime = json['status_runtime']?.toString();
    final parsedRuntimeMs = _parseRuntimeMs(rawRuntime);
    final rawMemory = json['status_memory']?.toString();
    final parsedMemoryBytes = _parseMemoryBytes(rawMemory);

    return LeetCodeSubmissionCheckEvent(
      state: state,
      statusMsg: statusMsg,
      statusCode: statusCode,
      submissionId: json['submission_id']?.toString(),
      language: json['lang']?.toString() ?? json['pretty_lang']?.toString(),
      code: json['code']?.toString(),
      runtimeMs: parsedRuntimeMs,
      runtimeDisplay: rawRuntime,
      runtimePercentile: (json['runtime_percentile'] as num?)?.toDouble(),
      memoryBytes: parsedMemoryBytes,
      memoryDisplay: rawMemory,
      memoryPercentile: (json['memory_percentile'] as num?)?.toDouble(),
      timestampSeconds: (json['task_finish_time'] as num?)?.toInt(),
    );
  }

  final String state;
  final String statusMsg;
  final int statusCode;
  final String? submissionId;
  final String? language;
  final String? code;
  final int? runtimeMs;
  final String? runtimeDisplay;
  final double? runtimePercentile;
  final int? memoryBytes;
  final String? memoryDisplay;
  final double? memoryPercentile;
  final int? timestampSeconds;

  bool get isCompleted =>
      state == 'SUCCESS' || statusCode != 0 || statusMsg.isNotEmpty;

  /// Strict guard: ONLY Accepted (`status_code == 10` or `status_msg == 'Accepted'`) counts.
  bool get isAccepted =>
      isCompleted &&
      (statusCode == 10 || statusMsg.toLowerCase() == 'accepted');

  static int? _parseRuntimeMs(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final match = RegExp(r'(\d+)').firstMatch(raw);
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  static int? _parseMemoryBytes(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final match = RegExp(r'([\d.]+)').firstMatch(raw);
    final val = match != null ? double.tryParse(match.group(1)!) : null;
    if (val == null) return null;
    if (raw.toLowerCase().contains('kb')) {
      return (val * 1024).round();
    }
    return (val * 1024 * 1024).round();
  }
}

/// Outcome of persisting and optionally pushing an Accepted LeetCode submission.
class AcceptedSolveSaveOutcome {
  const AcceptedSolveSaveOutcome({
    required this.activity,
    required this.pushed,
    required this.pendingPush,
    required this.attemptNumber,
    this.repoFullName,
    this.commitUrl,
    this.errorMessage,
  });

  final ActivityEntry activity;
  final bool pushed;
  final bool pendingPush;
  final int attemptNumber;
  final String? repoFullName;
  final String? commitUrl;
  final String? errorMessage;
}

/// Coordinates Accepted-only detection, non-Accepted attempt tracking,
/// single-row deduplication, `pending_push` durability, and GitHub Contents API push.
class LeetCodeSolveRecorder {
  LeetCodeSolveRecorder({
    required AppDatabase db,
    required GitHubSyncPipeline githubPipeline,
  })  : _db = db,
        _githubPipeline = githubPipeline;

  final AppDatabase _db;
  final GitHubSyncPipeline _githubPipeline;
  static const _uuid = Uuid();

  /// Records a verified Accepted solve (never non-Accepted!) into local SQLite,
  /// deduplicating on `(platform, titleSlug)` so re-solving updates in place, and
  /// pushes to GitHub if consented.
  Future<AcceptedSolveSaveOutcome> recordAcceptedAndPush({
    required PlatformProblemDetail problem,
    required LeetCodeSubmissionCheckEvent submission,
    required int attemptNumber,
    required bool autoPushToGitHub,
  }) async {
    if (!submission.isAccepted) {
      throw StateError(
        'Refusing to save or push non-Accepted submission: ${submission.statusMsg}',
      );
    }

    final solvedAt = submission.timestampSeconds != null
        ? DateTime.fromMillisecondsSinceEpoch(
            submission.timestampSeconds! * 1000,
            isUtc: true,
          ).toLocal()
        : DateTime.now();
    final localDay = DateTime(solvedAt.year, solvedAt.month, solvedAt.day);
    final extId = (submission.submissionId != null &&
            submission.submissionId!.trim().isNotEmpty)
        ? submission.submissionId!.trim()
        : '${problem.titleSlug}-${solvedAt.millisecondsSinceEpoch}';

    final canonicalKey = CanonicalProblemIdentity.computeKey(
      platform: 'LeetCode',
      slug: problem.titleSlug,
      problemNumber: problem.problemNumber,
      url: problem.problemUrl,
      title: problem.title,
      externalId: extId,
    );

    final primaryTopic =
        problem.tags.isNotEmpty ? problem.tags.first : 'General';
    final tagsJson = problem.tags.isNotEmpty
        ? '[${problem.tags.map((t) => '"${t.replaceAll('"', '')}"').join(',')}]'
        : null;
    final notesLine =
        attemptNumber > 1 ? 'Accepted on attempt #$attemptNumber' : null;

    var saved = await _db.transaction(() async {
      final existing = await _db.activityDao.getAllActivities();
      final dedup = ActivityDeduplicator.evaluate(
        existingActivities: existing,
        platform: 'LeetCode',
        externalId: extId,
        slug: problem.titleSlug,
        solvedAt: solvedAt,
        title: problem.title,
        problemNumber: problem.problemNumber,
        url: problem.problemUrl,
      );

      String activityId;
      if (dedup.matchedEntry != null &&
          dedup.action != DeduplicationAction.insertNew) {
        final matched = dedup.matchedEntry!;
        activityId = matched.id;
        final firstAccepted = matched.firstAcceptedAt ?? matched.completionDate;
        await _db.activityDao.updateActivity(
          ActivitiesCompanion(
            id: Value(activityId),
            title: Value(problem.title),
            platform: const Value('LeetCode'),
            topic: Value(primaryTopic),
            difficulty: Value(problem.difficulty),
            problemUrl: Value(problem.problemUrl),
            externalId: Value(extId),
            problemNumber: Value(problem.problemNumber),
            slug: Value(problem.titleSlug),
            canonicalKey: Value(matched.canonicalKey ?? canonicalKey),
            firstAcceptedAt: Value(firstAccepted),
            solvedAt: Value(solvedAt),
            language: Value(submission.language),
            runtimeMs: Value(submission.runtimeMs),
            runtimePercentile: Value(submission.runtimePercentile),
            memoryBytes: Value(submission.memoryBytes),
            memoryPercentile: Value(submission.memoryPercentile),
            tags: tagsJson != null ? Value(tagsJson) : const Value.absent(),
            solutionCode: Value(submission.code),
            notes: matched.notes == null && notesLine != null
                ? Value(notesLine)
                : const Value.absent(),
            githubSyncState: autoPushToGitHub
                ? const Value('pending_push')
                : const Value('none'),
          ),
        );
      } else {
        activityId = _uuid.v4();
        await _db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: activityId,
            title: problem.title,
            platform: 'LeetCode',
            topic: primaryTopic,
            difficulty: problem.difficulty,
            completionDate: localDay,
            problemUrl: Value(problem.problemUrl),
            notes: Value(notesLine),
            source: const Value('synced'),
            externalId: Value(extId),
            problemNumber: Value(problem.problemNumber),
            slug: Value(problem.titleSlug),
            canonicalKey: Value(canonicalKey),
            firstAcceptedAt: Value(solvedAt),
            solvedAt: Value(solvedAt),
            language: Value(submission.language),
            runtimeMs: Value(submission.runtimeMs),
            runtimePercentile: Value(submission.runtimePercentile),
            memoryBytes: Value(submission.memoryBytes),
            memoryPercentile: Value(submission.memoryPercentile),
            tags: Value(tagsJson),
            solutionCode: Value(submission.code),
            githubSyncState: autoPushToGitHub
                ? const Value('pending_push')
                : const Value('none'),
          ),
        );
      }

      await _db.foundationDao.recordPracticeEvent(
        PracticeEventsCompanion.insert(
          id: _uuid.v4(),
          canonicalKey: canonicalKey,
          platform: 'leetcode',
          externalSubmissionId: Value(extId),
          occurredAt: solvedAt,
          language: Value(submission.language ?? 'unknown'),
          status: const Value('accepted'),
          runtimeMs: Value(submission.runtimeMs),
          memoryBytes: Value(submission.memoryBytes),
          source: const Value('leetcode_webview'),
        ),
      );

      final resolved = await _db.activityDao.getActivityById(activityId) ??
          await _db.activityDao.getActivityByCanonicalKey(canonicalKey);
      if (resolved == null) {
        throw StateError('Failed to persist accepted submission $extId.');
      }
      return resolved;
    });
    final activityId = saved.id;
    if (!autoPushToGitHub) {
      return AcceptedSolveSaveOutcome(
        activity: saved,
        pushed: false,
        pendingPush: false,
        attemptNumber: attemptNumber,
      );
    }

    final settings = await _db.repoSettingsDao.getSettings();
    final repoFull =
        (settings.repoOwner.isNotEmpty && settings.repoName.isNotEmpty)
            ? '${settings.repoOwner}/${settings.repoName}'
            : null;

    try {
      final pushRes = await _githubPipeline.pushActivity(saved);
      saved = (await _db.activityDao.getActivityById(activityId)) ?? saved;

      if (pushRes.success) {
        return AcceptedSolveSaveOutcome(
          activity: saved,
          pushed: true,
          pendingPush: false,
          attemptNumber: attemptNumber,
          repoFullName: repoFull,
          commitUrl: pushRes.commitUrl ?? saved.githubCommitUrl,
        );
      }

      unawaited(_githubPipeline.retryPendingWithBackoff());
      return AcceptedSolveSaveOutcome(
        activity: saved,
        pushed: false,
        pendingPush: true,
        attemptNumber: attemptNumber,
        repoFullName: repoFull,
        errorMessage: pushRes.error ?? 'Saved locally. Will push when online.',
      );
    } catch (e) {
      unawaited(_githubPipeline.retryPendingWithBackoff());
      return AcceptedSolveSaveOutcome(
        activity: saved,
        pushed: false,
        pendingPush: true,
        attemptNumber: attemptNumber,
        repoFullName: repoFull,
        errorMessage: GitHubErrorMapper.toFriendlyMessage(e),
      );
    }
  }
}
