import 'package:drift/drift.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/tables/activities_table.dart';

part 'activity_dao.g.dart';

@DriftAccessor(tables: [Activities])
class ActivityDao extends DatabaseAccessor<AppDatabase> with _$ActivityDaoMixin {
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
    return (select(activities)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  Stream<List<ActivityEntry>> watchAllActivities() {
    return (select(activities)
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.completionDate)]))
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

    query.orderBy([(tbl) => OrderingTerm.desc(tbl.completionDate)]);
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
