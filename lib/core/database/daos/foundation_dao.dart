import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/tables/normalized_tables.dart';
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
}
