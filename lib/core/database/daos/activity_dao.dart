import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/models/activity_stats_summary.dart';
import 'package:codeorbit/core/database/tables/activities_table.dart';
import 'package:drift/drift.dart';

part 'activity_dao.g.dart';

@DriftAccessor(tables: [Activities])
class ActivityDao extends DatabaseAccessor<AppDatabase>
    with _$ActivityDaoMixin {
  ActivityDao(super.db);

  Future<int> insertActivity(ActivitiesCompanion entry) {
    return into(activities).insert(entry);
  }

  Future<bool> updateActivity(ActivitiesCompanion entry) {
    return update(activities).replace(entry);
  }

  Future<int> deleteActivity(String id) {
    return (delete(activities)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<ActivityEntry?> getActivityById(String id) {
    return (select(activities)..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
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
    final result = await customSelect('''
      SELECT 
        COUNT(*) AS total_count,
        COALESCE(SUM(time_spent_minutes), 0) AS total_minutes,
        COALESCE(SUM(CASE WHEN LOWER(difficulty) LIKE '%easy%' THEN 1 ELSE 0 END), 0) AS easy_count,
        COALESCE(SUM(CASE WHEN LOWER(difficulty) LIKE '%medium%' THEN 1 ELSE 0 END), 0) AS medium_count,
        COALESCE(SUM(CASE WHEN LOWER(difficulty) LIKE '%hard%' THEN 1 ELSE 0 END), 0) AS hard_count
      FROM activities;
    ''').getSingle();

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

  Future<int> deleteAllActivities() {
    return delete(activities).go();
  }
}
