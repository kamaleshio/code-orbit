import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/latency_tracker.dart';
import 'package:codeorbit/core/services/storage_guard.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/retry.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Repository serializing writes through a sequential queue, guarding disk headroom,
/// and propagating traceable operationIds across database writes.
class ActivityRepository {
  ActivityRepository(this._db);

  final AppDatabase _db;
  Future<void>? _pendingWrite;
  static const _uuid = Uuid();

  Future<T> _enqueueWrite<T>(
    String operationName,
    String operationId,
    Future<T> Function() writeOp,
  ) async {
    final previous = _pendingWrite;
    final completer = Completer<void>();
    _pendingWrite = completer.future;

    if (previous != null) {
      try {
        await previous;
      } catch (_) {
        // Errors from prior operations do not block queue progression
      }
    }

    final sw = Stopwatch()..start();
    AppLogger.instance.info(
      'db_write_queued',
      operationId: operationId,
      feature: 'activity_repo',
      message: operationName,
    );

    try {
      final result = await StorageGuard.guardWrite(
        () => RetryHelper.retry(action: writeOp),
      );
      sw.stop();
      final duration = sw.elapsedMilliseconds;
      LatencyTracker.instance.record('db_write', duration);
      AppLogger.instance.info(
        'db_write_success',
        operationId: operationId,
        feature: 'activity_repo',
        message: operationName,
        durationMs: duration,
      );
      return result;
    } catch (e) {
      sw.stop();
      AppLogger.instance.error(
        'db_write_failed',
        operationId: operationId,
        feature: 'activity_repo',
        error: e,
        durationMs: sw.elapsedMilliseconds,
      );
      rethrow;
    } finally {
      completer.complete();
    }
  }

  Future<ActivityEntry?> getActivityById(String id) {
    return _db.activityDao.getActivityById(id);
  }

  Future<int> insertActivity(
    ActivitiesCompanion companion, {
    String? operationId,
  }) {
    final opId = operationId ?? _uuid.v4();
    return _enqueueWrite(
      'insertActivity',
      opId,
      () => _db.activityDao.insertActivity(companion, operationId: opId),
    );
  }

  Future<bool> updateActivity(
    ActivitiesCompanion companion, {
    String? operationId,
  }) {
    final opId = operationId ?? _uuid.v4();
    return _enqueueWrite(
      'updateActivity',
      opId,
      () => _db.activityDao.updateActivity(companion, operationId: opId),
    );
  }

  Future<int> deleteActivity(
    String id, {
    String? operationId,
  }) {
    final opId = operationId ?? _uuid.v4();
    return _enqueueWrite(
      'deleteActivity',
      opId,
      () => _db.activityDao.deleteActivity(id, operationId: opId),
    );
  }

  Future<int> restoreActivity(
    ActivityEntry entry, {
    String? operationId,
  }) {
    final opId = operationId ?? _uuid.v4();
    return _enqueueWrite(
      'restoreActivity',
      opId,
      () => _db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: entry.id,
          title: entry.title,
          platform: entry.platform,
          topic: entry.topic,
          difficulty: entry.difficulty,
          completionDate: entry.completionDate,
          problemUrl: Value(entry.problemUrl),
          notes: Value(entry.notes),
          timeSpentMinutes: Value(entry.timeSpentMinutes),
          source: Value(entry.source),
          externalId: Value(entry.externalId),
          problemNumber: Value(entry.problemNumber),
          slug: Value(entry.slug),
          canonicalKey: Value(entry.canonicalKey),
          firstAcceptedAt: Value(entry.firstAcceptedAt),
          solvedAt: Value(entry.solvedAt),
          language: Value(entry.language),
          runtimeMs: Value(entry.runtimeMs),
          runtimePercentile: Value(entry.runtimePercentile),
          memoryBytes: Value(entry.memoryBytes),
          memoryPercentile: Value(entry.memoryPercentile),
          tags: Value(entry.tags),
          solutionCode: Value(entry.solutionCode),
          githubSyncState: Value(entry.githubSyncState),
          githubCommitSha: Value(entry.githubCommitSha),
          githubCommitUrl: Value(entry.githubCommitUrl),
          githubPath: Value(entry.githubPath),
          lastPushedContentHash: Value(entry.lastPushedContentHash),
          createdAt: Value(entry.createdAt),
        ),
        operationId: opId,
      ),
    );
  }

  Future<int> deleteAllActivities({String? operationId}) {
    final opId = operationId ?? _uuid.v4();
    return _enqueueWrite(
      'deleteAllActivities',
      opId,
      () => _db.activityDao.deleteAllActivities(operationId: opId),
    );
  }
}

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ActivityRepository(db);
});
