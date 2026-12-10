import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/constants/platforms.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/error_view.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:codeorbit/core/widgets/staggered_entrance.dart';
import 'package:codeorbit/features/activity/presentation/add_problem_chooser.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';

class TopicWeaknessSummary {
  const TopicWeaknessSummary({
    required this.topic,
    required this.count,
    required this.lastSolveDate,
  });

  final String topic;
  final int count;
  final DateTime lastSolveDate;
}

class InsightsCoachSummary {
  const InsightsCoachSummary({
    required this.thisWeekCount,
    required this.lastWeekCount,
    required this.weakestTopics,
    required this.suggestedNext,
  });

  factory InsightsCoachSummary.fromActivities(
    List<ActivityEntry> activities, {
    DateTime? now,
  }) {
    final refNow = (now ?? DateTime.now()).toLocal();
    final today = DateTime(refNow.year, refNow.month, refNow.day);
    final thisMonday = today.subtract(Duration(days: refNow.weekday - 1));
    final nextMonday = thisMonday.add(const Duration(days: 7));
    final lastMonday = thisMonday.subtract(const Duration(days: 7));

    var thisWeek = 0;
    var lastWeek = 0;
    final topicCounts = <String, int>{};
    final topicLastSolve = <String, DateTime>{};

    for (final act in activities) {
      final local = act.completionDate.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      if (!day.isBefore(thisMonday) && day.isBefore(nextMonday)) {
        thisWeek++;
      } else if (!day.isBefore(lastMonday) && day.isBefore(thisMonday)) {
        lastWeek++;
      }

      final topic = act.topic.trim();
      if (topic.isEmpty) continue;
      topicCounts[topic] = (topicCounts[topic] ?? 0) + 1;
      final prevLast = topicLastSolve[topic];
      if (prevLast == null || local.isAfter(prevLast)) {
        topicLastSolve[topic] = local;
      }
    }

    final weakest = topicCounts.entries.map((e) {
      return TopicWeaknessSummary(
        topic: e.key,
        count: e.value,
        lastSolveDate: topicLastSolve[e.key]!,
      );
    }).toList()
      ..sort((a, b) {
        final countCmp = a.count.compareTo(b.count);
        if (countCmp != 0) return countCmp;
        return a.lastSolveDate.compareTo(b.lastSolveDate);
      });

    final topWeakest = weakest.take(3).toList();
    final suggestion = topWeakest.isEmpty
        ? 'Log your next problem to get personalized topic suggestions.'
        : 'Practice 1 ${topWeakest.first.topic} problem next (${topWeakest.first.count} solved, last ${DateFormatter.relativeDate(topWeakest.first.lastSolveDate)}).';

    return InsightsCoachSummary(
      thisWeekCount: thisWeek,
      lastWeekCount: lastWeek,
      weakestTopics: topWeakest,
      suggestedNext: suggestion,
    );
  }

  final int thisWeekCount;
  final int lastWeekCount;
  final List<TopicWeaknessSummary> weakestTopics;
  final String suggestedNext;

