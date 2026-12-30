import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/main.dart';

class UserRewardsState {
  const UserRewardsState({
    required this.unlockedTitleIds,
    required this.equippedTitleId,
    required this.unlockedFleetTierIds,
    required this.topicCounts,
    required this.nextMilestoneSummary,
    this.titleProgress = const {},
  });

  final Set<String> unlockedTitleIds;
  final String? equippedTitleId;
  final Set<String> unlockedFleetTierIds;
  final Map<String, int> topicCounts;
  final String nextMilestoneSummary;
  final Map<String, ({int current, int target})> titleProgress;

  bool isTitleUnlocked(String id) => unlockedTitleIds.contains(id);

  bool isFleetUnlocked(String id) => unlockedFleetTierIds.contains(id);

  UserRewardsState copyWith({
    Set<String>? unlockedTitleIds,
    String? equippedTitleId,
    bool clearEquippedTitle = false,
    Set<String>? unlockedFleetTierIds,
    Map<String, int>? topicCounts,
    String? nextMilestoneSummary,
    Map<String, ({int current, int target})>? titleProgress,
  }) {
    return UserRewardsState(
      unlockedTitleIds: unlockedTitleIds ?? this.unlockedTitleIds,
      equippedTitleId:
          clearEquippedTitle ? null : (equippedTitleId ?? this.equippedTitleId),
      unlockedFleetTierIds: unlockedFleetTierIds ?? this.unlockedFleetTierIds,
      topicCounts: topicCounts ?? this.topicCounts,
      nextMilestoneSummary: nextMilestoneSummary ?? this.nextMilestoneSummary,
      titleProgress: titleProgress ?? this.titleProgress,
    );
  }

  static const initial = UserRewardsState(
    unlockedTitleIds: {},
    equippedTitleId: null,
    unlockedFleetTierIds: {},
    topicCounts: {},
    nextMilestoneSummary: 'Log your first problem to ignite your orbit',
  );
}

class RewardsNotifier extends StateNotifier<UserRewardsState> {
  RewardsNotifier(this._ref) : super(UserRewardsState.initial) {
    _loadPersistedPrefs();
    _listenToAppChanges();
  }

  final Ref _ref;

  static const _prefEquippedTitleKey = 'equipped_title_id';

  Future<void> _loadPersistedPrefs() async {
    try {
      String? equippedTitle;
      try {
        equippedTitle = await _ref
            .read(databaseProvider)
            .foundationDao
            .getPreference(_prefEquippedTitleKey);
      } catch (_) {}

      final prefs = await SharedPreferences.getInstance();
      equippedTitle ??= prefs.getString(_prefEquippedTitleKey);

      if (equippedTitle != null && equippedTitle.trim().isNotEmpty) {
        state = state.copyWith(equippedTitleId: equippedTitle.trim());
      }
    } catch (_) {}
  }

  void _listenToAppChanges() {
    _ref.listen(allActivitiesStreamProvider, (prev, next) {
      _recompute();
    });
    _ref.listen(dashboardStatsProvider, (prev, next) {
      _recompute();
    });
    _ref.listen(stonesSnapshotProvider, (prev, next) {
      _recompute();
    });
    _recompute();
  }

