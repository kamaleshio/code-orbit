import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/constants/platforms.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/error_view.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:codeorbit/core/widgets/staggered_entrance.dart';
import 'package:codeorbit/features/activity/presentation/add_problem_chooser.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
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

class InsightsAnalytics {
  const InsightsAnalytics._();

  static DateTime _toCalendarDay(
    DateTime raw, {
    Duration? timezoneOffsetOverride,
  }) {
    final shifted = timezoneOffsetOverride != null
        ? raw.toUtc().add(timezoneOffsetOverride)
        : (raw.isUtc ? raw.toLocal() : raw);
    return DateTime.utc(shifted.year, shifted.month, shifted.day);
  }

  /// Computes 6 Monday-to-Sunday calendar week buckets (`[W-5 .. Now]`)
  /// using DST-safe UTC calendar-day boundaries.
  static List<int> computeWeeklyBuckets(
    List<ActivityEntry> activities, {
    DateTime? now,
    Duration? timezoneOffsetOverride,
  }) {
    final ref = _toCalendarDay(
      now ?? DateTime.now(),
      timezoneOffsetOverride: timezoneOffsetOverride,
    );
    final thisMonday = ref.subtract(Duration(days: ref.weekday - 1));
    final buckets = List.filled(6, 0);

    for (final act in activities) {
      final dt = StreakCalculator.effectiveSolveDate(
        solvedAt: act.solvedAt,
        completionDate: act.completionDate,
      );
      if (dt == null) continue;
      final solveDay = _toCalendarDay(
        dt,
        timezoneOffsetOverride: timezoneOffsetOverride,
      );
      final diffDaysFromMonday = solveDay.difference(thisMonday).inDays;
      if (diffDaysFromMonday >= 0 && diffDaysFromMonday < 7) {
        buckets[5]++;
      } else if (diffDaysFromMonday < 0) {
        final weeksAgo = ((-diffDaysFromMonday) - 1) ~/ 7 + 1;
        final idx = 5 - weeksAgo;
        if (idx >= 0 && idx < 5) {
          buckets[idx]++;
        }
      }
    }
    return buckets;
  }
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
    Duration? timezoneOffsetOverride,
  }) {
    final today = InsightsAnalytics._toCalendarDay(
      now ?? DateTime.now(),
      timezoneOffsetOverride: timezoneOffsetOverride,
    );
    final thisMonday = today.subtract(Duration(days: today.weekday - 1));
    final nextMonday = thisMonday.add(const Duration(days: 7));
    final lastMonday = thisMonday.subtract(const Duration(days: 7));

    var thisWeek = 0;
    var lastWeek = 0;
    final topicCounts = <String, int>{};
    final topicLastSolve = <String, DateTime>{};

    for (final act in activities) {
      final dt = StreakCalculator.effectiveSolveDate(
        solvedAt: act.solvedAt,
        completionDate: act.completionDate,
      );
      if (dt != null) {
        final day = InsightsAnalytics._toCalendarDay(
          dt,
          timezoneOffsetOverride: timezoneOffsetOverride,
        );
        if (!day.isBefore(thisMonday) && day.isBefore(nextMonday)) {
          thisWeek++;
        } else if (!day.isBefore(lastMonday) && day.isBefore(thisMonday)) {
          lastWeek++;
        }
      }

      final topic = act.topic.trim();
      if (topic.isEmpty) continue;
      topicCounts[topic] = (topicCounts[topic] ?? 0) + 1;
      final prevLast = topicLastSolve[topic];
      final compareDt = dt ?? act.completionDate.toLocal();
      if (prevLast == null || compareDt.isAfter(prevLast)) {
        topicLastSolve[topic] = compareDt;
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
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Figma Insights Header (46:1798)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg20,
                  20,
                  AppSpacing.lg20,
                  6,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.navInsights ?? AppStrings.navInsights,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 31,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.8,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n?.insightsSubtitle ??
                          'Track your practice and see what to work on next.',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFFA3A7AB),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: OrbitPullRefreshView(
                  onRefresh: () async {
                    final res = await ref
                        .read(syncCoordinatorProvider)
                        .refreshAllAndCheckStatus();
                    if (!context.mounted) return;
                    if (!res.success) {
                      AppSnackbar.showError(
                        context,
                        res.errorMessage ??
                            (l10n?.refreshFailedRetry ??
                                'Sync failed. Please check your connection and retry.'),
                        actionLabel: l10n?.retryAction ?? 'Retry',
                        onAction: () => ref
                            .read(syncCoordinatorProvider)
                            .refreshAllAndCheckStatus(),
                      );
                    }
                  },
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
                        return LayoutBuilder(
                          builder: (context, constraints) =>
                              SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: EmptyState(
                                title: 'No Practice Stats Yet',
                                message:
                                    'Solve problems to unlock topic mastery, platform breakdown, and streak milestones.',
                                actionLabel: AppStrings.logProblem,
                                actionIcon: Icons.add_rounded,
                                onAction: () =>
                                    showAddProblemOptionsSheet(context),
                              ),
                            ),
                          ),
                        );
                      }

                      final sortedTopics = stats.topicCounts.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value));
                      final coachSummary =
                          InsightsCoachSummary.fromActivities(activities);
                      final knownDates = <DateTime>[
                        for (final act in activities)
                          if (StreakCalculator.effectiveSolveDate(
                                solvedAt: act.solvedAt,
                                completionDate: act.completionDate,
                              ) !=
                              null)
                            StreakCalculator.effectiveSolveDate(
                              solvedAt: act.solvedAt,
                              completionDate: act.completionDate,
                            )!,
                      ];
                      final streakHistory =
                          StreakCalculator.historicalSummary(dates: knownDates);

                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg20,
                          4,
                          AppSpacing.lg20,
                          28,
                        ),
                        children: [
                          // 1. Coding Streak Summary (Current, Longest, Active Days + History)
                          StaggeredEntrance(
                            index: 0,
                            child: _buildCodingStreakSummaryCard(
                              stats: stats,
                              history: streakHistory,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // 2. Combined Weekly Activity + Solve Volume card
                          StaggeredEntrance(
                            index: 1,
                            child: _buildWeeklyActivityAndTrendCard(
                              l10n,
                              coachSummary,
                              activities,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 2. Practice Focus (Suggested next + Weakest topics)
                          Text(
                            l10n?.practiceFocus ?? 'Practice focus',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: ['NotoSansTamil'],
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          StaggeredEntrance(
                            index: 1,
                            child: _buildWeakestAndSuggestedCard(
                              l10n,
                              coachSummary,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 3. Streak Milestones
                          StaggeredEntrance(
                            index: 2,
                            child: _buildMilestonesCard(l10n, stats.bestStreak),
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCodingStreakSummaryCard({
    required StreakStats stats,
    required ({
      DateTime? longestStart,
      DateTime? longestEnd,
      DateTime? lastActive,
    }) history,
  }) {
    final currentUnit = stats.currentStreak == 1 ? 'Day' : 'Days';
    final longestUnit = stats.bestStreak == 1 ? 'Day' : 'Days';
    final activeUnit = stats.totalActiveDays == 1 ? 'Day' : 'Days';

    String? historyCaption;
    if (history.longestStart != null &&
        history.longestEnd != null &&
        stats.bestStreak > 0) {
      final startLocal = DateTime(
        history.longestStart!.year,
        history.longestStart!.month,
        history.longestStart!.day,
      );
      final endLocal = DateTime(
        history.longestEnd!.year,
        history.longestEnd!.month,
        history.longestEnd!.day,
      );
      final startText = DateFormatter.formatShort(startLocal);
      final endText = DateFormatter.formatShort(endLocal);
      final range = startText == endText ? startText : '$startText - $endText';
      final lastLocal = history.lastActive != null
          ? DateTime(
              history.lastActive!.year,
              history.lastActive!.month,
              history.lastActive!.day,
            )
          : null;
      final lastText = lastLocal != null
          ? ' · Last active ${DateFormatter.formatShort(lastLocal)}'
          : '';
      historyCaption = 'Best run: $range$lastText';
    }

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF191C22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2C3033)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.goldPillBg,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  size: 17,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Coding streak',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ),
              if (stats.solvedToday)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF20342D),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Solved today',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF80DDAD),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StreakMetricTile(
                  value: '${stats.currentStreak}',
                  unit: currentUnit,
                  label: 'Current',
                  valueColor: AppColors.primary,
                  highlight: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StreakMetricTile(
                  value: '${stats.bestStreak}',
                  unit: longestUnit,
                  label: 'Longest',
                  valueColor: AppColors.darkTextPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StreakMetricTile(
                  value: '${stats.totalActiveDays}',
                  unit: activeUnit,
                  label: 'Active days',
                  valueColor: AppColors.easy,
                ),
              ),
            ],
          ),
          if (historyCaption != null) ...[
            const SizedBox(height: 10),
            Text(
              historyCaption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                color: AppColors.darkTextTertiary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMilestonesCard(AppLocalizations? l10n, int bestStreak) {
    final milestones = StreakFleetTier.insightsMilestones;
    final unlockedCount =
        milestones.where((t) => bestStreak >= t.requiredStreak).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n?.streakMilestones ?? 'Streak milestones',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ),
              Text(
                '$unlockedCount of ${milestones.length} unlocked',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: ['NotoSansTamil'],
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFA3A7AB),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF191C22),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF2C3033)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < milestones.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: Color(0xFF2C3033)),
                Builder(
                  builder: (context) {
                    final tier = milestones[i];
                    final isUnlocked = bestStreak >= tier.requiredStreak;
                    final current = bestStreak.clamp(0, tier.requiredStreak);
                    final progress =
                        (current / tier.requiredStreak).clamp(0.0, 1.0);

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 40,
                            height: 30,
                            decoration: BoxDecoration(
                              color: isUnlocked
                                  ? const Color(0xFF322B19)
                                  : const Color(0xFF22262E),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isUnlocked
                                    ? const Color(0xFF5A4C24)
                                    : const Color(0xFF2C3033),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${tier.requiredStreak}d',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isUnlocked
                                    ? AppColors.primary
                                    : AppColors.darkTextSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tier.title,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isUnlocked
                                        ? AppColors.darkTextPrimary
                                        : AppColors.darkTextSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (!isUnlocked) ...[
                                  const SizedBox(height: 5),
                                  LinearProgressIndicator(
                                    value: progress,
                                    backgroundColor: AppColors.darkSurfaceHigh,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      AppColors.primary,
                                    ),
                                    borderRadius: AppRadii.pillRadius,
                                    minHeight: 5,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isUnlocked)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(
                                  FigmaAssets.unlockedTick,
                                  width: 12,
                                  height: 12,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l10n?.unlockedStatus ?? 'Unlocked',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: ['NotoSansTamil'],
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            )
                          else
                            Text(
                              '$current / ${tier.requiredStreak} days',
                              style: AppTypography.codeSmall.copyWith(
                                color: AppColors.darkTextSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyActivityAndTrendCard(
    AppLocalizations? l10n,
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

    final weekCounts =
        InsightsAnalytics.computeWeeklyBuckets(dynamicActivities);

    final maxCount = weekCounts.reduce((a, b) => a > b ? a : b);
    final double cleanMaxY;
    final double cleanInterval;
    if (maxCount <= 2) {
      cleanMaxY = 2.0;
      cleanInterval = 1.0;
    } else if (maxCount <= 6) {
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
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF191C22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2C3033)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n?.weeklyActivity ?? 'Weekly activity',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: deltaBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  deltaText,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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
                          fontSize: 28,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n?.thisWeek ?? 'This week',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: ['NotoSansTamil'],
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
                    border: Border.all(color: const Color(0xFF2C3033)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${summary.lastWeekCount}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 28,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkTextPrimary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n?.lastWeek ?? 'Last week',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: ['NotoSansTamil'],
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
          const SizedBox(height: 14),
          const Divider(color: Color(0xFF2C3033), height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n?.solveVolume ?? 'Solve volume',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ),
              Text(
                l10n?.lastSixWeeks ?? 'Last 6 weeks',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: ['NotoSansTamil'],
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF8E9399),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 132,
            child: BarChart(
              BarChartData(
                maxY: cleanMaxY,
                minY: 0,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final actual = weekCounts[group.x];
                      return BarTooltipItem(
                        '$actual',
                        const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkTextPrimary,
                        ),
                      );
                    },
                  ),
                ),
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
                      reservedSize: 22,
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
                    color: Color(0xFF2C3033),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(6, (i) {
                  final count = weekCounts[i];
                  final isZero = count == 0;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: count.toDouble(),
                        color: isZero
                            ? Colors.transparent
                            : (i == 5
                                ? AppColors.primary
                                : const Color(0xFF73C9AE)),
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
        ],
      ),
    );
  }

  Widget _buildWeakestAndSuggestedCard(
    AppLocalizations? l10n,
    InsightsCoachSummary summary,
  ) {
    final topWeakest = summary.weakestTopics;
    final headlineText = topWeakest.isEmpty
        ? summary.suggestedNext
        : 'Practice 1 ${topWeakest.first.topic} problem next';
    final metaText = topWeakest.isEmpty
        ? null
        : '${topWeakest.first.count} solved · Last ${DateFormatter.relativeDate(topWeakest.first.lastSolveDate)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Suggested Next Warm Gold Banner with Figma Focus Target tile
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFF29261B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF403820)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: const Color(0xFF3B331E),
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  FigmaAssets.focusTarget,
                  width: 19,
                  height: 19,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.suggestedNext ?? 'Suggested next',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      headlineText,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    if (metaText != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        metaText,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: Color(0xFFC5C0AE),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Weakest Topics Table
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF191C22),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF2C3033)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n?.weakestTopics ?? 'Weakest topics',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                  Text(
                    l10n?.lastSolvedHeader ?? 'Last solved',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: ['NotoSansTamil'],
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFA3A7AB),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < summary.weakestTopics.length; i++) ...[
                if (i > 0) const Divider(height: 18, color: Color(0xFF2C3033)),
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
                      style: const TextStyle(
                        fontFamily: 'IBMPlexMono',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF8E9399),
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
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF191C22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2C3033)),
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
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF191C22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2C3033)),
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

class _StreakMetricTile extends StatelessWidget {
  const _StreakMetricTile({
    required this.value,
    required this.unit,
    required this.label,
    required this.valueColor,
    this.highlight = false,
  });

  final String value;
  final String unit;
  final String label;
  final Color valueColor;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFF2A271B) : const Color(0xFF22262E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? const Color(0xFF403820) : const Color(0xFF2C3033),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFFA3A7AB),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 22,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    color: valueColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: highlight
                        ? const Color(0xFFC8B87E)
                        : AppColors.darkTextTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
