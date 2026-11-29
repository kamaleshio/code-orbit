import 'package:drift/drift.dart';

@DataClassName('ConnectedAccountEntry')
@TableIndex(name: 'idx_connected_accounts_platform', columns: {#platform})
class ConnectedAccounts extends Table {
  TextColumn get id => text()(); // e.g. platform name or uuid
  TextColumn get platform => text()(); // 'leetcode', 'codeforces', 'github'
  TextColumn get username => text()();
  TextColumn get mode => text()
      .withDefault(const Constant('public'))(); // 'public', 'authenticated'
  TextColumn get status => text().withDefault(const Constant(
      'not_connected'))(); // 'not_connected', 'connected', 'syncing', 'needs_attention'
  DateTimeColumn get lastSyncAt => dateTime().nullable()();
  TextColumn get lastSyncedSubmissionId => text().nullable()();
  IntColumn get lastSyncAddedCount =>
      integer().withDefault(const Constant(0))();
  TextColumn get lastErrorCode => text().nullable()();
  TextColumn get lastErrorMessage => text().nullable()();
  IntColumn get importedCount => integer().withDefault(const Constant(0))();
  IntColumn get platformTotalSolved => integer().nullable()();
  IntColumn get platformEasyCount => integer().nullable()();
  IntColumn get platformMediumCount => integer().nullable()();
  IntColumn get platformHardCount => integer().nullable()();
  IntColumn get platformStreak => integer().nullable()();
  IntColumn get platformActiveDays => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
