import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';

class UserRewardsState {
  const UserRewardsState({
    required this.totalStardustEarned,
    required this.stardustSpent,
    required this.unlockedSkinIds,
    required this.equippedSkinId,
    required this.unlockedTitleIds,
    required this.equippedTitleId,
    required this.unlockedFleetTierIds,
    required this.unlockedCompanionIds,
    required this.equippedCompanionId,
    required this.topicCounts,
    required this.nextRewardSummary,
  });

  final int totalStardustEarned;
  final int stardustSpent;
  final Set<String> unlockedSkinIds;
  final String equippedSkinId;
  final Set<String> unlockedTitleIds;
  final String? equippedTitleId;
  final Set<String> unlockedFleetTierIds;
  final Set<String> unlockedCompanionIds;
  final String? equippedCompanionId;
  final Map<String, int> topicCounts;
  final String nextRewardSummary;

  int get stardustBalance =>
      (totalStardustEarned - stardustSpent).clamp(0, 9999999);

  bool isSkinUnlocked(String id) =>
      id == 'classic_orbit' || unlockedSkinIds.contains(id);

  bool isTitleUnlocked(String id) => unlockedTitleIds.contains(id);

  bool isFleetUnlocked(String id) => unlockedFleetTierIds.contains(id);

  bool isCompanionUnlocked(String id) => unlockedCompanionIds.contains(id);

  UserRewardsState copyWith({
    int? totalStardustEarned,
    int? stardustSpent,
    Set<String>? unlockedSkinIds,
    String? equippedSkinId,
    Set<String>? unlockedTitleIds,
    String? equippedTitleId,
    Set<String>? unlockedFleetTierIds,
    Set<String>? unlockedCompanionIds,
    String? equippedCompanionId,
    Map<String, int>? topicCounts,
    String? nextRewardSummary,
  }) {
    return UserRewardsState(
      totalStardustEarned: totalStardustEarned ?? this.totalStardustEarned,
      stardustSpent: stardustSpent ?? this.stardustSpent,
      unlockedSkinIds: unlockedSkinIds ?? this.unlockedSkinIds,
      equippedSkinId: equippedSkinId ?? this.equippedSkinId,
      unlockedTitleIds: unlockedTitleIds ?? this.unlockedTitleIds,
      equippedTitleId: equippedTitleId ?? this.equippedTitleId,
      unlockedFleetTierIds: unlockedFleetTierIds ?? this.unlockedFleetTierIds,
      unlockedCompanionIds: unlockedCompanionIds ?? this.unlockedCompanionIds,
      equippedCompanionId: equippedCompanionId ?? this.equippedCompanionId,
      topicCounts: topicCounts ?? this.topicCounts,
      nextRewardSummary: nextRewardSummary ?? this.nextRewardSummary,
    );
  }

  static const initial = UserRewardsState(
    totalStardustEarned: 0,
    stardustSpent: 0,
    unlockedSkinIds: {'classic_orbit'},
    equippedSkinId: 'classic_orbit',
    unlockedTitleIds: {},
    equippedTitleId: null,
    unlockedFleetTierIds: {},
    unlockedCompanionIds: {},
    equippedCompanionId: null,
    topicCounts: {},
    nextRewardSummary: 'Log your first problem to ignite your orbit',
  );
}

class RewardsNotifier extends StateNotifier<UserRewardsState> {
  RewardsNotifier(this._ref) : super(UserRewardsState.initial) {
    _loadPersistedPrefs();
    _listenToAppChanges();
  }

  final Ref _ref;

  static const _prefSpentKey = 'stardust_spent_amount';
  static const _prefSkinsKey = 'unlocked_ring_skins';
  static const _prefEquippedSkinKey = 'equipped_ring_skin';
  static const _prefEquippedTitleKey = 'equipped_title_id';
  static const _prefEquippedCompanionKey = 'equipped_companion_id';

  Future<void> _loadPersistedPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final spent = prefs.getInt(_prefSpentKey) ?? 0;
      final skins =
          prefs.getStringList(_prefSkinsKey)?.toSet() ?? {'classic_orbit'};
      skins.add('classic_orbit');
      final equippedSkin =
          prefs.getString(_prefEquippedSkinKey) ?? 'classic_orbit';
      final equippedTitle = prefs.getString(_prefEquippedTitleKey);
      final equippedCompanion = prefs.getString(_prefEquippedCompanionKey);

