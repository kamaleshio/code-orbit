import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/tables/normalized_tables.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:drift/drift.dart';

part 'foundation_dao.g.dart';

@DriftAccessor(
  tables: [
    Problems,
    SolveRecords,
    GitHubPushStates,
    SyncStates,
    RetryQueueEntries,
    ProblemCatalogItems,
    RecommendationHistories,
    UserPreferences,
    StonesOwned,
    StonesEquipped,
    Tombstones,
    PracticeEvents,
    PolicyVersions,
    ConsentRecords,
    Reminders,
    ReminderPreferences,
    SecurityAuditLogs,
  ],
)
class FoundationDao extends DatabaseAccessor<AppDatabase>
    with _$FoundationDaoMixin {
  FoundationDao(super.db);

  // --- Problems ---

  Future<ProblemEntry?> getProblemByKey(
    String platform,
    String platformProblemId,
  ) {
    return (select(problems)
          ..where((t) =>
              t.platform.equals(platform.toLowerCase()) &
              t.platformProblemId.equals(platformProblemId)))
        .getSingleOrNull();
  }

  Future<void> upsertProblem(ProblemsCompanion entry) {
    return into(problems).insert(
      entry,
      onConflict: DoUpdate(
        (_) => ProblemsCompanion(
          titleSlug: entry.titleSlug,
          title: entry.title,
          difficulty: entry.difficulty.present &&
                  entry.difficulty.value.toLowerCase() != 'unknown'
              ? entry.difficulty
              : const Value.absent(),
          topics: entry.topics.present && entry.topics.value != '[]'
              ? entry.topics
              : const Value.absent(),
          url: entry.url.present && (entry.url.value?.isNotEmpty ?? false)
              ? entry.url
              : const Value.absent(),
          statementHtml: entry.statementHtml.present &&
                  (entry.statementHtml.value?.isNotEmpty ?? false)
              ? entry.statementHtml
              : const Value.absent(),
          metadataSyncedAt: entry.metadataSyncedAt,
        ),
        target: [problems.platform, problems.platformProblemId],
      ),
    );
  }

  Stream<List<ProblemEntry>> watchAllProblems() => select(problems).watch();

  // --- Solve Records (preserving non-empty local edits) ---

  Future<SolveRecordEntry?> getSolveRecord(
    String problemKey,
    String language,
  ) {
    return (select(solveRecords)
          ..where((t) =>
              t.problemKey.equals(problemKey) & t.language.equals(language)))
        .getSingleOrNull();
  }

  Future<List<SolveRecordEntry>> getSolveRecordsForProblem(String problemKey) {
    return (select(solveRecords)..where((t) => t.problemKey.equals(problemKey)))
        .get();
  }

  Future<List<SolveRecordEntry>> getAllSolveRecords() =>
      select(solveRecords).get();

  Stream<List<SolveRecordEntry>> watchAllSolveRecords() =>
      select(solveRecords).watch();

  Future<void> upsertSolveRecordPreservingLocal({
    required SolveRecordsCompanion incoming,
    bool forceOverwriteLocal = false,
  }) async {
    await transaction(() async {
      final existing = await getSolveRecord(
        incoming.problemKey.value,
        incoming.language.value,
      );
      if (existing == null) {
        await into(solveRecords).insertOnConflictUpdate(incoming);
        return;
      }

      final hasLocalEdit = existing.codeLocallyEditedAt != null ||
          existing.codeSource == 'manual';
      final incomingCode = incoming.code.present ? incoming.code.value : null;
      final hasIncomingCode =
          incomingCode != null && incomingCode.trim().isNotEmpty;
      final existingHasCode =
          existing.code != null && existing.code!.trim().isNotEmpty;

      final keepExistingCode = (!forceOverwriteLocal && hasLocalEdit) ||
          (!hasIncomingCode && existingHasCode);

      final incomingNotes =
          incoming.notes.present ? incoming.notes.value : null;
      final hasIncomingNotes =
          incomingNotes != null && incomingNotes.trim().isNotEmpty;
      final existingHasNotes =
          existing.notes != null && existing.notes!.trim().isNotEmpty;
      final keepExistingNotes =
          existingHasNotes && (!forceOverwriteLocal || !hasIncomingNotes);

      final incomingSketch =
          incoming.sketch.present ? incoming.sketch.value : null;
      final hasIncomingSketch =
          incomingSketch != null && incomingSketch.trim().isNotEmpty;
      final existingHasSketch =
          existing.sketch != null && existing.sketch!.trim().isNotEmpty;
      final keepExistingSketch =
          existingHasSketch && (!forceOverwriteLocal || !hasIncomingSketch);

      final firstAccepted = (existing.firstAcceptedAt != null &&
              existing.firstAcceptedAt!.isBefore(incoming.solvedAt.value))
          ? existing.firstAcceptedAt!
          : (incoming.firstAcceptedAt.present
              ? incoming.firstAcceptedAt.value
              : incoming.solvedAt.value);

      final latestSolved = existing.solvedAt.isAfter(incoming.solvedAt.value)
          ? existing.solvedAt
          : incoming.solvedAt.value;

      await (update(solveRecords)..where((t) => t.id.equals(existing.id)))
          .write(
        SolveRecordsCompanion(
          solvedAt: Value(latestSolved),
          firstAcceptedAt: Value(firstAccepted),
          code: keepExistingCode
              ? const Value.absent()
              : (hasIncomingCode ? Value(incomingCode) : const Value.absent()),
          codeSource:
              keepExistingCode ? const Value.absent() : incoming.codeSource,
          codeLocallyEditedAt: keepExistingCode
              ? const Value.absent()
              : incoming.codeLocallyEditedAt,
          notes: keepExistingNotes
              ? const Value.absent()
              : (hasIncomingNotes
                  ? Value(incomingNotes)
                  : const Value.absent()),
          sketch: keepExistingSketch
              ? const Value.absent()
              : (hasIncomingSketch
                  ? Value(incomingSketch)
                  : const Value.absent()),
          runtimeMs: incoming.runtimeMs,
          memoryBytes: incoming.memoryBytes,
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  // --- GitHub Push State ---

  Future<void> upsertGitHubPushState(GitHubPushStatesCompanion entry) {
    return into(gitHubPushStates).insertOnConflictUpdate(entry);
  }

  Future<GitHubPushStateEntry?> getGitHubPushState(String solveRecordId) {
    return (select(gitHubPushStates)
          ..where((t) => t.solveRecordId.equals(solveRecordId)))
        .getSingleOrNull();
  }

  Stream<List<GitHubPushStateEntry>> watchGitHubPushStates() =>
      select(gitHubPushStates).watch();

  // --- Sync State ---

  Future<SyncStateEntry?> getSyncState(String source) {
    return (select(syncStates)..where((t) => t.source.equals(source)))
        .getSingleOrNull();
  }

  Stream<SyncStateEntry?> watchSyncState(String source) {
    return (select(syncStates)..where((t) => t.source.equals(source)))
        .watchSingleOrNull();
  }

  Future<void> upsertSyncState(SyncStatesCompanion entry) {
    return into(syncStates).insertOnConflictUpdate(entry);
  }

  // --- Persistent Retry Queue ---

  Future<void> enqueueRetry(RetryQueueEntriesCompanion entry) {
    return into(retryQueueEntries).insertOnConflictUpdate(entry);
  }

  Future<List<RetryQueueEntry>> getDueRetries({DateTime? now}) {
    final cutoff = now ?? DateTime.now();
    return (select(retryQueueEntries)
          ..where((t) => t.nextRetryAt.isSmallerOrEqualValue(cutoff))
          ..orderBy([(t) => OrderingTerm.asc(t.nextRetryAt)]))
        .get();
  }

  Future<int> removeRetry(String id) {
    return (delete(retryQueueEntries)..where((t) => t.id.equals(id))).go();
  }

  // --- Catalog, Recommendations, Preferences & Stones ---

  Future<void> upsertCatalogBatch(List<ProblemCatalogItemsCompanion> items) {
    return transaction(() async {
      await batch((b) {
        b.insertAllOnConflictUpdate(problemCatalogItems, items);
      });
    });
  }

  Future<List<ProblemCatalogEntry>> getCatalogItems() =>
      select(problemCatalogItems).get();

  Future<void> recordRecommendation(RecommendationHistoriesCompanion entry) {
    return into(recommendationHistories).insertOnConflictUpdate(entry);
  }

  Future<List<RecommendationHistoryEntry>> getRecentRecommendations({
    int limit = 60,
  }) {
    return (select(recommendationHistories)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<void> setPreference(String key, String value) {
    return into(userPreferences).insertOnConflictUpdate(
      UserPreferencesCompanion(
        key: Value(key),
        value: Value(value),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<String?> getPreference(String key) async {
    final row = await (select(userPreferences)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> deletePreference(String key) {
    return (delete(userPreferences)..where((t) => t.key.equals(key))).go();
  }

  Future<List<StoneOwnedEntry>> getOwnedStones() => select(stonesOwned).get();

  Stream<List<StoneOwnedEntry>> watchOwnedStones() =>
      select(stonesOwned).watch();

  Future<void> upsertOwnedStone({
    required String stoneId,
    required int stage,
    int? unlockedAt,
  }) {
    return into(stonesOwned).insertOnConflictUpdate(
      StonesOwnedCompanion(
        stoneId: Value(stoneId),
        stage: Value(stage),
        unlockedAt: Value(unlockedAt),
      ),
    );
  }

  Future<int> deleteOwnedStone(String stoneId) {
    return (delete(stonesOwned)..where((t) => t.stoneId.equals(stoneId))).go();
  }

  Future<List<StoneEquippedEntry>> getEquippedStones() =>
      select(stonesEquipped).get();

  Stream<List<StoneEquippedEntry>> watchEquippedStones() =>
      select(stonesEquipped).watch();

  Future<void> equipStone({required String slotId, required String stoneId}) {
    return into(stonesEquipped).insertOnConflictUpdate(
      StonesEquippedCompanion(
        slotId: Value(slotId),
        stoneId: Value(stoneId),
        equippedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> unequipSlot(String slotId) {
    return (delete(stonesEquipped)..where((t) => t.slotId.equals(slotId))).go();
  }

  // --- Practice Events (v9) ---

  Future<void> recordPracticeEvent(PracticeEventsCompanion entry) async {
    final normPlatform = entry.platform.present
        ? entry.platform.value.trim().toLowerCase()
        : 'manual';
    final normalizedEntry = entry.copyWith(platform: Value(normPlatform));
    final extId = entry.externalSubmissionId.present
        ? entry.externalSubmissionId.value?.trim()
        : null;

    await transaction(() async {
      if (extId != null && extId.isNotEmpty) {
        final existing = await (select(practiceEvents)
              ..where((t) =>
                  t.platform.equals(normPlatform) &
                  t.externalSubmissionId.equals(extId)))
            .getSingleOrNull();
        if (existing != null) {
          return;
        }
        await into(practiceEvents).insert(
          normalizedEntry.copyWith(externalSubmissionId: Value(extId)),
          mode: InsertMode.insertOrIgnore,
        );
        return;
      }

      final canonicalKey = normalizedEntry.canonicalKey.value;
      final occurredAt = normalizedEntry.occurredAt.value;
      final source = normalizedEntry.source.present
          ? normalizedEntry.source.value
          : 'manual';
      final existingManual = await (select(practiceEvents)
            ..where((t) =>
                t.canonicalKey.equals(canonicalKey) &
                t.platform.equals(normPlatform) &
                t.occurredAt.equals(occurredAt) &
                t.source.equals(source)))
          .getSingleOrNull();
      if (existingManual != null) {
        return;
      }
      await into(practiceEvents).insert(
        normalizedEntry,
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  Future<List<PracticeEventEntry>> getPracticeEvents({String? platform}) {
    final q = select(practiceEvents);
    if (platform != null && platform.trim().isNotEmpty) {
      q.where((t) => t.platform.equals(platform.trim().toLowerCase()));
    }
    q.orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    return q.get();
  }

  Future<int> countPracticeEvents({
    String? platform,
    String status = 'accepted',
  }) async {
    final rows = await getPracticeEvents(platform: platform);
    return rows.where((r) => r.status == status).length;
  }

  Stream<List<PracticeEventEntry>> watchPracticeEvents({String? platform}) {
    final q = select(practiceEvents);
    if (platform != null && platform.trim().isNotEmpty) {
      q.where((t) => t.platform.equals(platform.trim().toLowerCase()));
    }
    q.orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    return q.watch();
  }

  // --- Policy Versions & Consent Records (v9) ---

  Future<void> upsertPolicyVersion(PolicyVersionsCompanion entry) {
    return into(policyVersions).insertOnConflictUpdate(entry);
  }

  Future<List<PolicyVersionEntry>> getPolicyVersions({String? documentType}) {
    final q = select(policyVersions);
    if (documentType != null) {
      q.where((t) => t.documentType.equals(documentType));
    }
    q.orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return q.get();
  }

  Future<PolicyVersionEntry?> getPolicyVersion(
    String documentType,
    String version,
  ) {
    return (select(policyVersions)
          ..where((t) =>
              t.documentType.equals(documentType) & t.version.equals(version)))
        .getSingleOrNull();
  }

  Future<void> insertConsentRecord(ConsentRecordsCompanion entry) {
    return into(consentRecords).insert(entry);
  }

  Future<List<ConsentRecordEntry>> getConsentRecords({String? documentType}) {
    final q = select(consentRecords);
    if (documentType != null) {
      q.where((t) => t.documentType.equals(documentType));
    }
    q.orderBy([
      (t) => OrderingTerm.desc(t.acceptedAtUtc),
      (t) => OrderingTerm.desc(t.createdAt),
    ]);
    return q.get();
  }

  Stream<List<ConsentRecordEntry>> watchConsentRecords() {
    return (select(consentRecords)
          ..orderBy([
            (t) => OrderingTerm.desc(t.acceptedAtUtc),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();
  }

  Future<ConsentRecordEntry?> getLatestConsentForDocument(
    String documentType,
  ) async {
    final rows = await (select(consentRecords)
          ..where((t) => t.documentType.equals(documentType))
          ..orderBy([
            (t) => OrderingTerm.desc(t.acceptedAtUtc),
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.desc(const CustomExpression<int>('rowid')),
          ])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : rows.first;
  }

  // --- Reminders (v9) ---

  Future<List<ReminderEntry>> getReminders() {
    return (select(reminders)
          ..orderBy([
            (t) => OrderingTerm.asc(t.hour),
            (t) => OrderingTerm.asc(t.minute),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
  }

  Stream<List<ReminderEntry>> watchReminders() {
    return (select(reminders)
          ..orderBy([
            (t) => OrderingTerm.asc(t.hour),
            (t) => OrderingTerm.asc(t.minute),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  Future<ReminderEntry?> getReminderById(String id) {
    return (select(reminders)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> upsertReminder(RemindersCompanion entry) {
    return into(reminders).insertOnConflictUpdate(entry);
  }

  Future<int> deleteReminder(String id) {
    return (delete(reminders)..where((t) => t.id.equals(id))).go();
  }

  // --- Reminder Preferences (v10) ---

  Future<ReminderPreferenceEntry?> getReminderPreferences({
    String id = 'default',
  }) {
    return (select(reminderPreferences)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<ReminderPreferenceEntry?> watchReminderPreferences({
    String id = 'default',
  }) {
    return (select(reminderPreferences)..where((t) => t.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<void> upsertReminderPreferences(ReminderPreferencesCompanion entry) {
    return into(reminderPreferences).insertOnConflictUpdate(entry);
  }

  // --- Security Audit Logs (v9) ---

  Future<void> insertSecurityAuditEvent({
    required String id,
    required String eventType,
    required String feature,
    required String status,
    Map<String, Object?> metadata = const {},
    String actorScope = 'local_device',
    DateTime? occurredAtUtc,
  }) {
    final sanitizedMeta = <String, Object?>{};
    for (final entry in metadata.entries) {
      final val = entry.value;
      sanitizedMeta[entry.key] = val is String ? LogRecord.sanitize(val) : val;
    }
    return into(securityAuditLogs).insert(
      SecurityAuditLogsCompanion.insert(
        id: id,
        eventType: eventType,
        feature: feature,
        actorScope: Value(actorScope),
        status: status,
        metadataJson: Value(jsonEncode(sanitizedMeta)),
        occurredAtUtc: (occurredAtUtc ?? DateTime.now()).toUtc(),
      ),
    );
  }

  Future<List<SecurityAuditLogEntry>> getSecurityAuditLogs({int limit = 100}) {
    return (select(securityAuditLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.occurredAtUtc)])
          ..limit(limit))
        .get();
  }
}
