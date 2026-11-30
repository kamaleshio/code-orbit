import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/error_view.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:codeorbit/core/widgets/staggered_entrance.dart';
import 'package:codeorbit/features/activity/presentation/add_problem_chooser.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/count_up_text.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/difficulty_breakdown_card.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/heatmap_12_weeks.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/weekly_orbit_ring.dart';
import 'package:codeorbit/features/history/presentation/widgets/activity_list_tile.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';
import 'package:codeorbit/features/settings/presentation/controllers/settings_controller.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/singularity_avatar_frame.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  late final ConfettiController _confettiController;
  bool _milestoneTriggered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(syncCoordinatorProvider).syncIfDue();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      ref.read(syncCoordinatorProvider).syncIfDue();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _confettiController.dispose();
    super.dispose();
  }

  void _checkMilestones(int currentStreak, bool solvedToday) {
    if (_milestoneTriggered) return;
    if (solvedToday && StreakFleetTier.milestoneDays.contains(currentStreak)) {
      _milestoneTriggered = true;
      _confettiController.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activitiesAsync = ref.watch(allActivitiesStreamProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final userProfile = ref.watch(userProfileProvider);
    final rewards = ref.watch(rewardsProvider);
    final equippedSkin = RewardsCatalog.ringSkins.firstWhere(
      (s) => s.id == rewards.equippedSkinId,
      orElse: () => RewardsCatalog.ringSkins.first,
    );

    _checkMilestones(stats.currentStreak, stats.solvedToday);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Row(
          children: [
            OrbitLogo(
              size: 28,
              onTap: () => context.go('/dashboard'),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                AppStrings.appName,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.headingLarge.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Stardust balance badge
          GestureDetector(
            onTap: () => context.go('/collection'),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm8,
                vertical: AppSpacing.xs4,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: AppRadii.fullBorder,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs4),
                  Text(
                    '${rewards.stardustBalance}',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm8),
          if (userProfile.displayName.isNotEmpty) ...[
            GestureDetector(
              onTap: () => context.push('/settings'),
              child: SingularityAvatarFrame(
                active: ref
                        .watch(stonesSnapshotProvider)
                        .valueOrNull
                        ?.badges[RarityBadgeId.singularityArchitect]
                        ?.earned ??
                    false,
                reduceMotion: userProfile.reduceMotion ||
                    (MediaQuery.maybeDisableAnimationsOf(context) ?? false),
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    userProfile.initials,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs4),
          ],
          const SizedBox(width: AppSpacing.sm8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.black,
        elevation: 4,
        onPressed: () => showAddProblemOptionsSheet(context),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: Stack(
            children: [
              // Confetti Cannon overlay
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  colors: const [
                    AppColors.primary,
                    AppColors.success,
                    Colors.white,
                    Colors.orange,
                  ],
                  numberOfParticles: 25,
                  gravity: 0.25,
                ),
              ),

              // Main Body Content
              activitiesAsync.when(
                loading: () => const DashboardFullSkeleton(),
                error: (err, _) => ErrorView(
                  title: 'Could not load your activity data',
                  message:
                      'A temporary error occurred while reading local data. Please try again.',
                  onRetry: () => ref.refresh(allActivitiesStreamProvider),
                ),
                data: (activities) {
                  if (activities.isEmpty && stats.displayTotalSolved == 0) {
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.pageMargin,
                            AppSpacing.md16,
                            AppSpacing.pageMargin,
                            0,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  icon: Icons.local_fire_department_rounded,
                                  iconColor: AppColors.primary,
                                  value: 0,
                                  suffix: ' streak',
                                  label: 'Current Streak',
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md12),
                              Expanded(
                                child: _buildStatCard(
                                  icon: Icons.task_alt_rounded,
                                  iconColor: AppColors.success,
                                  value: 0,
                                  suffix: ' solved',
                                  label: 'Total Solved',
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: EmptyState(
                            title: AppStrings.emptyDashboardTitle,
                            message: AppStrings.emptyDashboardMessage,
                            actionLabel: AppStrings.logProblem,
                            actionIcon: Icons.add_rounded,
                            onAction: () => showAddProblemOptionsSheet(context),
                          ),
                        ),
                      ],
                    );
                  }

                  final weeklyGoal = ref.watch(weeklyGoalProvider);
                  final currentFilter = ref.watch(platformFilterProvider);
                  final accounts =
                      ref.watch(connectedAccountsStreamProvider).valueOrNull ??
                          const <ConnectedAccountEntry>[];
                  ConnectedAccountEntry? leetCodeAccount;
                  for (final a in accounts) {
                    if (a.platform.toLowerCase() == 'leetcode') {
                      leetCodeAccount = a;
                      break;
                    }
                  }
                  final leetCodeSyncedCount = activities.where((a) {
                    final plat = a.platform.toLowerCase();
                    final src = a.source.toLowerCase();
                    return plat == 'leetcode' &&
                        (src == 'synced' || src == 'leetcode');
                  }).length;
                  final platformLcTotal = leetCodeAccount?.platformTotalSolved;
                  final showReconcileBanner = platformLcTotal != null &&
                      platformLcTotal > leetCodeSyncedCount;
                  final displayedActivities = currentFilter == 'all'
                      ? activities
                      : activities.where((a) {
                          final src = a.source.toLowerCase();
                          final plat = a.platform.toLowerCase();
                          final filter = currentFilter.toLowerCase();
                          if (filter == 'manual') return src == 'manual';
                          return src == filter || plat == filter;
                        }).toList();

                  return RefreshIndicator(
                    color: AppColors.primary,
                    backgroundColor: AppColors.darkSurface,
                    onRefresh: () async {
                      await ref.read(syncCoordinatorProvider).syncAllNow();
                    },
                    child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.md16,
                      AppSpacing.pageMargin,
                      104,
                    ),
                    children: [
                      // Greeting Header
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userProfile.greeting,
                              style: AppTypography.headingMedium.copyWith(
                                color: AppColors.darkTextPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              stats.solvedToday
                                  ? 'Orbit maintained today · Goal ${stats.solvedThisWeek}/$weeklyGoal this week'
                                  : 'Stay in orbit · Goal ${stats.solvedThisWeek}/$weeklyGoal this week',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.darkTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Dismissible "Finish your profile" banner for existing installs
                      if (userProfile.displayName.isEmpty &&
                          !userProfile.profileBannerDismissed) ...[
                        _buildFinishProfileCard(context),
                        const SizedBox(height: AppSpacing.md16),
                      ],

                      // 1. Daily Orbit Status Banner
                      StaggeredEntrance(
                        index: 0,
                        child: _buildDailyStatusBanner(stats.solvedToday),
                      ),
                      const SizedBox(height: AppSpacing.md16),

                      // Reconciliation / Partial Import Banner (Step A2)
                      if (showReconcileBanner) ...[
                        _buildPartialImportCard(
                          context,
                          importedCount: leetCodeSyncedCount,
                          platformTotal: platformLcTotal,
                        ),
                        const SizedBox(height: AppSpacing.md16),
                      ],

                      // Platform Filter Chips Bar
                      _buildPlatformFilterChips(
                        currentFilter,
                        allPlatformCounts:
                            ref.watch(allStatsProvider).platformCounts,
                      ),
                      if (currentFilter != 'all') ...[
                        const SizedBox(height: AppSpacing.sm8),
                        _buildActiveFilterLabel(currentFilter),
                      ],
                      const SizedBox(height: AppSpacing.xl24),

                      // 2. Weekly Orbit Ring (Uses single source of truth from Settings)
                      StaggeredEntrance(
                        index: 1,
                        child: WeeklyOrbitRing(
                          currentStreak: stats.displayStreak,
                          solvedThisWeek: stats.solvedThisWeek,
                          weeklyGoal: weeklyGoal,
                          weekDaySolves: stats.weekDaySolves,
                          gradientColors: equippedSkin.gradientColors,
                          size: 210,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md16),

                      // Next Stellar Milestone Card
                      StaggeredEntrance(
                        index: 1,
                        child: InkWell(
                          onTap: () => context.go('/collection'),
                          borderRadius: AppRadii.cardRadius,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md16,
                              vertical: AppSpacing.md12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.darkSurface,
                              borderRadius: AppRadii.cardRadius,
                              border: Border.all(color: AppColors.darkBorder),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.md12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Next Milestone',
                                        style:
                                            AppTypography.labelSmall.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        rewards.nextRewardSummary,
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.darkTextPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.darkTextTertiary,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl28),

                      // 3. Quick Stats Cards Row
                      StaggeredEntrance(
                        index: 2,
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                icon: Icons.emoji_events_outlined,
                                iconColor: AppColors.primary,
                                label: 'Best Streak',
                                value: stats.bestStreak,
                                suffix: ' d',
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md12),
                            Expanded(
                              child: _buildStatCard(
                                icon: Icons.task_alt_rounded,
                                iconColor: AppColors.success,
                                label: 'Total Solved',
                                value: stats.displayTotalSolved,
                                suffix: '',
                              ),
                            ),
                            if (stats.totalMinutes > 0) ...[
                              const SizedBox(width: AppSpacing.md12),
                              Expanded(
                                child: _buildStatCard(
                                  icon: Icons.timer_outlined,
                                  iconColor: const Color(0xFF64B5F6),
                                  label: 'Time Spent',
                                  value: stats.totalMinutes,
                                  suffix: 'm',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl28),

                      // 4. Difficulty Breakdown Card
                      StaggeredEntrance(
                        index: 3,
                        child: DifficultyBreakdownCard(
                          easyCount: stats.displayEasyCount,
                          mediumCount: stats.displayMediumCount,
                          hardCount: stats.displayHardCount,
                          totalSolved: stats.displayTotalSolved,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl28),

                      // 5. 12-Week Orbit Heatmap
                      StaggeredEntrance(
                        index: 4,
                        child: Heatmap12Weeks(
                          datesWithSolves: stats.datesWithSolves,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl28),

                      // 6. Recent Activity Header & Items
                      StaggeredEntrance(
                        index: 5,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Recent Activity',
                                style: AppTypography.headingSmall.copyWith(
                                  color: AppColors.darkTextPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.go('/history'),
                              child: Text(
                                'View All',
                                style: AppTypography.labelMedium.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm8),
                      ...displayedActivities.take(3).map((act) {
                        final showPlatformTag =
                            ref.watch(allStatsProvider).platformCounts.length >
                                1;
                        return ActivityListTile(
                          activity: act,
                          showPlatformTag: showPlatformTag,
                          onTap: () => context.push('/activity/edit/${act.id}'),
                          onDelete: () async {
                            final undoService = ref.read(undoServiceProvider);
                            final entity =
                                await undoService.softDeleteActivity(act);
                            await Haptics.lightImpact();
                            if (context.mounted) {
                              UndoService.showUndoSnackbar(
                                context: context,
                                message: 'Deleted "${act.title}".',
                                onUndo: () => undoService.restore(entity.id),
                              );
                            }
                          },
                        );
                      }),
                    ],
                  ),
                );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFinishProfileCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_circle_outlined,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Finish your profile',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Add your name and accounts for personalized greetings and stats.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                OutlinedButton(
                  onPressed: () => context.push('/onboarding'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md12,
                      vertical: AppSpacing.xs4,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Complete setup'),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.close_rounded,
              size: 20,
              color: AppColors.darkTextSecondary,
            ),
            tooltip: 'Dismiss',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () {
              ref.read(userProfileProvider.notifier).dismissProfileBanner();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformFilterChips(
    String selectedFilter, {
    required Map<String, int> allPlatformCounts,
  }) {
    final hasMultiplePlatforms = allPlatformCounts.length > 1;
    final singlePlatform = allPlatformCounts.keys.firstOrNull?.toLowerCase();

    final filters = <(String, String)>[
      ('all', 'All'),
      if (hasMultiplePlatforms || singlePlatform == 'leetcode')
        ('leetcode', 'LeetCode'),
      if (hasMultiplePlatforms || singlePlatform == 'codeforces')
        ('codeforces', 'Codeforces'),
      if (hasMultiplePlatforms) ('manual', 'Manual'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isSelected = selectedFilter == f.$1;
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm8),
            child: ChoiceChip(
              label: Text(f.$2),
              selected: isSelected,
              onSelected: (val) {
                if (val) {
                  ref.read(platformFilterProvider.notifier).state = f.$1;
                }
              },
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.darkSurfaceHigh,
              labelStyle: AppTypography.labelMedium.copyWith(
                color:
                    isSelected ? AppColors.black : AppColors.darkTextSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActiveFilterLabel(String selectedFilter) {
    final label = switch (selectedFilter.toLowerCase()) {
      'leetcode' => 'LeetCode',
      'codeforces' => 'Codeforces',
      'manual' => 'Manual',
      _ => selectedFilter,
    };

    return Row(
      children: [
        const Icon(
          Icons.filter_alt_outlined,
          size: 16,
          color: AppColors.primary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'Showing: $label only',
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => ref.read(platformFilterProvider.notifier).state = 'all',
          child: Text(
            'Show All',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.darkTextSecondary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyStatusBanner(bool solvedToday) {
    if (solvedToday) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md16,
          vertical: AppSpacing.md12,
        ),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.12),
          borderRadius: AppRadii.cardRadius,
          border: Border.all(
            color: AppColors.success.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm8),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Orbit Maintained Today!',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.darkTextPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Great job! Your practice habit stays in steady orbit.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md16,
        vertical: AppSpacing.md12,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: AppRadii.cardRadius,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bolt_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keep Your Orbit Alive!',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Log at least 1 solve today using + to protect your streak.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required int value,
    required String suffix,
    String? displayOverride,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md12),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(height: AppSpacing.sm8),
          if (displayOverride != null)
            Text(
              displayOverride,
              style: AppTypography.headingMedium.copyWith(
                color: AppColors.darkTextPrimary,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            CountUpText(
              target: value,
              suffix: suffix,
              style: AppTypography.headingMedium.copyWith(
                color: AppColors.darkTextPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.codeSmall.copyWith(
              color: AppColors.darkTextTertiary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPartialImportCard(
    BuildContext context, {
    required int importedCount,
    required int platformTotal,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm8),
              Expanded(
                child: Text(
                  'Imported $importedCount of $platformTotal. Sign in to LeetCode to import the rest.',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Public LeetCode queries cap recent submissions at 20. Sign in to LeetCode to import your full solve history and solution code.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md12),
          Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.mdBorder,
                  ),
                ),
                icon: const Icon(Icons.login_rounded, size: 16),
                label: const Text('Sign in to LeetCode'),
                onPressed: () => context.push('/settings/accounts'),
              ),
              const SizedBox(width: AppSpacing.sm8),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.darkTextTertiary,
                ),
                onPressed: () => context.push('/accounts'),
                child: const Text('Accounts'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
