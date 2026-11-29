import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/models/activity_stats_summary.dart';
import 'package:codeorbit/core/database/tables/activities_table.dart';
import 'package:codeorbit/core/services/latency_tracker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:drift/drift.dart';

part 'activity_dao.g.dart';

@DriftAccessor(tables: [Activities])
class ActivityDao extends DatabaseAccessor<AppDatabase>
    with _$ActivityDaoMixin {
  ActivityDao(super.db);

  Future<int> insertActivity(
    ActivitiesCompanion entry, {
    String? operationId,
  }) async {
    final sw = Stopwatch()..start();
    try {
      final id = await into(activities).insert(entry);
      sw.stop();
      LatencyTracker.instance.record('db_write', sw.elapsedMilliseconds);
      if (operationId != null) {
        AppLogger.instance.debug(
          'dao_insert_success',
          operationId: operationId,
          feature: 'activity_dao',
          durationMs: sw.elapsedMilliseconds,
        );
      }
      return id;
    } catch (e) {
      sw.stop();
      if (operationId != null) {
        AppLogger.instance.error(
          'dao_insert_failed',
          operationId: operationId,
          feature: 'activity_dao',
          error: e,
          durationMs: sw.elapsedMilliseconds,
        );
      }
      rethrow;
    }
  }

  Future<bool> updateActivity(
    ActivitiesCompanion entry, {
    String? operationId,
  }) async {
    final sw = Stopwatch()..start();
    try {
      final rows = await (update(activities)
            ..where((tbl) => tbl.id.equals(entry.id.value)))
          .write(entry);
      final ok = rows > 0;
      sw.stop();
      LatencyTracker.instance.record('db_write', sw.elapsedMilliseconds);
      if (operationId != null) {
        AppLogger.instance.debug(
          'dao_update_success',
          operationId: operationId,
          feature: 'activity_dao',
          durationMs: sw.elapsedMilliseconds,
        );
      }
      return ok;
    } catch (e) {
      sw.stop();
      if (operationId != null) {
        AppLogger.instance.error(
          'dao_update_failed',
          operationId: operationId,
          feature: 'activity_dao',
          error: e,
          durationMs: sw.elapsedMilliseconds,
        );
      }
      rethrow;
    }
  }

  Future<int> deleteActivity(String id, {String? operationId}) async {
    final sw = Stopwatch()..start();
    try {
      final rows =
          await (delete(activities)..where((tbl) => tbl.id.equals(id))).go();
      sw.stop();
      LatencyTracker.instance.record('db_write', sw.elapsedMilliseconds);
      if (operationId != null) {
        AppLogger.instance.debug(
          'dao_delete_success',
          operationId: operationId,
          feature: 'activity_dao',
          durationMs: sw.elapsedMilliseconds,
        );
      }
      return rows;
    } catch (e) {
      sw.stop();
      if (operationId != null) {
        AppLogger.instance.error(
          'dao_delete_failed',
          operationId: operationId,
          feature: 'activity_dao',
          error: e,
          durationMs: sw.elapsedMilliseconds,
        );
      }
      rethrow;
    }
  }

  Future<int> deleteAllActivities({String? operationId}) async {
    final sw = Stopwatch()..start();
    try {
      final rows = await delete(activities).go();
      sw.stop();
      LatencyTracker.instance.record('db_write', sw.elapsedMilliseconds);
      if (operationId != null) {
        AppLogger.instance.debug(
          'dao_delete_all_success',
          operationId: operationId,
          feature: 'activity_dao',
          durationMs: sw.elapsedMilliseconds,
        );
      }
      return rows;
    } catch (e) {
      sw.stop();
      if (operationId != null) {
        AppLogger.instance.error(
          'dao_delete_all_failed',
          operationId: operationId,
          feature: 'activity_dao',
          error: e,
          durationMs: sw.elapsedMilliseconds,
        );
      }
      rethrow;
    }
  }

  Future<ActivityEntry?> getActivityById(String id) {
    return (select(activities)..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<ActivityEntry>> getAllActivities() {
    return (select(activities)
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.completionDate),
            (tbl) => OrderingTerm.desc(tbl.id),
          ]))
        .get();
  }

  Future<List<ActivityEntry>> getPendingSyncActivities() {
    return (select(activities)
          ..where((tbl) => tbl.githubSyncState
              .isIn(const ['pending', 'pending_push', 'failed']))
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.completionDate),
            (tbl) => OrderingTerm.desc(tbl.id),
          ]))
        .get();
  }

  Stream<List<ActivityEntry>> watchAllActivities() {
    return (select(activities)
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.completionDate),
            (tbl) => OrderingTerm.desc(tbl.id),
          ]))
        .watch();
  }

  SimpleSelectStatement<$ActivitiesTable, ActivityEntry> _buildFilterQuery({
    String? search,
    String? platform,
    String? topic,
    String? difficulty,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final query = select(activities);

    query.where((tbl) {
      final predicates = <Expression<bool>>[];

      if (search != null && search.trim().isNotEmpty) {
        final term = '%${search.trim().toLowerCase()}%';
        predicates.add(tbl.title.lower().like(term));
      }

      if (platform != null && platform.isNotEmpty && platform != 'All') {
        predicates.add(tbl.platform.equals(platform));
      }

      if (topic != null && topic.isNotEmpty && topic != 'All') {
        predicates.add(tbl.topic.equals(topic));
      }

      if (difficulty != null && difficulty.isNotEmpty && difficulty != 'All') {
        predicates.add(tbl.difficulty.equals(difficulty));
      }

      if (startDate != null) {
        predicates.add(tbl.completionDate.isBiggerOrEqualValue(startDate));
      }

      if (endDate != null) {
        predicates.add(tbl.completionDate.isSmallerOrEqualValue(endDate));
      }

      if (predicates.isEmpty) {
        return const Constant(true);
      }

      return Expression.and(predicates);
    });

    query.orderBy([
      (tbl) => OrderingTerm.desc(tbl.completionDate),
      (tbl) => OrderingTerm.desc(tbl.id),
    ]);
    return query;
  }

  Stream<List<ActivityEntry>> watchFilteredActivities({
    String? search,
    String? platform,
    String? topic,
    String? difficulty,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _buildFilterQuery(
      search: search,
      platform: platform,
      topic: topic,
      difficulty: difficulty,
      startDate: startDate,
      endDate: endDate,
    ).watch();
  }

  Future<List<ActivityEntry>> getFilteredActivities({
    String? search,
    String? platform,
    String? topic,
    String? difficulty,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _buildFilterQuery(
      search: search,
      platform: platform,
      topic: topic,
      difficulty: difficulty,
      startDate: startDate,
      endDate: endDate,
    ).get();
  }

  /// Keyset pagination (date + id) for history screen.
  Future<List<ActivityEntry>> getPagedActivities({
    int limit = 30,
    DateTime? lastDate,
    String? lastId,
    String? search,
    String? platform,
    String? topic,
    String? difficulty,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final query = select(activities);

    query.where((tbl) {
      final predicates = <Expression<bool>>[];

      if (search != null && search.trim().isNotEmpty) {
        final term = '%${search.trim().toLowerCase()}%';
        predicates.add(tbl.title.lower().like(term));
      }
      if (platform != null && platform.isNotEmpty && platform != 'All') {
        predicates.add(tbl.platform.equals(platform));
      }
      if (topic != null && topic.isNotEmpty && topic != 'All') {
        predicates.add(tbl.topic.equals(topic));
      }
      if (difficulty != null && difficulty.isNotEmpty && difficulty != 'All') {
        predicates.add(tbl.difficulty.equals(difficulty));
      }
      if (startDate != null) {
        predicates.add(tbl.completionDate.isBiggerOrEqualValue(startDate));
      }
      if (endDate != null) {
        predicates.add(tbl.completionDate.isSmallerOrEqualValue(endDate));
      }

      // Keyset cursor predicate: (date < lastDate) OR (date == lastDate AND id < lastId)
      if (lastDate != null && lastId != null) {
        final dateBefore = tbl.completionDate.isSmallerThanValue(lastDate);
        final sameDateSmallerId = Expression.and([
          tbl.completionDate.equals(lastDate),
          tbl.id.isSmallerThanValue(lastId),
        ]);
        predicates.add(Expression.or([dateBefore, sameDateSmallerId]));
      }

      if (predicates.isEmpty) {
        return const Constant(true);
      }
      return Expression.and(predicates);
    });

    query.orderBy([
      (tbl) => OrderingTerm.desc(tbl.completionDate),
      (tbl) => OrderingTerm.desc(tbl.id),
    ]);
    query.limit(limit);

    return query.get();
  }

  /// Single aggregate query computing difficulty splits and total minutes.
  Future<ActivityStatsSummary> getActivityStatsSummary() async {
    final sw = Stopwatch()..start();
    final result = await customSelect('''
      SELECT 
        COUNT(*) AS total_count,
        COALESCE(SUM(time_spent_minutes), 0) AS total_minutes,
        COALESCE(SUM(CASE WHEN LOWER(difficulty) LIKE '%easy%' THEN 1 ELSE 0 END), 0) AS easy_count,
        COALESCE(SUM(CASE WHEN LOWER(difficulty) NOT LIKE '%easy%' AND LOWER(difficulty) NOT LIKE '%hard%' THEN 1 ELSE 0 END), 0) AS medium_count,
        COALESCE(SUM(CASE WHEN LOWER(difficulty) NOT LIKE '%easy%' AND LOWER(difficulty) LIKE '%hard%' THEN 1 ELSE 0 END), 0) AS hard_count
      FROM activities;
    ''').getSingle();
    sw.stop();
    LatencyTracker.instance.record('db_stats_summary', sw.elapsedMilliseconds);

    return ActivityStatsSummary(
      totalCount: result.read<int>('total_count'),
      totalMinutes: result.read<int>('total_minutes'),
      easyCount: result.read<int>('easy_count'),
      mediumCount: result.read<int>('medium_count'),
      hardCount: result.read<int>('hard_count'),
    );
  }

  /// Single GROUP BY query for platform distribution.
  Future<Map<String, int>> getPlatformDistribution() async {
    final rows = await customSelect('''
      SELECT platform, COUNT(*) AS count
      FROM activities
      GROUP BY platform;
    ''').get();

    return {
      for (final row in rows)
        row.read<String>('platform'): row.read<int>('count'),
    };
  }

  /// Single GROUP BY query for topic distribution.
  Future<Map<String, int>> getTopicDistribution({int limit = 10}) async {
    final rows = await customSelect('''
      SELECT topic, COUNT(*) AS count
      FROM activities
      GROUP BY topic
      ORDER BY count DESC
      LIMIT $limit;
    ''').get();

    return {
      for (final row in rows) row.read<String>('topic'): row.read<int>('count'),
    };
  }

  Future<List<DateTime>> getAllCompletionDates() async {
    final query = selectOnly(activities, distinct: true)
      ..addColumns([activities.completionDate])
      ..orderBy([OrderingTerm.desc(activities.completionDate)]);

    final rows = await query.get();
    return rows.map((r) => r.read(activities.completionDate)!).toList();
  }

  /// Inserts multiple [entries] atomically within a single SQLite transaction.
  /// If any insert fails, the entire batch is rolled back to prevent partial persistence.
  Future<void> insertActivitiesBatch(
    List<ActivitiesCompanion> entries, {
    String? operationId,
  }) async {
    final sw = Stopwatch()..start();
    try {
      await transaction(() async {
        for (final entry in entries) {
          await into(activities).insert(entry);
        }
      });
      sw.stop();
      LatencyTracker.instance.record('db_write_batch', sw.elapsedMilliseconds);
      if (operationId != null) {
        AppLogger.instance.debug(
          'dao_batch_insert_success',
          operationId: operationId,
          feature: 'activity_dao',
          durationMs: sw.elapsedMilliseconds,
        );
      }
    } catch (e) {
      sw.stop();
      if (operationId != null) {
        AppLogger.instance.error(
          'dao_batch_insert_failed',
          operationId: operationId,
          feature: 'activity_dao',
          error: e,
          durationMs: sw.elapsedMilliseconds,
        );
      }
      rethrow;
    }
  }
}
