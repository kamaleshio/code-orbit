import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/constants/platforms.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/error_view.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:codeorbit/core/widgets/staggered_entrance.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesAsync = ref.watch(allActivitiesStreamProvider);
    final stats = ref.watch(allStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(
          AppStrings.navInsights,
          style: AppTypography.headingLarge.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: activitiesAsync.when(
            loading: () => const InsightsFullSkeleton(),
            error: (err, _) => ErrorView(
              title: 'Could not load practice insights',
              message:
                  'Unable to calculate insights from local data. Please try again.',
              onRetry: () => ref.refresh(allActivitiesStreamProvider),
            ),
            data: (activities) {
              if (activities.isEmpty) {
                return EmptyState(
                  title: 'No Practice Stats Yet',
                  message:
                      'Solve problems to unlock topic mastery, platform breakdown, and streak milestones.',
                  actionLabel: AppStrings.logProblem,
                  actionIcon: Icons.add_rounded,
                  onAction: () => context.push('/activity/add'),
                );
              }

              // Derived from the shared single-query stats provider
              final sortedTopics = stats.topicCounts.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));

              return ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                  vertical: AppSpacing.md16,
                ),
                children: [
                  // 1. Streak Milestones Row
                  StaggeredEntrance(
                    index: 0,
                    child: _buildMilestonesCard(stats.bestStreak),
                  ),
                  const SizedBox(height: AppSpacing.xl24),

                  // 2. Weekly Trend Chart
                  StaggeredEntrance(
                    index: 1,
                    child: _buildWeeklyTrendCard(activities),
                  ),
                  const SizedBox(height: AppSpacing.xl24),

                  // 3. Platform Distribution (only shown when > 1 platform has data)
                  if (stats.platformCounts.length > 1) ...[
                    StaggeredEntrance(
                      index: 2,
                      child: _buildPlatformCard(
                          stats.platformCounts, stats.totalSolved),
                    ),
                    const SizedBox(height: AppSpacing.xl24),
                  ],

                  // 4. Topic Mastery
                  StaggeredEntrance(
                    index: 3,
                    child:
                        _buildTopicMasteryCard(sortedTopics, stats.totalSolved),
                  ),
                  const SizedBox(height: AppSpacing.xl32),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMilestonesCard(int bestStreak) {
    final milestones = StreakFleetTier.insightsMilestones;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Streak Milestones',
            style: AppTypography.headingSmall.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md12),
          ...milestones.map((tier) {
            final isUnlocked = bestStreak >= tier.requiredStreak;
            final current = bestStreak.clamp(0, tier.requiredStreak);
            final progress = (current / tier.requiredStreak).clamp(0.0, 1.0);

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.darkSurfaceHigh,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isUnlocked
                            ? AppColors.primary
                            : AppColors.darkBorderSubtle,
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      tier.icon,
                      size: 20,
                      color: isUnlocked
                          ? AppColors.primary
                          : AppColors.darkTextTertiary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${tier.requiredStreak}d · ${tier.title}',
                                style: AppTypography.labelMedium.copyWith(
                                  color: isUnlocked
                                      ? AppColors.darkTextPrimary
                                      : AppColors.darkTextSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm8),
                            Text(
                              isUnlocked
                                  ? 'Unlocked'
                                  : '$current / ${tier.requiredStreak} days',
                              style: AppTypography.codeSmall.copyWith(
                                color: isUnlocked
                                    ? AppColors.primary
                                    : AppColors.darkTextSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        if (!isUnlocked) ...[
                          const SizedBox(height: 5),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: AppColors.darkSurfaceHigh,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                            borderRadius: AppRadii.pillRadius,
                            minHeight: 5,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildWeeklyTrendCard(List<ActivityEntry> dynamicActivities) {
    // Group into last 6 weeks
    final now = DateTime.now();
    final weekCounts = List.filled(6, 0);

    for (final act in dynamicActivities) {
      final date = act.completionDate;
      final diffDays = now.difference(date).inDays;
      if (diffDays >= 0 && diffDays < 42) {
        final weekIdx = 5 - (diffDays ~/ 7);
        if (weekIdx >= 0 && weekIdx < 6) {
          weekCounts[weekIdx]++;
        }
      }
    }

    final maxCount = weekCounts.reduce((a, b) => a > b ? a : b);
    // Issue 6 fix: compute clean, even ticks (e.g. 0, 2, 4, 6, 8, 10)
    final double cleanMaxY;
    final double cleanInterval;
    if (maxCount <= 6) {
      cleanMaxY = 6.0;
      cleanInterval = 2.0; // Ticks: 0, 2, 4, 6
    } else if (maxCount <= 10) {
      cleanMaxY = 10.0;
      cleanInterval = 2.0; // Ticks: 0, 2, 4, 6, 8, 10
    } else if (maxCount <= 20) {
      cleanMaxY = ((maxCount + 4) ~/ 5 * 5).toDouble();
      cleanInterval = 5.0; // Ticks: 0, 5, 10, 15...
    } else {
      final step = ((maxCount / 4) / 5).ceil() * 5;
      cleanMaxY = (step * 4).toDouble();
      cleanInterval = step.toDouble();
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Volume (Last 6 Weeks)',
            style: AppTypography.headingSmall.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.lg24),
          SizedBox(
            height: 150,
            child: BarChart(
              BarChartData(
                maxY: cleanMaxY,
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: cleanInterval,
                      getTitlesWidget: (val, _) => Text(
                        val.toInt().toString(),
                        style: AppTypography.codeSmall.copyWith(
                          color: AppColors.darkTextTertiary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, _) {
                        final labels = [
                          'W-5',
                          'W-4',
                          'W-3',
                          'W-2',
                          'W-1',
                          'Now'
                        ];
                        final idx = val.toInt();
                        if (idx >= 0 && idx < labels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              labels[idx],
                              style: AppTypography.codeSmall.copyWith(
                                color: idx == 5
                                    ? AppColors.primary
                                    : AppColors.darkTextTertiary,
                                fontSize: 10,
                                fontWeight: idx == 5
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.darkBorderSubtle,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(6, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: weekCounts[i].toDouble(),
                        color: i == 5 ? AppColors.primary : AppColors.success,
                        width: 14,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformCard(Map<String, int> platformCounts, int total) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Platform Distribution',
            style: AppTypography.headingSmall.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md16),
          ...platformCounts.entries.map((e) {
            final platform = CodingPlatform.fromString(e.key);
            final percent = total > 0 ? (e.value / total) : 0.0;

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        platform.displayName,
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      Text(
                        '${e.value} (${(percent * 100).toStringAsFixed(0)}%)',
                        style: AppTypography.codeSmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: percent,
                    backgroundColor: AppColors.darkSurfaceHigh,
                    valueColor: AlwaysStoppedAnimation<Color>(platform.color),
                    borderRadius: AppRadii.pillRadius,
                    minHeight: 6,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTopicMasteryCard(
      List<MapEntry<String, int>> sortedTopics, int total) {
    final maxTopicCount =
        sortedTopics.isNotEmpty ? sortedTopics.first.value : 0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Practice Topics',
            style: AppTypography.headingSmall.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md16),
          ...sortedTopics.take(6).map((e) {
            final percent = maxTopicCount > 0 ? (e.value / maxTopicCount) : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        e.key,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      Text(
                        '${e.value} solved',
                        style: AppTypography.codeSmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: percent,
                    backgroundColor: AppColors.darkSurfaceHigh,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    borderRadius: AppRadii.pillRadius,
                    minHeight: 6,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
