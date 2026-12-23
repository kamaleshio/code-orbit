import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/core/network/api_client.dart';
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';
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
    this.isPickCompleted = false,
    this.dailyTargetLabel = '1 problem · 20 min',
    this.errorMessage,
  });

  final bool isLoading;
  final bool isSyncingCatalog;
  final int catalogCount;
  final RecommendationPreferences prefs;
  final DailyRecommendationPick? pick;
  final bool isPickCompleted;
  final String dailyTargetLabel;
  final String? errorMessage;

  DailyRecommendationState copyWith({
    bool? isLoading,
    bool? isSyncingCatalog,
    int? catalogCount,
    RecommendationPreferences? prefs,
    DailyRecommendationPick? pick,
    bool clearPick = false,
    bool? isPickCompleted,
    String? dailyTargetLabel,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DailyRecommendationState(
      isLoading: isLoading ?? this.isLoading,
      isSyncingCatalog: isSyncingCatalog ?? this.isSyncingCatalog,
      catalogCount: catalogCount ?? this.catalogCount,
      prefs: prefs ?? this.prefs,
      pick: clearPick ? null : (pick ?? this.pick),
      isPickCompleted: isPickCompleted ?? this.isPickCompleted,
      dailyTargetLabel: dailyTargetLabel ?? this.dailyTargetLabel,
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
      final now = _clock();
      final dateKey = _dateKey(now);
      final rawPrefs = await _repo.getPreference(_prefKey);
      final prefs = RecommendationPreferences.fromJsonString(rawPrefs);
      final catalog = await _repo.getProblemCatalog();
      final history = await _db.activityDao.getAllActivities();
      final practiceEvents = await _db.foundationDao.getPracticeEvents();
      final recHistory = await _repo.getRecentRecommendations(limit: 80);

      // Build canonical verified solve set without double-counting duplicates
      // or counting failed submissions.
      final verifiedKeys = <String>{};
      for (final activity in history) {
        if (activity.source == 'failed') continue;
        verifiedKeys.add(CanonicalProblemIdentity.computeKeyForEntry(activity));
      }
      for (final event in practiceEvents) {
        if (event.source == 'failed') continue;
        if (event.canonicalKey.trim().isNotEmpty) {
          verifiedKeys.add(event.canonicalKey.trim());
        }
      }

      var pick = _engine.pickDaily(
        catalog: catalog,
        solveHistory: history,
        recommendationHistory: recHistory,
        prefs: prefs,
        now: now,
      );

      // Sticky same-day completion detection: if today's shown/started Daily
      // Focus item (not skipped today) was verified as solved in local history,
      // keep showing it as Completed instead of vanishing mid-day.
      final skippedToday = recHistory
          .where((r) => r.dateKey == dateKey && r.action == 'skipped')
          .map((r) => r.problemSlug)
          .toSet();
      final stickyCandidate = recHistory.where(
        (r) =>
            r.dateKey == dateKey &&
            (r.action == 'shown' || r.action == 'started') &&
            !skippedToday.contains(r.problemSlug),
      );
      if (stickyCandidate.isNotEmpty) {
        final slug = stickyCandidate.first.problemSlug;
        final matchedCatalog = catalog.where((c) => c.slug == slug).firstOrNull;
        if (matchedCatalog != null) {
          final canonical = CanonicalProblemIdentity.computeKey(
            platform: matchedCatalog.platform,
            slug: matchedCatalog.slug,
            title: matchedCatalog.title,
            url: matchedCatalog.url,
            externalId: matchedCatalog.slug,
            problemNumber: matchedCatalog.frontendId,
          );
          if (verifiedKeys.contains(canonical)) {
            List<String> topics = const [];
            try {
              final decoded = jsonDecode(matchedCatalog.topicsJson);
              if (decoded is List) {
                topics = decoded.map((e) => e.toString()).toList();
              }
            } catch (_) {}
            pick = DailyRecommendationPick(
              item: matchedCatalog,
              topics: topics,
              dateKey: dateKey,
              alreadySolved: true,
              breakdown: const RecommendationScoreBreakdown(
                unsolved: 0,
                weakTopicMatch: 0,
                difficultyFit: 0,
                preferredTopic: 0,
                progression: 0,
                variety: 0,
                unseen: 0,
                penalty: 0,
                totalScore: 10.0,
                reason: "Verified solve recorded for today's Daily Focus",
              ),
            );
          }
        }
      }

      var isPickCompleted = false;
      if (pick != null) {
        final pickCanonical = CanonicalProblemIdentity.computeKey(
          platform: pick.item.platform,
          slug: pick.item.slug,
          title: pick.item.title,
          url: pick.item.url,
          externalId: pick.item.slug,
          problemNumber: pick.item.frontendId,
        );
        isPickCompleted = verifiedKeys.contains(pickCanonical);

        final alreadyLoggedToday = recHistory.any(
          (r) =>
              r.dateKey == pick!.dateKey &&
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
        isPickCompleted: isPickCompleted,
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

  String _dateKey(DateTime dt) {
    final local = dt.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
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
