import 'package:drift/drift.dart';

@DataClassName('ActivityEntry')
@TableIndex(name: 'idx_activities_completion_date', columns: {#completionDate})
@TableIndex(name: 'idx_activities_platform', columns: {#platform})
@TableIndex(name: 'idx_activities_topic', columns: {#topic})
@TableIndex(name: 'idx_activities_difficulty', columns: {#difficulty})
@TableIndex(
  name: 'idx_activities_filter',
  columns: {#platform, #difficulty, #completionDate},
)
@TableIndex(
  name: 'idx_activities_external',
  columns: {#platform, #externalId},
)
@TableIndex(name: 'idx_activities_source', columns: {#source})
@TableIndex(name: 'idx_activities_sync_state', columns: {#githubSyncState})
class Activities extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get platform => text()();
  TextColumn get topic => text()();
  TextColumn get difficulty => text()();
  TextColumn get problemUrl => text().nullable()();
  DateTimeColumn get completionDate => dateTime()();
  TextColumn get notes => text().nullable()();
  IntColumn get timeSpentMinutes => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  // Integration extensions (v3)
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get externalId => text().nullable()();
  TextColumn get canonicalKey => text().nullable()();
  TextColumn get problemNumber => text().nullable()();
  TextColumn get slug => text().nullable()();
  DateTimeColumn get solvedAt => dateTime().nullable()();
  DateTimeColumn get firstAcceptedAt => dateTime().nullable()();
  TextColumn get language => text().nullable()();
  IntColumn get runtimeMs => integer().nullable()();
  RealColumn get runtimePercentile => real().nullable()();
  IntColumn get memoryBytes => integer().nullable()();
  RealColumn get memoryPercentile => real().nullable()();
  TextColumn get tags => text().nullable()();
  TextColumn get solutionCode => text().nullable()();
  TextColumn get githubSyncState => text().withDefault(const Constant(
      'none'))(); // 'none', 'pending', 'synced', 'failed', 'no_code'
  TextColumn get githubPath => text().nullable()();
  TextColumn get githubCommitSha => text().nullable()();
  TextColumn get githubCommitUrl => text().nullable()();
  TextColumn get lastPushedContentHash => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
