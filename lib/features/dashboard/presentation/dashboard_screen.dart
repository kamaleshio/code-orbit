import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/error_view.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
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
import 'package:codeorbit/features/history/presentation/widgets/activity_list_tile.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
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
  bool _isSyncing = false;
  bool _isPushing = false;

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

  Future<void> _handleSyncAll() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    try {
      await ref.read(syncCoordinatorProvider).syncAllNow();
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Future<void> _handlePushToGitHub(BuildContext context) async {
    if (_isPushing) return;
    final repoSettings = ref.read(repoSettingsStreamProvider).valueOrNull;
    final ghUser = ref.read(gitHubUserFutureProvider).valueOrNull;
    if (ghUser == null ||
        repoSettings == null ||
        repoSettings.repoName.isEmpty) {
      await context.push('/settings/github-repo');
      return;
    }

    setState(() => _isPushing = true);
    try {
      final pipeline = ref.read(githubSyncPipelineProvider);
      AppSnackbar.showInfo(context, 'Pushing pending solutions to GitHub...');
      final result = await pipeline.pushAllPending();
      if (!context.mounted) return;
      if (result.failed == 0) {
        AppSnackbar.showSuccess(
          context,
          'Pushed ${result.pushed} problem(s) to GitHub (${result.skipped} already synced).',
        );
      } else {
        AppSnackbar.showError(
          context,
          'Pushed ${result.pushed}, ${result.failed} failed: ${result.errors.join(", ")}',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPushing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activitiesAsync = ref.watch(allActivitiesStreamProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final userProfile = ref.watch(userProfileProvider);
    final rewards = ref.watch(rewardsProvider);
    final pendingPushCount = ref.watch(pendingGitHubPushCountProvider);
    final hasSingularity = ref
            .watch(stonesSnapshotProvider)
            .valueOrNull
            ?.badges[RarityBadgeId.singularityArchitect]
            ?.earned ??
        false;

    _checkMilestones(stats.currentStreak, stats.solvedToday);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Stack(
        children: [
          ResponsiveContainer(
            child: Column(
              children: [
                // Figma App Header: Orbit emblem + Code Orbit | Stardust pill + Avatar
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg20,
                      10,
                      AppSpacing.lg20,
                      10,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 33,
                          height: 33,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2B2818),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Center(
                            child: OrbitLogo(size: 22),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            AppStrings.appName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => context.go('/collection'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.goldPillBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  size: 13,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${rewards.stardustBalance}',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (hasSingularity ||
                            userProfile.displayName.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => context.push('/settings'),
                            child: SingularityAvatarFrame(
                              active: hasSingularity,
                              reduceMotion: userProfile.reduceMotion,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF332D1B),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF534727),
                                    width: 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    userProfile.displayName.isNotEmpty
                                        ? userProfile.displayName[0]
                                            .toUpperCase()
                                        : 'C',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Main Content
                Expanded(
                  child: activitiesAsync.when(
                    loading: () => const DashboardFullSkeleton(),
                    error: (err, _) => ErrorView(
                      title: 'Could not load your activity data',
                      message: err.toString(),
                      onRetry: () =>
                          ref.invalidate(allActivitiesStreamProvider),
                    ),
                    data: (activities) {
                      final weeklyGoal = ref.watch(weeklyGoalProvider);
                      final currentFilter = ref.watch(platformFilterProvider);
                      final accounts = ref
                              .watch(connectedAccountsStreamProvider)
                              .valueOrNull ??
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
                      final platformLcTotal =
                          leetCodeAccount?.platformTotalSolved;
                      final showReconcileBanner = platformLcTotal != null &&
                          platformLcTotal > leetCodeSyncedCount;
                      final displayedActivities = currentFilter == 'all'
                          ? activities
                          : activities.where((a) {
                              final plat = a.platform.toLowerCase();
                              if (currentFilter == 'manual') {
                                return a.source.toLowerCase() == 'manual';
                              }
                              return plat == currentFilter;
                            }).toList();

                      final allPlatformCounts =
                          ref.watch(allStatsProvider).platformCounts;

                      return OrbitPullRefreshView(
                        onRefresh: _handleSyncAll,
                        isRefreshing: _isSyncing,
                        idleLabel: 'Pull to refresh',
                        refreshingLabel: 'Refreshing dashboard…',
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg20,
                            4,
                            AppSpacing.lg20,
                            36,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                            // 1. Two-line Figma Greeting
                            _buildGreetingHeader(userProfile.greeting),
                            const SizedBox(height: 16),

                            // Dismissible "Finish your profile" banner
                            if (userProfile.displayName.isEmpty &&
                                !userProfile.profileBannerDismissed) ...[
                              _buildFinishProfileCard(context),
                              const SizedBox(height: 16),
                            ],

                            // Reconciliation / Partial Import Banner
                            if (showReconcileBanner) ...[
                              _buildPartialImportCard(
                                context,
                                importedCount: leetCodeSyncedCount,
                                platformTotal: platformLcTotal,
                              ),
                              const SizedBox(height: 16),
                            ],

                            // 2. Full-width Figma "+ Log a solve" CTA Button (no FAB)
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: FilledButton.icon(
                                onPressed: () =>
                                    showAddProblemOptionsSheet(context),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: const Color(0xFF19170E),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.add_rounded, size: 20),
                                label: const Text(
                                  'Log a solve',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            if (activities.isEmpty) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.darkSurface,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppColors.darkBorder,
                                        ),
                                      ),
                                      child: const Text(
                                        '0 solved',
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.darkTextSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.darkSurface,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppColors.darkBorder,
                                        ),
                                      ),
                                      child: const Text(
                                        '0 streak',
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.darkTextSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              EmptyState(
                                title: AppStrings.emptyDashboardTitle,
                                message: AppStrings.emptyDashboardMessage,
                                actionLabel: 'Log a Problem',
                                onAction: () =>
                                    showAddProblemOptionsSheet(context),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildActionSurfaceButton(
                                      onTap: _handleSyncAll,
                                      icon: _isSyncing
                                          ? const OrbitPullRefreshOrb(
                                              size: 16,
                                              isRefreshing: true,
                                            )
                                          : const Icon(
                                              Icons.sync_rounded,
                                              size: 16,
                                              color: AppColors.darkTextPrimary,
                                            ),
                                      label: _syncButtonLabel(currentFilter),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _buildActionSurfaceButton(
                                      onTap: () =>
                                          _handlePushToGitHub(context),
                                      icon: _isPushing
                                          ? const OrbitPullRefreshOrb(
                                              size: 16,
                                              isRefreshing: true,
                                            )
                                          : const Icon(
                                              Icons.upload_rounded,
                                              size: 16,
                                              color: AppColors.darkTextPrimary,
                                            ),
                                      label: pendingPushCount > 0
                                          ? 'Push ($pendingPushCount)'
                                          : 'Push to GitHub',
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              // 3. "Your progress" Section
                              const Text(
                                'Your progress',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.55,
                                  color: AppColors.darkTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Platform Filter Chips Bar
                              _buildPlatformFilterChips(
                                currentFilter,
                                allPlatformCounts: allPlatformCounts,
                              ),
                              if (currentFilter != 'all') ...[
                                const SizedBox(height: 8),
                                _buildActiveFilterLabel(currentFilter),
                              ],
                              const SizedBox(height: 12),

                              // Dual Sync All + Push to GitHub Action Row
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildActionSurfaceButton(
                                      onTap: _handleSyncAll,
                                      icon: _isSyncing
                                          ? const OrbitPullRefreshOrb(
                                              size: 16,
                                              isRefreshing: true,
                                            )
                                          : const Icon(
                                              Icons.sync_rounded,
                                              size: 16,
                                              color: AppColors.darkTextPrimary,
                                            ),
                                      label: _syncButtonLabel(currentFilter),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _buildActionSurfaceButton(
                                      onTap: () =>
                                          _handlePushToGitHub(context),
                                      icon: _isPushing
                                          ? const OrbitPullRefreshOrb(
                                              size: 16,
                                              isRefreshing: true,
                                            )
                                          : const Icon(
                                              Icons.upload_rounded,
                                              size: 16,
                                              color: AppColors.darkTextPrimary,
                                            ),
                                      label: pendingPushCount > 0
                                          ? 'Push ($pendingPushCount)'
                                          : 'Push to GitHub',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // 4. Warm Gold Current Streak + Weekly Goal Card
                              StaggeredEntrance(
                                index: 0,
                                child: _buildStreakCard(
                                  currentStreak: stats.displayStreak,
                                  solvedToday: stats.solvedToday,
                                  solvedThisWeek: stats.solvedThisWeek,
                                  weeklyGoal: weeklyGoal,
                                  weekDaySolves: stats.weekDaySolves,
                                ),
                              ),
                              const SizedBox(height: 14),

                              // 5. Quick Stats Cards Row
                              StaggeredEntrance(
                                index: 1,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        icon: Icons.emoji_events_outlined,
                                        iconColor: AppColors.primary,
                                        label: 'Best Streak',
                                        value: stats.bestStreak,
                                        suffix: 'd',
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildStatCard(
                                        icon: Icons.task_alt_rounded,
                                        iconColor: AppColors.easy,
                                        label: 'Total Solved',
                                        value: stats.displayTotalSolved,
                                        suffix: '',
                                      ),
                                    ),
                                    if (stats.totalMinutes > 0) ...[
                                      const SizedBox(width: 12),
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
                              const SizedBox(height: 14),

                              // 6. Next Milestone Card
                              StaggeredEntrance(
                                index: 2,
                                child: InkWell(
                                  onTap: () => context.go('/collection'),
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(18)),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkSurface,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: AppColors.darkBorder,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: AppColors.goldTileBg,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: const Icon(
                                            Icons.auto_awesome,
                                            color: AppColors.primary,
                                            size: 18,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Next milestone',
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                rewards.nextRewardSummary,
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 13,
                                                  color:
                                                      AppColors.darkTextPrimary,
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
                              const SizedBox(height: 14),

                              // 7. Difficulty Breakdown Card
                              StaggeredEntrance(
                                index: 3,
                                child: DifficultyBreakdownCard(
                                  easyCount: stats.displayEasyCount,
                                  mediumCount: stats.displayMediumCount,
                                  hardCount: stats.displayHardCount,
                                  totalSolved: stats.displayTotalSolved,
                                ),
                              ),
                              const SizedBox(height: 14),

                              // 8. 12-Week Orbit Heatmap
                              StaggeredEntrance(
                                index: 4,
                                child: Heatmap12Weeks(
                                  datesWithSolves: stats.datesWithSolves,
                                ),
                              ),
                              const SizedBox(height: 20),

                              // 9. Recent Activity Header & Compact Cards
                              StaggeredEntrance(
                                index: 5,
                                child: Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Recent activity',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 19,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.55,
                                          color: AppColors.darkTextPrimary,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => context.go('/history'),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'View all',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...displayedActivities.take(3).map((act) {
                                final showPlatformTag =
                                    allPlatformCounts.length > 1;
                                return ActivityListTile(
                                  activity: act,
                                  showPlatformTag: showPlatformTag,
                                  onTap: () =>
                                      context.push('/activity/edit/${act.id}'),
                                  onDelete: () async {
                                    final undoService =
                                        ref.read(undoServiceProvider);
                                    final entity = await undoService
                                        .softDeleteActivity(act);
                                    await Haptics.lightImpact();
                                    if (context.mounted) {
                                      UndoService.showUndoSnackbar(
                                        context: context,
                                        message: 'Deleted "${act.title}".',
                                        onUndo: () =>
                                            undoService.restore(entity.id),
                                      );
                                    }
                                  },
                                );
                              }),
                            ],
                          ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Milestone Confetti Burst Overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [
                AppColors.primary,
                AppColors.easy,
                Colors.white,
              ],
              numberOfParticles: 24,
              maxBlastForce: 20,
              minBlastForce: 8,
            ),
          ),
        ],
      ),
    );
  }

  String _syncButtonLabel(String filter) {
    return switch (filter.toLowerCase()) {
      'leetcode' => 'Sync LeetCode',
      'codeforces' => 'Sync Codeforces',
      'manual' => 'Sync manual',
      _ => 'Sync all',
    };
  }

  Widget _buildGreetingHeader(String rawGreeting) {
    final parts = rawGreeting.split(', ');
    if (parts.length >= 2) {
      final firstLine = '${parts[0]},';
      final secondLine = parts.sublist(1).join(', ');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            firstLine,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 32,
              height: 1.12,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.95,
              color: AppColors.darkTextPrimary,
            ),
          ),
          Text(
            secondLine,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 32,
              height: 1.12,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.95,
              color: AppColors.darkTextPrimary,
            ),
          ),
        ],
      );
    }
    return Text(
      rawGreeting,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 32,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.95,
        color: AppColors.darkTextPrimary,
      ),
    );
  }

  Widget _buildActionSurfaceButton({
    required VoidCallback onTap,
    required Widget icon,
    required String label,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkTextPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard({
    required int currentStreak,
    required bool solvedToday,
    required int solvedThisWeek,
    required int weeklyGoal,
    required List<bool> weekDaySolves,
  }) {
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final todayIdx = (DateTime.now().weekday - 1).clamp(0, 6);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.goldSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.goldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.goldTileBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  solvedToday
                      ? Icons.local_fire_department_rounded
                      : Icons.bolt_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current streak',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    Text(
                      solvedToday
                          ? 'Orbit Maintained Today!'
                          : 'Keep Your Orbit Alive!',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: solvedToday
                            ? const Color(0xFF69E1AE)
                            : const Color(0xFFC2AF78),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.goldTileBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.goldBorder),
                ),
                child: Text(
                  '$solvedThisWeek/$weeklyGoal goal',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Hero Streak Count + Label
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              CountUpText(
                target: currentStreak,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 57,
                  height: 0.95,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2.0,
                  color: AppColors.primary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  currentStreak == 1 ? 'day in orbit' : 'days in orbit',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFC2AF78),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: AppColors.goldBorder, height: 1),
          const SizedBox(height: 14),

          // Weekly Goal Row & M-T-W-T-F-S-S 7-day strip
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Weekly goal',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '$solvedThisWeek of $weeklyGoal solved',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFC2AF78),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(7, (i) {
              final solved = i < weekDaySolves.length && weekDaySolves[i];
              final isToday = i == todayIdx;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 6 ? 6 : 0),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: AppMotion.fast,
                        height: 36,
                        decoration: BoxDecoration(
                          color: solved
                              ? AppColors.primary
                              : (isToday
                                  ? const Color(0xFF39321D)
                                  : const Color(0xFF1F1D15)),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: solved
                                ? AppColors.primary
                                : (isToday
                                    ? const Color(0xFF928049)
                                    : AppColors.goldBorder),
                            width: isToday && !solved ? 1.5 : 1.0,
                          ),
                        ),
                        child: Center(
                          child: solved
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Color(0xFF19170E),
                                )
                              : Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: isToday
                                        ? AppColors.primary
                                        : const Color(0xFF564D34),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        dayLabels[i],
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight:
                              isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isToday
                              ? AppColors.darkTextPrimary
                              : AppColors.darkTextTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFinishProfileCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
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
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () {
                ref.read(platformFilterProvider.notifier).state = f.$1;
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: AppMotion.fast,
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryVariant
                      : const Color(0xFF15171A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryVariant
                        : const Color(0xFF3A3D41),
                  ),
                ),
                child: Center(
                  child: Text(
                    f.$2,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF19170E)
                          : const Color(0xFFE1E3E7),
                    ),
                  ),
                ),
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

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required int value,
    required String suffix,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(height: 10),
          CountUpText(
            target: value,
            suffix: suffix,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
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
        borderRadius: BorderRadius.circular(18),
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
