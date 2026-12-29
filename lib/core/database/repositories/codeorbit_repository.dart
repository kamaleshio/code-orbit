import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Repository layer isolating database and DAO operations from UI screens
/// and feature services. All multi-step writes execute inside SQLite transactions.
class CodeOrbitRepository {
  CodeOrbitRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Stream<List<ActivityEntry>> watchAllActivities() =>
      _db.activityDao.watchAllActivities();

  Stream<List<ActivityEntry>> watchFilteredActivities({
    String search = '',
    String? platform,
    String? topic,
    String? difficulty,
    DateTime? startDate,
    DateTime? endDate,
  }) =>
      _db.activityDao.watchFilteredActivities(
        search: search,
        platform: platform,
        topic: topic,
        difficulty: difficulty,
        startDate: startDate,
        endDate: endDate,
      );

  Future<List<ActivityEntry>> getAllActivities() =>
      _db.activityDao.getAllActivities();

  Future<ActivityEntry?> getActivityById(String id) =>
      _db.activityDao.getActivityById(id);

  Future<List<ActivityEntry>> getPagedActivities({
    required int limit,
    DateTime? lastDate,
    String? lastId,
    String? search,
    String? platform,
    String? topic,
    String? difficulty,
    DateTime? startDate,
    DateTime? endDate,
  }) =>
      _db.activityDao.getPagedActivities(
        limit: limit,
        lastDate: lastDate,
        lastId: lastId,
        search: search,
        platform: platform,
        topic: topic,
        difficulty: difficulty,
        startDate: startDate,
        endDate: endDate,
      );

  Future<int> getPendingPushQueueCount() async {
    final pendingPushRows = await (_db.select(_db.gitHubPushStates)
          ..where((t) => t.status.equals('pending')))
        .get();
    final retryRows = await _db.select(_db.retryQueueEntries).get();
    return pendingPushRows.length + retryRows.length;
  }

  Stream<List<ProblemEntry>> watchProblems() =>
      _db.foundationDao.watchAllProblems();

  Stream<List<SolveRecordEntry>> watchSolveRecords() =>
      _db.foundationDao.watchAllSolveRecords();

  Stream<SyncStateEntry?> watchSyncState(String source) =>
      _db.foundationDao.watchSyncState(source);

  Stream<RepoSettingsEntry> watchRepoSettings() =>
      _db.repoSettingsDao.watchSettings();

  Future<RepoSettingsEntry> getRepoSettings() =>
      _db.repoSettingsDao.getSettings();

  Future<void> updateRepoSettings(RepoSettingsCompanion companion) =>
      _db.repoSettingsDao.updateSettings(companion);

  Future<List<ConnectedAccountEntry>> getConnectedAccounts() =>
      _db.connectedAccountDao.getAllAccounts();

  Future<ConnectedAccountEntry?> getConnectedAccount(String platform) =>
      _db.connectedAccountDao.getAccountByPlatform(platform.toLowerCase());

  Stream<List<ConnectedAccountEntry>> watchConnectedAccounts() =>
      _db.connectedAccountDao.watchAllAccounts();

  Stream<List<StoneEquippedEntry>> watchEquippedStones() =>
      _db.foundationDao.watchEquippedStones();

  Future<List<StoneEquippedEntry>> getEquippedStones() =>
      _db.foundationDao.getEquippedStones();

  Future<void> equipStone(String stoneId) =>
      _db.foundationDao.equipStone(slotId: stoneId, stoneId: stoneId);

  Future<int> unequipStone(String stoneId) =>
      _db.foundationDao.unequipSlot(stoneId);

