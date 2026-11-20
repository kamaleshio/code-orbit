import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/staggered_entrance.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/count_up_text.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/difficulty_breakdown_card.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/heatmap_12_weeks.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/weekly_orbit_ring.dart';
import 'package:codeorbit/features/history/presentation/widgets/activity_list_tile.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late final ConfettiController _confettiController;
  bool _milestoneTriggered = false;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _checkMilestones(int currentStreak, bool solvedToday) {
    if (_milestoneTriggered) return;
    const milestones = [3, 7, 14, 30, 50, 100];
    if (solvedToday && milestones.contains(currentStreak)) {
      _milestoneTriggered = true;
      _confettiController.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activitiesAsync = ref.watch(allActivitiesStreamProvider);
    final stats = ref.watch(dashboardStatsProvider);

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
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: AppSpacing.sm8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.black,
        elevation: 4,
        onPressed: () => context.push('/activity/add'),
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
                loading: () => const Center(child: OrbitLoader()),
                error: (err, _) => Center(child: Text('Error: $err')),
                data: (activities) {
                  if (activities.isEmpty) {
                    return EmptyState(
                      title: AppStrings.emptyDashboardTitle,
                      message: AppStrings.emptyDashboardMessage,
                      actionLabel: AppStrings.logProblem,
                      actionIcon: Icons.add_rounded,
                      onAction: () => context.push('/activity/add'),
                    );
                  }

                  final currentFilter = ref.watch(platformFilterProvider);
                  final displayedActivities = currentFilter == 'all'
                      ? activities
                      : activities.where((a) {
                          final src = a.source.toLowerCase();
                          final plat = a.platform.toLowerCase();
                          final filter = currentFilter.toLowerCase();
                          if (filter == 'manual') return src == 'manual';
                          return src == filter || plat == filter;
                        }).toList();

                  return ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageMargin,
                      vertical: AppSpacing.md16,
                    ),
                    children: [
                      // 1. Daily Orbit Status Banner
                      StaggeredEntrance(
                        index: 0,
                        child: _buildDailyStatusBanner(stats.solvedToday),
                      ),
                      const SizedBox(height: AppSpacing.md16),

                      // Platform Filter Chips Bar
                      _buildPlatformFilterChips(currentFilter),
                      const SizedBox(height: AppSpacing.xl24),

                      // 2. Weekly Orbit Ring
                      StaggeredEntrance(
                        index: 1,
                        child: WeeklyOrbitRing(
                          currentStreak: stats.currentStreak,
                          solvedThisWeek: stats.solvedThisWeek,
                          weeklyGoal: 5,
                          weekDaySolves: stats.weekDaySolves,
                          size: 210,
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
                                value: stats.totalSolved,
                                suffix: '',
                              ),
                            ),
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
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl28),

                      // 4. Difficulty Breakdown Card
                      StaggeredEntrance(
                        index: 3,
                        child: DifficultyBreakdownCard(
                          easyCount: stats.easyCount,
                          mediumCount: stats.mediumCount,
                          hardCount: stats.hardCount,
                          totalSolved: stats.totalSolved,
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Recent Activity',
                              style: AppTypography.headingSmall.copyWith(
                                color: AppColors.darkTextPrimary,
                                fontWeight: FontWeight.w600,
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
                        return ActivityListTile(
                          activity: act,
                          onTap: () => context.push('/activity/edit/${act.id}'),
                          onDelete: () => ref
                              .read(activityRepositoryProvider)
                              .deleteActivity(act.id),
                        );
                      }),
                      const SizedBox(height: AppSpacing.xl32),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformFilterChips(String selectedFilter) {
    const filters = [
      ('all', 'All'),
      ('leetcode', 'LeetCode'),
      ('codeforces', 'Codeforces'),
      ('manual', 'Manual'),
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
                  'Log at least 1 solve today to protect your streak.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm8),
          TextButton(
            onPressed: () => context.push('/activity/add'),
            style: TextButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.black,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md12,
                vertical: AppSpacing.xs4,
              ),
            ),
            child: Text(
              'Log Now',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.black,
                fontWeight: FontWeight.w700,
              ),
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
              fontSize: 10,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
