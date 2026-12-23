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

/// Individual practice / submission event log separate from unique problem
/// totals. Preserves legitimate repeated practice attempts without inflating
/// unique solved counts.
@DataClassName('PracticeEventEntry')
@TableIndex(
  name: 'idx_practice_events_canonical',
  columns: {#canonicalKey, #occurredAt},
)
class PracticeEvents extends Table {
  @override
  String get tableName => 'practice_events';

  TextColumn get id => text()();
  TextColumn get canonicalKey => text()();
  TextColumn get platform => text()();
  TextColumn get externalSubmissionId => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get language => text().withDefault(const Constant('unknown'))();
  TextColumn get status => text().withDefault(const Constant('accepted'))();
  IntColumn get runtimeMs => integer().nullable()();
  IntColumn get memoryBytes => integer().nullable()();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Versioned legal policy metadata (Terms & Conditions, Privacy Policy) so
/// document revisions and re-acceptance gates can update cleanly without schema
/// rewrites.
@DataClassName('PolicyVersionEntry')
@TableIndex(
  name: 'idx_policy_versions_doc_ver',
  columns: {#documentType, #version},
  unique: true,
)
class PolicyVersions extends Table {
  @override
  String get tableName => 'policy_versions';

  TextColumn get id => text()();
  TextColumn get documentType => text()(); // 'terms' | 'privacy'
  TextColumn get version => text()();
  TextColumn get policyRevisionId => text()();
  TextColumn get title => text()();
  TextColumn get effectiveDate => text()();
  TextColumn get summary => text()();
  TextColumn get contentMarkdown => text()();
  BoolColumn get requiresReacceptance =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Auditable local consent & legal acceptance records. Preserves history when
/// policy versions update and clearly records local storage scope.
@DataClassName('ConsentRecordEntry')
@TableIndex(
  name: 'idx_consent_records_doc',
  columns: {#documentType, #documentVersion, #acceptedAtUtc},
)
class ConsentRecords extends Table {
  @override
  String get tableName => 'consent_records';

  TextColumn get id => text()();
  TextColumn get installationId => text()();
  TextColumn get userLabel => text().nullable()();
  TextColumn get documentType =>
      text()(); // 'terms' | 'privacy' | 'diagnostics' | 'analytics' | 'reminders'
  TextColumn get documentVersion => text()();
  TextColumn get termsVersion => text()();
  TextColumn get privacyVersion => text()();
  TextColumn get policyRevisionId => text()();
  TextColumn get consentStatus =>
      text()(); // 'accepted' | 'withdrawn' | 'declined'
  TextColumn get acceptanceMethod => text()();
  BoolColumn get isMandatory => boolean().withDefault(const Constant(true))();
  TextColumn get storageScope =>
      text().withDefault(const Constant('local_sqlite'))();
  DateTimeColumn get acceptedAtUtc => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Configurable coding practice reminders with weekday, frequency, quiet-hours,
/// and timezone metadata.
@DataClassName('ReminderEntry')
@TableIndex(
  name: 'idx_reminders_notif_id',
  columns: {#notificationId},
  unique: true,
)
class Reminders extends Table {
  @override
  String get tableName => 'reminders';

  TextColumn get id => text()();
  IntColumn get notificationId => integer()();
  TextColumn get title => text()();
  TextColumn get reminderType =>
      text().withDefault(const Constant('daily_practice'))();
  TextColumn get customMessage => text()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get hour => integer().withDefault(const Constant(20))();
  IntColumn get minute => integer().withDefault(const Constant(0))();
  TextColumn get weekdaysJson =>
      text().withDefault(const Constant('[1,2,3,4,5,6,7]'))();
  TextColumn get frequency => text().withDefault(const Constant('daily'))();
  TextColumn get timezoneName => text().withDefault(const Constant('UTC'))();
  BoolColumn get quietHoursEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get quietStartHour => integer().withDefault(const Constant(22))();
  IntColumn get quietStartMinute => integer().withDefault(const Constant(0))();
  IntColumn get quietEndHour => integer().withDefault(const Constant(7))();
  IntColumn get quietEndMinute => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastScheduledAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Singleton persistent reminder & motivation preferences (v10).
@DataClassName('ReminderPreferenceEntry')
class ReminderPreferences extends Table {
  @override
  String get tableName => 'reminder_preferences';

  TextColumn get id => text().withDefault(const Constant('default'))();
  BoolColumn get dailyFocusEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get dailyFocusHour => integer().withDefault(const Constant(9))();
  IntColumn get dailyFocusMinute => integer().withDefault(const Constant(0))();
  BoolColumn get motivationEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get motivationFrequency =>
      text().withDefault(const Constant('every_2_hours'))();
  BoolColumn get quietHoursEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get quietStartHour => integer().withDefault(const Constant(22))();
  IntColumn get quietStartMinute => integer().withDefault(const Constant(0))();
  IntColumn get quietEndHour => integer().withDefault(const Constant(7))();
  IntColumn get quietEndMinute => integer().withDefault(const Constant(0))();
  BoolColumn get smsEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get smsConsentGranted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get smsPhoneNumber => text().nullable()();
  TextColumn get timezoneName => text().withDefault(const Constant('UTC'))();
  IntColumn get lastMotivationIndex =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get lastDailyScheduledAt => dateTime().nullable()();
  DateTimeColumn get lastMotivationScheduledAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Redacted local security & privacy audit trail (auth failures, consent
/// updates, account disconnects, exports, and data deletion events).
@DataClassName('SecurityAuditLogEntry')
@TableIndex(
  name: 'idx_security_audit_occurred',
  columns: {#occurredAtUtc, #eventType},
)
class SecurityAuditLogs extends Table {
  @override
  String get tableName => 'security_audit_logs';

  TextColumn get id => text()();
  TextColumn get eventType => text()();
  TextColumn get feature => text()();
  TextColumn get actorScope =>
      text().withDefault(const Constant('local_device'))();
  TextColumn get status => text()(); // 'success' | 'denied' | 'failed'
  TextColumn get metadataJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get occurredAtUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
