import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/core/network/api_client.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/recommendations/domain/daily_recommendation_engine.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class DailyRecommendationState {
  const DailyRecommendationState({
    this.isLoading = false,
    this.isSyncingCatalog = false,
    this.catalogCount = 0,
    this.prefs = const RecommendationPreferences(),
    this.pick,
    this.errorMessage,
  });

  final bool isLoading;
  final bool isSyncingCatalog;
  final int catalogCount;
  final RecommendationPreferences prefs;
  final DailyRecommendationPick? pick;
  final String? errorMessage;

  DailyRecommendationState copyWith({
    bool? isLoading,
    bool? isSyncingCatalog,
    int? catalogCount,
    RecommendationPreferences? prefs,
    DailyRecommendationPick? pick,
    bool clearPick = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DailyRecommendationState(
      isLoading: isLoading ?? this.isLoading,
      isSyncingCatalog: isSyncingCatalog ?? this.isSyncingCatalog,
      catalogCount: catalogCount ?? this.catalogCount,
      prefs: prefs ?? this.prefs,
      pick: clearPick ? null : (pick ?? this.pick),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class DailyRecommendationController
    extends StateNotifier<DailyRecommendationState> {
  DailyRecommendationController({
    required CodeOrbitRepository repository,
    required AppDatabase db,
    required LeetCodePublicClient publicClient,
    DateTime Function()? clock,
    DailyRecommendationEngine engine = const DailyRecommendationEngine(),
  })  : _repo = repository,
        _db = db,
        _publicClient = publicClient,
        _clock = clock ?? DateTime.now,
        _engine = engine,
        super(const DailyRecommendationState(isLoading: true)) {
    loadFromCache();
  }

  static const String _prefKey = 'daily_rec_prefs_v1';
  static const _uuid = Uuid();

  final CodeOrbitRepository _repo;
  final AppDatabase _db;
  final LeetCodePublicClient _publicClient;
  final DateTime Function() _clock;
  final DailyRecommendationEngine _engine;

  Future<void> loadFromCache() async {
    try {
      final rawPrefs = await _repo.getPreference(_prefKey);
      final prefs = RecommendationPreferences.fromJsonString(rawPrefs);
      final catalog = await _repo.getProblemCatalog();
      final history = await _db.activityDao.getAllActivities();
      final recHistory = await _repo.getRecentRecommendations(limit: 80);

      final pick = _engine.pickDaily(
        catalog: catalog,
        solveHistory: history,
        recommendationHistory: recHistory,
        prefs: prefs,
        now: _clock(),
      );

      if (pick != null) {
        final alreadyLoggedToday = recHistory.any(
          (r) =>
              r.dateKey == pick.dateKey &&
              r.problemSlug == pick.item.slug &&
              r.action == 'shown',
        );
        if (!alreadyLoggedToday) {
          await _repo.recordRecommendation(
            RecommendationHistoriesCompanion.insert(
              id: _uuid.v4(),
              dateKey: pick.dateKey,
              problemSlug: pick.item.slug,
              action: 'shown',
              reason: pick.breakdown.reason,
              score: drift.Value(pick.breakdown.totalScore),
            ),
          );
        }
      }

      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        catalogCount: catalog.length,
        prefs: prefs,
        pick: pick,
        clearPick: pick == null,
        clearError: true,
      );
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'Could not read cached recommendations from local storage.',
      );
    }
  }

  /// Fetches real problems from LeetCode's public problem catalog and caches
  /// them locally in SQLite. Never creates fake problems.
  Future<void> syncCatalog({int limit = 100}) async {
    if (state.isSyncingCatalog) return;
    state = state.copyWith(isSyncingCatalog: true, clearError: true);
    try {
      final items = await _publicClient.fetchProblemCatalogPage(limit: limit);
      if (items.isEmpty) {
        if (!mounted) return;
        state = state.copyWith(
          isSyncingCatalog: false,
          errorMessage: 'No problems returned from LeetCode catalog.',
        );
        return;
      }
      final now = _clock();
      final companions = [
        for (final q in items)
          ProblemCatalogItemsCompanion.insert(
            slug: q.slug,
            frontendId: drift.Value(q.frontendId),
            title: q.title,
            difficulty: drift.Value(q.difficulty),
            topicsJson: drift.Value(jsonEncode(q.topics)),
            url: q.url,
            cachedAt: now,
          ),
      ];
      await _repo.upsertProblemCatalog(companions);
      if (!mounted) return;
      state = state.copyWith(isSyncingCatalog: false, clearError: true);
      await loadFromCache();
    } catch (e) {
      final classified = ApiClient.classifyError(e);
      if (!mounted) return;
      state = state.copyWith(
        isSyncingCatalog: false,
        errorMessage: classified.userMessage,
      );
    }
  }

  Future<void> updatePreferences(RecommendationPreferences updated) async {
    await _repo.setPreference(_prefKey, updated.toJsonString());
    await loadFromCache();
  }

  Future<void> recordStarted() async {
    final pick = state.pick;
    if (pick == null) return;
    await _repo.recordRecommendation(
      RecommendationHistoriesCompanion.insert(
        id: _uuid.v4(),
        dateKey: pick.dateKey,
        problemSlug: pick.item.slug,
        action: 'started',
        reason: pick.breakdown.reason,
        score: drift.Value(pick.breakdown.totalScore),
      ),
    );
  }

  Future<void> skipCurrent() async {
    final pick = state.pick;
    if (pick == null) return;
    await _repo.recordRecommendation(
      RecommendationHistoriesCompanion.insert(
        id: _uuid.v4(),
        dateKey: pick.dateKey,
        problemSlug: pick.item.slug,
        action: 'skipped',
        reason: pick.breakdown.reason,
        score: drift.Value(pick.breakdown.totalScore),
      ),
    );
    await loadFromCache();
  }

  Future<String?> markAsSolved() async {
    final pick = state.pick;
    if (pick == null) return null;
    final now = _clock();
    final activityId =
        'manual_rec_${pick.item.slug}_${now.millisecondsSinceEpoch}';
    final mainTopic = pick.topics.isNotEmpty ? pick.topics.first : 'Algorithms';

    await _db.activityDao.insertActivity(
      ActivitiesCompanion.insert(
        id: activityId,
        title: pick.item.title,
        platform: pick.item.platform,
        topic: mainTopic,
        difficulty: pick.item.difficulty,
        completionDate: now,
        problemNumber: drift.Value(
          pick.item.frontendId.isNotEmpty ? pick.item.frontendId : null,
        ),
        problemUrl: drift.Value(pick.item.url),
        tags: drift.Value(pick.topics.join(', ')),
        slug: drift.Value(pick.item.slug),
        solvedAt: drift.Value(now),
        source: const drift.Value('manual'),
        githubSyncState: const drift.Value('skipped_no_code'),
      ),
    );

    await _repo.upsertProblemAndSolve(
      platform: pick.item.platform,
      platformProblemId: pick.item.frontendId.isNotEmpty
          ? pick.item.frontendId
          : pick.item.slug,
      titleSlug: pick.item.slug,
      title: pick.item.title,
      difficulty: pick.item.difficulty,
      topics: pick.topics,
      url: pick.item.url,
      solvedAt: now,
      isManualEdit: true,
    );

    await _repo.recordRecommendation(
      RecommendationHistoriesCompanion.insert(
        id: _uuid.v4(),
        dateKey: pick.dateKey,
        problemSlug: pick.item.slug,
        action: 'solved',
        reason: pick.breakdown.reason,
        score: drift.Value(pick.breakdown.totalScore),
      ),
    );

    await loadFromCache();
    return activityId;
  }
}

final dailyRecommendationProvider = StateNotifierProvider<
    DailyRecommendationController, DailyRecommendationState>((ref) {
  final controller = DailyRecommendationController(
    repository: ref.watch(codeOrbitRepositoryProvider),
    db: ref.watch(databaseProvider),
    publicClient: ref.watch(leetCodePublicClientProvider),
  );
  ref.listen<AsyncValue<List<ActivityEntry>>>(
    allActivitiesStreamProvider,
    (_, next) {
      if (next.hasValue) {
        controller.loadFromCache();
      }
    },
  );
  return controller;
});