  /// Transactionally upserts a problem, its solve record (preserving manual/local
  /// edits and non-empty notes/code), and initializes its GitHub push state.
  Future<void> upsertProblemAndSolve({
    required String platform,
    required String platformProblemId,
    required String titleSlug,
    required String title,
    String difficulty = 'Unknown',
    List<String> topics = const [],
    String? url,
    DateTime? solvedAt,
    String? language,
    String? code,
    String codeSource = 'none',
    String? notes,
    String? sketch,
    int? runtimeMs,
    int? memoryBytes,
    bool isManualEdit = false,
  }) async {
    final normPlatform = platform.trim().toLowerCase();
    final normSlug = titleSlug.trim().toLowerCase();
    final problemKey =
        '$normPlatform::${platformProblemId.trim().isNotEmpty ? platformProblemId.trim() : normSlug}';
    final lang = (language == null || language.trim().isEmpty)
        ? 'unknown'
        : language.trim().toLowerCase();
    final effectiveSolvedAt = solvedAt ?? DateTime.now();

    await _db.transaction(() async {
      final existingProb = await _db.foundationDao.getProblemByKey(
        normPlatform,
        platformProblemId.trim().isNotEmpty
            ? platformProblemId.trim()
            : normSlug,
      );
      final problemId = existingProb?.id ?? _uuid.v4();

      await _db.foundationDao.upsertProblem(
        ProblemsCompanion(
          id: Value(problemId),
          platform: Value(normPlatform),
          platformProblemId: Value(
            platformProblemId.trim().isNotEmpty
                ? platformProblemId.trim()
                : normSlug,
          ),
          titleSlug: Value(normSlug),
          title: Value(title.trim()),
          difficulty: Value(difficulty),
          topics: Value(jsonEncode(topics)),
          url: Value(url),
          metadataSyncedAt: Value(DateTime.now()),
        ),
      );

      final existingSolve =
          await _db.foundationDao.getSolveRecord(problemKey, lang);
      final solveId = existingSolve?.id ?? _uuid.v4();
      final hasCode = code != null && code.trim().isNotEmpty;

      await _db.foundationDao.upsertSolveRecordPreservingLocal(
        forceOverwriteLocal: isManualEdit,
        incoming: SolveRecordsCompanion(
          id: Value(solveId),
          problemId: Value(problemId),
          problemKey: Value(problemKey),
          solvedAt: Value(effectiveSolvedAt),
          firstAcceptedAt: Value(effectiveSolvedAt),
          language: Value(lang),
          code: Value(code),
          codeSource: Value(
            hasCode ? (isManualEdit ? 'manual' : codeSource) : 'none',
          ),
          codeLocallyEditedAt:
              isManualEdit ? Value(DateTime.now()) : const Value(null),
          notes: Value(notes),
          sketch: Value(sketch),
          runtimeMs: Value(runtimeMs),
          memoryBytes: Value(memoryBytes),
          updatedAt: Value(DateTime.now()),
        ),
      );

      final existingPush = await _db.foundationDao.getGitHubPushState(solveId);
      if (existingPush == null) {
        await _db.foundationDao.upsertGitHubPushState(
          GitHubPushStatesCompanion.insert(
            solveRecordId: solveId,
            status: Value(hasCode ? 'pending' : 'skipped_no_code'),
          ),
        );
      }
    });
    await _db.recalculateAndPersistStreak();
  }

  Future<void> recordSyncAttempt({
    required String source,
    required String status,
    DateTime? attemptAt,
    DateTime? successAt,
    String? cursor,
    String? errorClass,
    String? errorMessage,
  }) async {
    final prev = await _db.foundationDao.getSyncState(source);
    await _db.foundationDao.upsertSyncState(
      SyncStatesCompanion(
        source: Value(source),
        lastAttemptAt: Value(attemptAt ?? DateTime.now()),
        lastSuccessAt:
            successAt != null ? Value(successAt) : Value(prev?.lastSuccessAt),
        cursor: cursor != null ? Value(cursor) : Value(prev?.cursor),
        status: Value(status),
        lastErrorClass: Value(errorClass),
        lastErrorMessage: Value(errorMessage),
      ),
    );
  }

  Future<List<ProblemCatalogEntry>> getProblemCatalog() =>
      _db.foundationDao.getCatalogItems();

  Future<void> upsertProblemCatalog(
    List<ProblemCatalogItemsCompanion> items,
  ) =>
      _db.foundationDao.upsertCatalogBatch(items);

  Future<List<RecommendationHistoryEntry>> getRecentRecommendations({
    int limit = 60,
  }) =>
      _db.foundationDao.getRecentRecommendations(limit: limit);

  Future<void> recordRecommendation(RecommendationHistoriesCompanion entry) =>
      _db.foundationDao.recordRecommendation(entry);

  Future<String?> getPreference(String key) =>
      _db.foundationDao.getPreference(key);

  Future<void> setPreference(String key, String value) =>
      _db.foundationDao.setPreference(key, value);
}

final codeOrbitRepositoryProvider = Provider<CodeOrbitRepository>((ref) {
  return CodeOrbitRepository(ref.watch(databaseProvider));
});