      state = state.copyWith(
        stardustSpent: spent,
        unlockedSkinIds: skins,
        equippedSkinId: equippedSkin,
        equippedTitleId: equippedTitle,
        equippedCompanionId: equippedCompanion,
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
    _ref.listen(userProfileProvider, (prev, next) {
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
    final profile = _ref.read(userProfileProvider);

    final activities = activitiesAsync.value ?? <ActivityEntry>[];
    if (activities.isEmpty && stats.totalSolved == 0) {
      state = state.copyWith(
        totalStardustEarned: 0,
        unlockedTitleIds: {},
        unlockedFleetTierIds: {},
        unlockedCompanionIds: {},
        topicCounts: {},
        nextRewardSummary: 'Log your first problem to ignite your orbit',
      );
      return;
    }

    final topicCounts = <String, int>{};
    int totalStardust = 0;
    final unlockedTitles = <String>{};
    bool hasMedium = false;
    bool hasHard = false;
    bool hasNightOwl = false;
    bool hasEarlyBird = false;

    // Group activities by date (yyyy-MM-dd)
    final dateSolves = <String, List<ActivityEntry>>{};
    for (final act in activities) {
      final dateKey = StreakCalculator.toIsoDate(act.completionDate);
      dateSolves.putIfAbsent(dateKey, () => []).add(act);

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

    // Sort dates ascending to simulate daily accrual
    final sortedDates = dateSolves.keys.toList()..sort();
    int runningStreak = 0;
    DateTime? prevDate;

    for (final dStr in sortedDates) {
      final parts = dStr.split('-').map(int.parse).toList();
      final dt = DateTime(parts[0], parts[1], parts[2]);

      if (prevDate == null) {
        runningStreak = 1;
      } else {
        final diff = dt.difference(prevDate).inDays;
        if (diff == 1) {
          runningStreak++;
        } else {
          runningStreak = 1;
        }
      }
      prevDate = dt;

      final dayActs = dateSolves[dStr]!;
      totalStardust += StardustRules.dailyFirstSolveBonus;
      totalStardust += StardustRules.streakBonus(runningStreak);

      for (final act in dayActs) {
        final diff = act.difficulty.toLowerCase();
        if (diff.contains('hard')) {
          totalStardust += StardustRules.hardProblem;
        } else if (diff.contains('medium')) {
          totalStardust += StardustRules.mediumProblem;
        } else {
          totalStardust += StardustRules.easyProblem;
        }
      }
    }

    final weeklyGoal = profile.weeklyGoal;
    if (stats.solvedThisWeek >= weeklyGoal && weeklyGoal > 0) {
      totalStardust += StardustRules.weeklyGoalBonus;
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

    final unlockedCompanions = <String>{};
    final effectiveTotal = stats.displayTotalSolved;
    final hasPerfectWeek = stats.solvedThisWeek >= weeklyGoal && weeklyGoal > 0;

    for (final companion in RewardsCatalog.companions) {
      if (companion.checkUnlocked(
        totalSolved: effectiveTotal,
        bestStreak: effectiveBestStreak,
        topicCounts: topicCounts,
        hasPerfectWeek: hasPerfectWeek,
      )) {
        unlockedCompanions.add(companion.id);
      }
    }

    final nextReward = _formatNextMilestoneSummary(
      currentStreak: streak.currentStreak,
      unlockedFleet: unlockedFleet,
      topicCounts: topicCounts,
    );

    state = state.copyWith(
      totalStardustEarned: totalStardust,
      unlockedTitleIds: unlockedTitles,
      unlockedFleetTierIds: unlockedFleet,
      unlockedCompanionIds: unlockedCompanions,
      topicCounts: topicCounts,
      nextRewardSummary: nextReward,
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

  Future<bool> purchaseSkin(RingSkinItem skin) async {
    if (state.isSkinUnlocked(skin.id)) {
      await equipSkin(skin.id);
      return true;
    }
    if (state.stardustBalance < skin.price) {
      return false;
    }
    final newSpent = state.stardustSpent + skin.price;
    final newSkins = Set<String>.from(state.unlockedSkinIds)..add(skin.id);

    state = state.copyWith(
      stardustSpent: newSpent,
      unlockedSkinIds: newSkins,
      equippedSkinId: skin.id,
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefSpentKey, newSpent);
      await prefs.setStringList(_prefSkinsKey, newSkins.toList());
      await prefs.setString(_prefEquippedSkinKey, skin.id);
    } catch (_) {}
    return true;
  }

  Future<void> equipSkin(String skinId) async {
    if (!state.isSkinUnlocked(skinId)) return;
    state = state.copyWith(equippedSkinId: skinId);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefEquippedSkinKey, skinId);
    } catch (_) {}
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

  Future<void> equipCompanion(String? companionId) async {
    state = state.copyWith(equippedCompanionId: companionId);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (companionId != null) {
        await prefs.setString(_prefEquippedCompanionKey, companionId);
      } else {
        await prefs.remove(_prefEquippedCompanionKey);
      }
    } catch (_) {}
  }
}

final rewardsProvider =
    StateNotifierProvider<RewardsNotifier, UserRewardsState>((ref) {
  return RewardsNotifier(ref);
});