  int get weekDelta => thisWeekCount - lastWeekCount;
}

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesAsync = ref.watch(allActivitiesStreamProvider);
    final stats = ref.watch(allStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ResponsiveContainer(
          child: OrbitPullRefreshView(
            showIdleHint: false,
            refreshingLabel: 'Refreshing insights…',
            onRefresh: () async {
              ref.invalidate(allActivitiesStreamProvider);
              await Future<void>.delayed(const Duration(milliseconds: 250));
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Figma Insights Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg20,
                    12,
                    AppSpacing.lg20,
                    8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.navInsights,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 32,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.95,
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Trends across your recent solves',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppColors.darkTextTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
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
                          onAction: () => showAddProblemOptionsSheet(context),
                        );
                      }

                      // Derived from the shared single-query stats provider
                      final sortedTopics = stats.topicCounts.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value));
                      final coachSummary =
                          InsightsCoachSummary.fromActivities(activities);

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg20,
                          8,
                          AppSpacing.lg20,
                          28,
                        ),
                        children: [
                          // 1. Weekly Activity + Solve Volume
                          const Text(
                            'Weekly activity',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.55,
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          StaggeredEntrance(
                            index: 0,
                            child: _buildWeeklyActivityAndTrendCard(
                              coachSummary,
                              activities,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 2. Practice Focus (Suggested next + Weakest topics)
                          const Text(
                            'Practice focus',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.55,
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          StaggeredEntrance(
                            index: 1,
                            child: _buildWeakestAndSuggestedCard(coachSummary),
                          ),
                          const SizedBox(height: 20),

                          // 3. Streak Milestones Row
                          StaggeredEntrance(
                            index: 2,
                            child: _buildMilestonesCard(stats.bestStreak),
                          ),
                          const SizedBox(height: 18),

                          // 4. Platform Distribution (hidden when <= 1 platform)
                          if (stats.platformCounts.length > 1) ...[
                            StaggeredEntrance(
                              index: 3,
                              child: _buildPlatformCard(
                                stats.platformCounts,
                                stats.totalSolved,
                              ),
                            ),
                            const SizedBox(height: 18),
                          ],

                          // 5. Top Practice Topics (relative scaling)
                          StaggeredEntrance(
                            index: 4,
                            child: _buildTopicMasteryCard(
                              sortedTopics,
                              stats.totalSolved,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMilestonesCard(int bestStreak) {
    final milestones = StreakFleetTier.insightsMilestones;
    final unlockedCount =
        milestones.where((t) => bestStreak >= t.requiredStreak).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Streak Milestones',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.goldPillBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.goldBorder),
                ),
                child: Text(
                  '$unlockedCount of ${milestones.length} unlocked',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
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

  Widget _buildWeeklyActivityAndTrendCard(
    InsightsCoachSummary summary,
    List<ActivityEntry> dynamicActivities,
  ) {
    final delta = summary.weekDelta;
    final deltaText = delta > 0
        ? '+$delta vs last week'
        : delta < 0
            ? '$delta vs last week'
            : 'Same as last week';
    final deltaBg = delta > 0
        ? const Color(0xFF20342D)
        : delta < 0
            ? const Color(0xFF30281C)
            : const Color(0xFF22262A);
    final deltaFg = delta > 0
        ? const Color(0xFF80DDAD)
        : delta < 0
            ? const Color(0xFFF5C381)
            : AppColors.darkTextSecondary;

    final now = DateTime.now();
    final weekCounts = List.filled(6, 0);
    for (final act in dynamicActivities) {
      final diffDays = now.difference(act.completionDate).inDays;
      if (diffDays >= 0 && diffDays < 42) {
        final weekIdx = 5 - (diffDays ~/ 7);
        if (weekIdx >= 0 && weekIdx < 6) {
          weekCounts[weekIdx]++;
        }
      }
    }

    final maxCount = weekCounts.reduce((a, b) => a > b ? a : b);
    final double cleanMaxY;
    final double cleanInterval;
    if (maxCount <= 6) {
      cleanMaxY = 6.0;
      cleanInterval = 2.0;
    } else if (maxCount <= 10) {
      cleanMaxY = 10.0;
      cleanInterval = 2.0;
    } else if (maxCount <= 20) {
      cleanMaxY = ((maxCount + 4) ~/ 5 * 5).toDouble();
      cleanInterval = 5.0;
    } else {
      final step = ((maxCount / 4) / 5).ceil() * 5;
      cleanMaxY = (step * 4).toDouble();
      cleanInterval = step.toDouble();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'This week vs last week',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: deltaBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  deltaText,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: deltaFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A271B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF403820)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${summary.thisWeekCount}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'This week',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: Color(0xFFC2AF78),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF22262A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.darkBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${summary.lastWeekCount}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkTextPrimary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Last week',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.darkBorderSubtle, height: 1),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Solve volume',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ),
              Text(
                'Last 6 weeks',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: AppColors.darkTextTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 8),
            decoration: BoxDecoration(
              color: const Color(0xFF15181C),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.darkBorderSubtle),
            ),
            child: SizedBox(
              height: 145,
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
                        reservedSize: 24,
                        interval: cleanInterval,
                        getTitlesWidget: (val, _) => Text(
                          val.toInt().toString(),
                          style: AppTypography.codeSmall.copyWith(
                            color: AppColors.darkTextTertiary,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, _) {
                          const labels = [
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
                                  fontWeight: idx == 5
                                      ? FontWeight.w700
                                      : FontWeight.w500,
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
                    getDrawingHorizontalLine: (_) => const FlLine(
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
                          color: i == 5
                              ? AppColors.primary
                              : const Color(0xFF73C9AE),
                          width: 16,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: cleanMaxY,
                            color: i == 5
                                ? const Color(0xFF242217)
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeakestAndSuggestedCard(InsightsCoachSummary summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Suggested Next Warm Gold Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF29261B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF403820)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Suggested next',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                summary.suggestedNext,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: AppColors.darkTextPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Weakest Topics Table
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Weakest topics',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkTextPrimary,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < summary.weakestTopics.length; i++) ...[
                if (i > 0)
                  const Divider(height: 16, color: AppColors.darkBorderSubtle),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        summary.weakestTopics[i].topic,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.darkTextPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${summary.weakestTopics[i].count} solved · ${DateFormatter.relativeDate(summary.weakestTopics[i].lastSolveDate)}',
                      style: AppTypography.codeSmall.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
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
