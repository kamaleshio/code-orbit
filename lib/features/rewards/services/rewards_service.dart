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

class UserRewardsState {
  const UserRewardsState({
    required this.unlockedTitleIds,
    required this.equippedTitleId,
    required this.unlockedFleetTierIds,
    required this.topicCounts,
    required this.nextMilestoneSummary,
  });

  final Set<String> unlockedTitleIds;
  final String? equippedTitleId;
  final Set<String> unlockedFleetTierIds;
  final Map<String, int> topicCounts;
  final String nextMilestoneSummary;

  bool isTitleUnlocked(String id) => unlockedTitleIds.contains(id);

  bool isFleetUnlocked(String id) => unlockedFleetTierIds.contains(id);

  UserRewardsState copyWith({
    Set<String>? unlockedTitleIds,
    String? equippedTitleId,
    Set<String>? unlockedFleetTierIds,
    Map<String, int>? topicCounts,
    String? nextMilestoneSummary,
  }) {
    return UserRewardsState(
      unlockedTitleIds: unlockedTitleIds ?? this.unlockedTitleIds,
      equippedTitleId: equippedTitleId ?? this.equippedTitleId,
      unlockedFleetTierIds: unlockedFleetTierIds ?? this.unlockedFleetTierIds,
      topicCounts: topicCounts ?? this.topicCounts,
      nextMilestoneSummary: nextMilestoneSummary ?? this.nextMilestoneSummary,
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
      final prefs = await SharedPreferences.getInstance();
      final equippedTitle = prefs.getString(_prefEquippedTitleKey);

      state = state.copyWith(
        equippedTitleId: equippedTitle,
      );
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
    bool hasMedium = false;
    bool hasHard = false;
    bool hasNightOwl = false;
    bool hasEarlyBird = false;

    for (final act in activities) {
      final topic = act.topic.trim();
      if (topic.isNotEmpty) {
        topicCounts[topic] = (topicCounts[topic] ?? 0) + 1;
      }

      final diff = act.difficulty.toLowerCase();
      if (diff.contains('medium')) hasMedium = true;
      if (diff.contains('hard')) hasHard = true;

      final localHour = act.completionDate.toLocal().hour;
      if (localHour >= 23 || localHour < 4) hasNightOwl = true;
      if (localHour >= 5 && localHour < 7) hasEarlyBird = true;
    }

    if (activities.isNotEmpty) unlockedTitles.add('title_pioneer');
    if (hasMedium) unlockedTitles.add('title_ascending');
    if (hasHard) unlockedTitles.add('title_gravity');
    final streak = StreakCalculator.calculateStreak(
      dates: activities.map((a) => a.completionDate),
    );
    if (streak.bestStreak >= StreakFleetTier.orbitalShuttle.requiredStreak ||
        streak.currentStreak >= StreakFleetTier.orbitalShuttle.requiredStreak) {
      unlockedTitles.add('title_solar_flare');
    }
    if (hasNightOwl) unlockedTitles.add('title_night_owl');
    if (hasEarlyBird) unlockedTitles.add('title_early_bird');

    for (final count in topicCounts.values) {
      if (count >= 10) {
        unlockedTitles.add('title_weaver');
        break;
      }
    }

    final stonesSnap = _ref.read(stonesSnapshotProvider).valueOrNull;
    if (stonesSnap?.badges[RarityBadgeId.singularityArchitect]?.earned ??
        false) {
      unlockedTitles.add('title_singularity_architect');
    }

    final effectiveBestStreak = streak.bestStreak;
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
    state = state.copyWith(equippedTitleId: titleId);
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