  void _recompute() {
    final activitiesAsync = _ref.read(allActivitiesStreamProvider);
    final stats = _ref.read(dashboardStatsProvider);

    final activities = activitiesAsync.value ?? <ActivityEntry>[];
    if (activities.isEmpty && stats.totalSolved == 0) {
      state = state.copyWith(
        unlockedTitleIds: {},
        unlockedFleetTierIds: {},
        topicCounts: {},
        nextMilestoneSummary: 'Log your first problem to ignite your orbit',
      );
      return;
    }

    final topicCounts = <String, int>{};
    final unlockedTitles = <String>{};
    var mediumCount = 0;
    var hardCount = 0;
    var hasNightOwl = false;
    var hasEarlyBird = false;
    final languages = <String>{};

    for (final act in activities) {
      final topic = act.topic.trim();
      if (topic.isNotEmpty) {
        topicCounts[topic] = (topicCounts[topic] ?? 0) + 1;
      }

      final diff = act.difficulty.toLowerCase();
      if (diff.contains('medium')) mediumCount++;
      if (diff.contains('hard')) hardCount++;

      final lang = act.language?.trim().toLowerCase() ?? '';
      if (lang.isNotEmpty) languages.add(lang);

      final localHour = act.completionDate.toLocal().hour;
      if (localHour >= 23 || localHour < 4) hasNightOwl = true;
      if (localHour >= 5 && localHour < 7) hasEarlyBird = true;
    }

    final uniqueSolvedCount =
        stats.totalSolved > 0 ? stats.totalSolved : activities.length;
    final maxTopicCount = topicCounts.values.isEmpty
        ? 0
        : topicCounts.values.reduce((a, b) => a > b ? a : b);

    final streak = StreakCalculator.calculateStreak(
      dates: activities.map((a) => a.completionDate),
    );
    final effectiveBestStreak = streak.bestStreak;
    final effectiveStreak = streak.currentStreak > effectiveBestStreak
        ? streak.currentStreak
        : effectiveBestStreak;

    final stonesSnap = _ref.read(stonesSnapshotProvider).valueOrNull;
    final hasSingularity =
        stonesSnap?.badges[RarityBadgeId.singularityArchitect]?.earned ?? false;

    final progress = <String, ({int current, int target})>{
      'title_pioneer': (current: uniqueSolvedCount.clamp(0, 1), target: 1),
      'title_ascending': (current: mediumCount.clamp(0, 5), target: 5),
      'title_night_owl': (current: hasNightOwl ? 1 : 0, target: 1),
      'title_early_bird': (current: hasEarlyBird ? 1 : 0, target: 1),
      'title_solar_flare': (
        current: effectiveStreak.clamp(
            0, StreakFleetTier.orbitalShuttle.requiredStreak),
        target: StreakFleetTier.orbitalShuttle.requiredStreak,
      ),
      'title_weaver': (current: maxTopicCount.clamp(0, 10), target: 10),
      'title_regular_25': (current: uniqueSolvedCount.clamp(0, 25), target: 25),
      'title_gravity': (current: hardCount.clamp(0, 10), target: 10),
      'title_half_century': (
        current: uniqueSolvedCount.clamp(0, 50),
        target: 50,
      ),
      'title_polyglot': (current: languages.length.clamp(0, 2), target: 2),
      'title_station_commander': (
        current: effectiveStreak.clamp(0, 30),
        target: 30,
      ),
      'title_centurion_100': (
        current: uniqueSolvedCount.clamp(0, 100),
        target: 100,
      ),
      'title_singularity_architect': (
        current: hasSingularity ? 1 : 0,
        target: 1,
      ),
      'title_grandmaster_250': (
        current: uniqueSolvedCount.clamp(0, 250),
        target: 250,
      ),
      'title_century_streak': (
        current: effectiveStreak.clamp(0, 100),
        target: 100,
      ),
    };

    for (final entry in progress.entries) {
      if (entry.value.current >= entry.value.target) {
        unlockedTitles.add(entry.key);
      }
    }

    final unlockedFleet = <String>{};
    for (final tier in StreakFleetTier.sharedMilestones) {
      if (effectiveBestStreak >= tier.requiredStreak) {
        unlockedFleet.add(tier.id);
      }
    }

    final nextReward = _formatNextMilestoneSummary(
      currentStreak: streak.currentStreak,
      unlockedFleet: unlockedFleet,
      topicCounts: topicCounts,
    );

    state = state.copyWith(
      unlockedTitleIds: unlockedTitles,
      unlockedFleetTierIds: unlockedFleet,
      topicCounts: topicCounts,
      nextMilestoneSummary: nextReward,
      titleProgress: progress,
    );
  }

  /// Computes next milestone summary from solve dates using [StreakCalculator.calculateStreak].
  static String computeNextMilestoneSummary({
    required Iterable<DateTime> solveDates,
    Map<String, int> topicCounts = const {},
    DateTime? now,
  }) {
    final dateList = solveDates.toList();
    if (dateList.isEmpty) {
      return 'Log your first problem to ignite your orbit';
    }
    final streak = StreakCalculator.calculateStreak(dates: dateList, now: now);
    final unlockedFleet = <String>{};
    for (final tier in StreakFleetTier.sharedMilestones) {
      if (streak.bestStreak >= tier.requiredStreak) {
        unlockedFleet.add(tier.id);
      }
    }
    return _formatNextMilestoneSummary(
      currentStreak: streak.currentStreak,
      unlockedFleet: unlockedFleet,
      topicCounts: topicCounts,
    );
  }

  static String _formatNextMilestoneSummary({
    required int currentStreak,
    required Set<String> unlockedFleet,
    required Map<String, int> topicCounts,
  }) {
    for (final tier in StreakFleetTier.sharedMilestones) {
      if (!unlockedFleet.contains(tier.id)) {
        final needed =
            (tier.requiredStreak - currentStreak).clamp(1, tier.requiredStreak);
        final unit = needed == 1 ? 'day' : 'days';
        return '$needed $unit of streak to unlock ${tier.title}';
      }
    }

    TopicConstellation? closestConstellation;
    int minRemaining = 999;
    for (final c in RewardsCatalog.constellations) {
      final currentCount = topicCounts[c.topicKey] ?? 0;
      final rem = c.problemsUntilNextTier(currentCount);
      if (rem > 0 && rem < minRemaining) {
        minRemaining = rem;
        closestConstellation = c;
      }
    }
    if (closestConstellation != null) {
      final nextTier = closestConstellation
          .nextTier(topicCounts[closestConstellation.topicKey] ?? 0);
      return '$minRemaining more ${closestConstellation.topicKey} solves to light ${nextTier.displayName} star';
    }

    return 'All current stellar milestones achieved!';
  }

  Future<void> equipTitle(String? titleId) async {
    state = state.copyWith(
      equippedTitleId: titleId,
      clearEquippedTitle: titleId == null,
    );
    try {
      await _ref
          .read(databaseProvider)
          .foundationDao
          .setPreference(_prefEquippedTitleKey, titleId ?? '');
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      if (titleId != null) {
        await prefs.setString(_prefEquippedTitleKey, titleId);
      } else {
        await prefs.remove(_prefEquippedTitleKey);
      }
    } catch (_) {}
  }
}

final rewardsProvider =
    StateNotifierProvider<RewardsNotifier, UserRewardsState>((ref) {
  return RewardsNotifier(ref);
});
