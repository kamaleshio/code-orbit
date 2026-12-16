import 'package:drift/drift.dart';

/// Canonical catalog of coding problems synced or logged by the user.
/// Stable key is `(platform, platform_problem_id)`.
@DataClassName('ProblemEntry')
@TableIndex(
  name: 'idx_problems_platform_pid',
  columns: {#platform, #platformProblemId},
  unique: true,
)
class Problems extends Table {
  TextColumn get id => text()();
  TextColumn get platform => text()();
  TextColumn get platformProblemId => text()();
  TextColumn get titleSlug => text()();
  TextColumn get title => text()();
  TextColumn get difficulty => text().withDefault(const Constant('Unknown'))();
  TextColumn get topics => text().withDefault(const Constant('[]'))();
  TextColumn get url => text().nullable()();
  TextColumn get statementHtml => text().nullable()();
  DateTimeColumn get metadataSyncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Normalized solve record separate from problem metadata.
/// Preserves code origin (`remote`, `manual`, `github`, `none`), local edit timestamps,
/// notes, and sketch data cleanly across incremental syncs.
@DataClassName('SolveRecordEntry')
@TableIndex(
  name: 'idx_solve_records_key_lang',
  columns: {#problemKey, #language},
  unique: true,
)
class SolveRecords extends Table {
  @override
  String get tableName => 'solve_records';

  TextColumn get id => text()();
  TextColumn get problemId => text()();
  TextColumn get problemKey => text()();
  DateTimeColumn get solvedAt => dateTime()();
  DateTimeColumn get firstAcceptedAt => dateTime().nullable()();
  TextColumn get language => text().withDefault(const Constant('unknown'))();
  TextColumn get code => text().nullable()();
  TextColumn get codeSource => text().withDefault(const Constant('none'))();
  DateTimeColumn get codeLocallyEditedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get sketch => text().nullable()();
  IntColumn get runtimeMs => integer().nullable()();
  IntColumn get memoryBytes => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Per-solve GitHub push verification state.
@DataClassName('GitHubPushStateEntry')
class GitHubPushStates extends Table {
  @override
  String get tableName => 'github_push_state';

  TextColumn get solveRecordId => text()();
  TextColumn get lastPushedSha => text().nullable()();
  TextColumn get lastPushedContentHash => text().nullable()();
  DateTimeColumn get lastPushedAt => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {solveRecordId};
}

/// Per-source sync cursor, timestamps, and last classified error state.
@DataClassName('SyncStateEntry')
class SyncStates extends Table {
  @override
  String get tableName => 'sync_state';

  TextColumn get source => text()();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  DateTimeColumn get lastSuccessAt => dateTime().nullable()();
  TextColumn get cursor => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('idle'))();
  TextColumn get lastErrorClass => text().nullable()();
  TextColumn get lastErrorMessage => text().nullable()();

  @override
  Set<Column> get primaryKey => {source};
}

/// Persistent background retry queue surviving app restarts.
@DataClassName('RetryQueueEntry')
class RetryQueueEntries extends Table {
  @override
  String get tableName => 'retry_queue';

  TextColumn get id => text()();
  TextColumn get taskType => text()();
  TextColumn get payloadJson => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextRetryAt => dateTime()();
  TextColumn get lastErrorClass => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Local cache of real LeetCode public problem catalog items (never fabricated).
@DataClassName('ProblemCatalogEntry')
class ProblemCatalogItems extends Table {
  @override
  String get tableName => 'problem_catalog';

  TextColumn get slug => text()();
  TextColumn get platform => text().withDefault(const Constant('LeetCode'))();
  TextColumn get frontendId => text().withDefault(const Constant(''))();
  TextColumn get title => text()();
  TextColumn get difficulty => text().withDefault(const Constant('Medium'))();
  TextColumn get topicsJson => text().withDefault(const Constant('[]'))();
  TextColumn get url => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {slug};
}

/// Daily deterministic recommendation log (shown, started, solved, skipped).
@DataClassName('RecommendationHistoryEntry')
@TableIndex(
  name: 'idx_rec_history_date_slug',
  columns: {#dateKey, #problemSlug},
)
class RecommendationHistories extends Table {
  @override
  String get tableName => 'recommendation_history';

  TextColumn get id => text()();
  TextColumn get dateKey => text()();
  TextColumn get platform => text().withDefault(const Constant('LeetCode'))();
  TextColumn get problemSlug => text()();
  TextColumn get action => text()();
  TextColumn get reason => text()();
  RealColumn get score => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Persisted DB-backed user preference key-value pairs.
@DataClassName('UserPreferenceEntry')
class UserPreferences extends Table {
  @override
  String get tableName => 'user_preferences';

  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {key};
}

/// Normalized owned Stone state mirror/storage.
@DataClassName('StoneOwnedEntry')
class StonesOwned extends Table {
  @override
  String get tableName => 'stones_owned';

  TextColumn get stoneId => text()();
  IntColumn get stage => integer().withDefault(const Constant(0))();
  IntColumn get unlockedAt => integer().nullable()();
  IntColumn get animationPlayed => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {stoneId};
}

/// Equipped slot -> stone assignment (enforcing single-source-of-truth Exo-Hand state).
@DataClassName('StoneEquippedEntry')
class StonesEquipped extends Table {
  @override
  String get tableName => 'stones_equipped';

  TextColumn get slotId => text()();
  TextColumn get stoneId => text()();
  DateTimeColumn get equippedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {slotId};
}

/// Registered soft-delete tombstones table (aligned with UndoService schema).
@DataClassName('TombstoneEntry')
@TableIndex(
  name: 'idx_tombstones_lookup',
  columns: {#platform, #externalId, #slug},
)
class Tombstones extends Table {
  @override
  String get tableName => 'tombstones';

  TextColumn get id => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get title => text()();
  TextColumn get payload => text()();
  IntColumn get deletedAt => integer()();
  TextColumn get platform => text().nullable()();
  TextColumn get externalId => text().nullable()();
  TextColumn get slug => text().nullable()();
  TextColumn get reason => text().nullable()();
  IntColumn get isPermanent => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
