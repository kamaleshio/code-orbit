import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/error_view.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/platform_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:codeorbit/core/widgets/staggered_entrance.dart';
import 'package:codeorbit/core/widgets/thinking_orb.dart';
import 'package:codeorbit/features/activity/presentation/add_problem_chooser.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/count_up_text.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/difficulty_breakdown_card.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/heatmap_12_weeks.dart';
import 'package:codeorbit/features/history/presentation/widgets/activity_list_tile.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_sync_summary.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_envelope.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_export_import_dialog.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_login_webview.dart';
import 'package:codeorbit/features/integrations/presentation/missing_code_dialog.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';
import 'package:codeorbit/features/settings/presentation/controllers/settings_controller.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/main.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({
    super.key,
  });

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
      ref.invalidate(connectedAccountsStreamProvider);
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
      if (MotionPolicy.of(context, ref).allowParticles) {
        _confettiController.play();
      }
    }
  }

  Future<void> _handleSyncAll() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    try {
      final res =
          await ref.read(syncCoordinatorProvider).refreshAllAndCheckStatus();
      if (!mounted) return;
      if (!res.success) {
        final l10n = AppLocalizations.of(context);
        AppSnackbar.showError(
          context,
          res.errorMessage ??
              (l10n?.refreshFailedRetry ??
                  'Could not complete sync. Please retry.'),
          actionLabel: res.error?.actionLabel ?? l10n?.retryAction ?? 'Retry',
          onAction: _handleSyncAll,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Future<void> _handlePushToGitHub(BuildContext context) async {
    if (_isPushing) return;
    final repoSettings =
        await ref.read(databaseProvider).repoSettingsDao.getSettings();
    final store = ref.read(secureStoreProvider);
    String? token;
    try {
      token = await store.getGitHubToken();
    } on SecureStorageCorruptionException {
      if (!context.mounted) return;
      AppSnackbar.showError(
        context,
        'Stored GitHub credentials could not be verified. Please reconnect GitHub.',
      );
      await ref
          .read(gitHubReconnectRequiredProvider.notifier)
          .setRequired(required: true);
      if (!context.mounted) return;
      await context.push('/settings/github-repo');
      return;
    }
    final reconnectRequired = ref.read(gitHubReconnectRequiredProvider);
    if (!context.mounted) return;
    if (token == null ||
        token.isEmpty ||
        reconnectRequired ||
        repoSettings.repoOwner.isEmpty ||
        repoSettings.repoName.isEmpty) {
      await context.push('/settings/github-repo');
      return;
    }

    setState(() => _isPushing = true);
    try {
      final pipeline = ref.read(githubSyncPipelineProvider);
      AppSnackbar.showInfo(context, 'Pushing pending solutions to GitHub...');
      final result =
          await pipeline.pushAllPending().timeout(const Duration(seconds: 45));
      ref.invalidate(gitHubLastPushSummaryProvider);
      if (!context.mounted) return;
      if (result.failed == 0 && result.pushed > 0) {
        AppSnackbar.showSuccess(
          context,
          'Pushed ${result.pushed} problem(s) to GitHub (${result.skipped} already synced).',
        );
      } else if (result.failed == 0) {
        AppSnackbar.showInfo(
          context,
          result.skipped > 0
              ? 'All ${result.skipped} solution(s) already up to date.'
              : 'No pending solutions to push.',
        );
      } else {
        final joined = result.errors.join(' ');
        if (joined.contains('Sign in again')) {
          await ref
              .read(gitHubReconnectRequiredProvider.notifier)
              .setRequired(required: true);
          ref.invalidate(gitHubUserFutureProvider);
          if (!context.mounted) return;
          AppSnackbar.showError(
            context,
            'GitHub session expired. Please reconnect GitHub.',
            actionLabel: 'Reconnect',
            onAction: () => context.push('/settings/github-repo'),
          );
        } else {
          AppSnackbar.showError(
            context,
            'Pushed ${result.pushed}, ${result.failed} failed: ${result.errors.isNotEmpty ? result.errors.first : 'Check your connection and try again.'}',
            actionLabel: 'Retry',
            onAction: () => _handlePushToGitHub(context),
          );
        }
      }
    } on TimeoutException {
      if (context.mounted) {
        AppSnackbar.showError(
          context,
          'Request timed out after 15 seconds. Please try again.',
          actionLabel: 'Retry',
          onAction: () => _handlePushToGitHub(context),
        );
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.showError(
          context,
          GitHubErrorMapper.toFriendlyMessage(e),
          actionLabel: 'Retry',
          onAction: () => _handlePushToGitHub(context),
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
                DashboardHeader(
                  currentStreak: stats.currentStreak,
                  onTapStreak: () => context.go('/insights'),
                  singularityActive: hasSingularity,
                  reduceMotion: userProfile.reduceMotion,
                ),

                // Main Content
                Expanded(
                  child: activitiesAsync.when(
                    loading: () => const DashboardFullSkeleton(),
                    error: (_, __) => ErrorView(
                      title: 'Could not load your activity data',
                      message:
                          'Unable to read your local solves right now. Please try again.',
                      onRetry: () =>
                          ref.invalidate(allActivitiesStreamProvider),
                    ),
                    data: (activities) {
                      final weeklyGoal = ref.watch(weeklyGoalProvider);
                      final currentFilter = ref.watch(platformFilterProvider);
                      final importPrefs =
                          ref.watch(leetCodeImportPreferencesProvider);
                      final bgImport = ref.watch(backgroundImportProvider);
                      final lastSyncedAt = ref.watch(lastSyncedAtProvider);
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
                      final summary = LeetCodeSyncSummary.fromDatabaseRows(
                        activities: activities,
                        account: leetCodeAccount,
                        publicCapDetected: ref
                            .watch(leetCodePublicClientProvider)
                            .lastPublicCapDetected,
                      );
                      final leetCodeSyncedCount = summary.importedUniqueCount;
                      final platformLcTotal = summary.detectedTotal;
                      final hasAnyFullImport = importPrefs
                          .hasFullImport(leetCodeAccount?.username ?? '');
                      final isSessionExpired =
                          leetCodeAccount?.lastErrorCode == 'SESSION_EXPIRED';
                      final showReconcileBanner = leetCodeAccount != null &&
                          !isSessionExpired &&
                          platformLcTotal != null &&
                          !hasAnyFullImport &&
                          importPrefs.shouldShowPartialBanner(
                            username: leetCodeAccount.username,
                            importedCount: leetCodeSyncedCount,
                            totalSolved: platformLcTotal,
                          );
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

                      final l10n = AppLocalizations.of(context);
                      return OrbitPullRefreshView(
                        onRefresh: _handleSyncAll,
                        isRefreshing: _isSyncing,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg20,
                            8,
                            AppSpacing.lg20,
                            36,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 1. Two-line Figma Greeting + Equipped Title
                              _buildGreetingHeader(
                                _localizedGreeting(l10n, userProfile),
                              ),
                              Builder(
                                builder: (context) {
                                  final equipped = RewardsCatalog.titleById(
                                    rewards.equippedTitleId,
                                  );
                                  if (equipped == null) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: GestureDetector(
                                      onTap: () => context.go('/collection'),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF2B281A),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: const Color(0xFF534727),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              equipped.icon,
                                              size: 13,
                                              color: AppColors.primary,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              equipped.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              if (lastSyncedAt != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  l10n?.lastSyncedAgo(
                                        _formatRelativeSync(lastSyncedAt),
                                      ) ??
                                      'Last synced ${_formatRelativeSync(lastSyncedAt)}',
                                  style: AppTypography.codeSmall.copyWith(
                                    fontSize: 11,
                                    color: AppColors.darkTextTertiary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),

                              // Background Full-History Import Progress
                              if (bgImport.isRunning ||
                                  bgImport.error != null) ...[
                                _buildBackgroundImportCard(
                                  context,
                                  bgImport,
                                  leetCodeUsername: leetCodeAccount?.username,
                                  l10n: l10n,
                                ),
                                const SizedBox(height: 16),
                              ],

                              if (isSessionExpired) ...[
                                _buildExpiredSessionCard(context, l10n: l10n),
                                const SizedBox(height: 16),
                              ],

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
                                  username: leetCodeAccount.username,
                                  summary: summary,
                                  l10n: l10n,
                                ),
                                const SizedBox(height: 16),
                              ],

                              // 2. Full-width Figma "+ Log a solve" CTA Button (no FAB)
                              AppButton(
                                text: AppLocalizations.of(context)?.logASolve ??
                                    'Log a solve',
                                customIcon: SvgPicture.asset(
                                  FigmaAssets.addSolve,
                                  width: 18,
                                  height: 18,
                                ),
                                backgroundColor: AppColors.primary,
                                foregroundColor: const Color(0xFF19170E),
                                borderRadius: BorderRadius.circular(12),
                                textStyle: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: ['NotoSansTamil'],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                                onPressed: () =>
                                    showAddProblemOptionsSheet(context),
                              ),
                              const SizedBox(height: 19),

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
                                          borderRadius:
                                              BorderRadius.circular(14),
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
                                          borderRadius:
                                              BorderRadius.circular(14),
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
                                                size: 17,
                                                isRefreshing: true,
                                              )
                                            : SvgPicture.asset(
                                                FigmaAssets.syncIcon,
                                                width: 17,
                                                height: 17,
                                              ),
                                        label: _syncButtonLabel(
                                          currentFilter,
                                          l10n,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _buildActionSurfaceButton(
                                        onTap: () =>
                                            _handlePushToGitHub(context),
                                        icon: _isPushing
                                            ? const OrbitPullRefreshOrb(
                                                size: 17,
                                                isRefreshing: true,
                                              )
                                            : SvgPicture.asset(
                                                FigmaAssets.uploadIcon,
                                                width: 17,
                                                height: 17,
                                              ),
                                        label: pendingPushCount > 0
                                            ? 'Push ($pendingPushCount)'
                                            : (l10n?.pushToGitHub ??
                                                'Push to GitHub'),
                                      ),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                // 3. "Your progress" Section
                                Text(
                                  l10n?.yourProgress ?? 'Your progress',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: ['NotoSansTamil'],
                                    fontSize: 19,
                                    height: 24 / 19,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.55,
                                    color: AppColors.darkTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Platform Filter Chips Bar
                                _buildPlatformFilterChips(
                                  currentFilter,
                                  allPlatformCounts: allPlatformCounts,
                                  l10n: l10n,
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
                                                size: 17,
                                                isRefreshing: true,
                                              )
                                            : SvgPicture.asset(
                                                FigmaAssets.syncIcon,
                                                width: 17,
                                                height: 17,
                                              ),
                                        label: _syncButtonLabel(
                                          currentFilter,
                                          l10n,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _buildActionSurfaceButton(
                                        onTap: () =>
                                            _handlePushToGitHub(context),
                                        icon: _isPushing
                                            ? const OrbitPullRefreshOrb(
                                                size: 17,
                                                isRefreshing: true,
                                              )
                                            : SvgPicture.asset(
                                                FigmaAssets.uploadIcon,
                                                width: 17,
                                                height: 17,
                                              ),
                                        label: pendingPushCount > 0
                                            ? 'Push ($pendingPushCount)'
                                            : (l10n?.pushToGitHub ??
                                                'Push to GitHub'),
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
                                    l10n: l10n,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // 5. Quick Stats Cards Row
                                StaggeredEntrance(
                                  index: 1,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _buildStatCard(
                                          label:
                                              l10n?.bestStreak ?? 'Best streak',
                                          value: stats.bestStreak,
                                          suffix: l10n != null &&
                                                  l10n.localeName == 'ta'
                                              ? ' நா'
                                              : ' d',
                                          valueColor: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildStatCard(
                                          label: l10n?.totalSolved ??
                                              'Total solved',
                                          value: stats.displayTotalSolved,
                                          suffix: '',
                                          valueColor: AppColors.easy,
                                        ),
                                      ),
                                      if (stats.totalMinutes > 0) ...[
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _buildStatCard(
                                            label: 'Time spent',
                                            value: stats.totalMinutes,
                                            suffix: 'm',
                                            valueColor: const Color(0xFF64B5F6),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // 6. Next Milestone Card
                                StaggeredEntrance(
                                  index: 2,
                                  child: AppTapSurface(
                                    onTap: () => context.go('/collection'),
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(14)),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 13,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.darkSurface,
                                        borderRadius: BorderRadius.circular(14),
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
                                            child: Center(
                                              child: SvgPicture.asset(
                                                FigmaAssets
                                                    .milestoneSolarCruiser,
                                                width: 20,
                                                height: 20,
                                              ),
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
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  rewards.nextMilestoneSummary,
                                                  style: const TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 13,
                                                    color: AppColors
                                                        .darkTextPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SvgPicture.asset(
                                            FigmaAssets.chevronLink,
                                            width: 14,
                                            height: 14,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),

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
                                const SizedBox(height: 12),

                                // 8. 12-Week Orbit Heatmap
                                StaggeredEntrance(
                                  index: 4,
                                  child: Heatmap12Weeks(
                                    datesWithSolves: stats.datesWithSolves,
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // 9. Recent Activity Header & Compact Cards
                                StaggeredEntrance(
                                  index: 5,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          l10n?.recentActivity ??
                                              'Recent activity',
                                          style: const TextStyle(
                                            fontFamily: 'Inter',
                                            fontFamilyFallback: [
                                              'NotoSansTamil'
                                            ],
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.4,
                                            color: AppColors.darkTextPrimary,
                                          ),
                                        ),
                                      ),
                                      AppButton(
                                        text: l10n?.viewAll ?? 'View all',
                                        variant: AppButtonVariant.text,
                                        isFullWidth: false,
                                        foregroundColor: AppColors.primary,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8),
                                        textStyle: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontFamilyFallback: ['NotoSansTamil'],
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        onPressed: () => context.go('/history'),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ...displayedActivities.take(3).map((act) {
                                  final showPlatformTag =
                                      allPlatformCounts.length > 1;
                                  return ActivityListTile(
                                    activity: act,
                                    showPlatformTag: showPlatformTag,
                                    dashboardCompact: true,
                                    onTap: () => context
                                        .push('/activity/edit/${act.id}'),
                                    onDelete: () async {
                                      final undoService =
                                          ref.read(undoServiceProvider);
                                      final entity = await undoService
                                          .softDeleteActivity(act);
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

  String _localizedGreeting(AppLocalizations? l10n, UserProfile profile) {
    if (l10n == null) return profile.greeting;
    final hour = DateTime.now().hour;
    final base = hour < 12
        ? l10n.greetingMorning
        : hour < 17
            ? l10n.greetingAfternoon
            : hour < 21
                ? l10n.greetingEvening
                : l10n.greetingNight;
    if (profile.displayName.trim().isEmpty) return base;
    return '$base, ${profile.displayName.trim()}';
  }

  String _syncButtonLabel(String filter, AppLocalizations? l10n) {
    return switch (filter.toLowerCase()) {
      'leetcode' => 'Sync LeetCode',
      'codeforces' => 'Sync Codeforces',
      'codechef' => 'Sync CodeChef',
      'hackerrank' => 'Sync HackerRank',
      'manual' => 'Sync manual',
      _ => l10n?.syncAll ?? 'Sync all',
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
              fontFamilyFallback: ['NotoSansTamil'],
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
              fontFamilyFallback: ['NotoSansTamil'],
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
        fontFamilyFallback: ['NotoSansTamil'],
        fontSize: 32,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.95,
        color: AppColors.darkTextPrimary,
      ),
    );
  }

  String _formatRelativeSync(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    return '${diff.inDays} d ago';
  }

  Widget _buildActionSurfaceButton({
    required VoidCallback onTap,
    required Widget icon,
    required String label,
  }) {
    return AppTapSurface(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      minHeight: 48,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF373B3F)),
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
                  fontFamilyFallback: ['NotoSansTamil'],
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
    AppLocalizations? l10n,
  }) {
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final todayIdx = (DateTime.now().weekday - 1).clamp(0, 6);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 15),
      decoration: BoxDecoration(
        color: AppColors.goldSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.goldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.currentStreak ?? 'Current streak',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: ['NotoSansTamil'],
              fontSize: 15,
              height: 20 / 15,
              fontWeight: FontWeight.w600,
              color: AppColors.darkTextPrimary,
            ),
          ),
          const SizedBox(height: 10),

          // Hero Streak Count (#F6F6F3 57px Bold) + Label
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              CountUpText(
                target: currentStreak,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 57,
                  height: 56 / 57,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -3.0,
                  color: AppColors.darkTextPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  l10n?.daysInOrbit ??
                      (currentStreak == 1 ? 'day in orbit' : 'days in orbit'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkTextTertiary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(color: Color(0xFF393627), height: 1),
          const SizedBox(height: 14),

          // Weekly Goal Row & M-T-W-T-F-S-S 7-day strip
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n?.weeklyGoal ?? 'Weekly goal',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n?.weeklySolvesRatio(solvedThisWeek, weeklyGoal) ??
                      '$solvedThisWeek / $weeklyGoal solves',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFB3AA8E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(7, (i) {
              final solved = i < weekDaySolves.length && weekDaySolves[i];
              final isToday = i == todayIdx;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 6 ? 4 : 0),
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    height: 40,
                    decoration: BoxDecoration(
                      color: solved
                          ? const Color(0xFF3B3216)
                          : (isToday
                              ? const Color(0xFF2C2719)
                              : Colors.transparent),
                      borderRadius: BorderRadius.circular(9),
                      border: solved
                          ? Border.all(color: AppColors.primary)
                          : (isToday
                              ? Border.all(color: const Color(0xFF928049))
                              : null),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dayLabels[i],
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w600,
                            color: (solved || isToday)
                                ? AppColors.primary
                                : AppColors.darkTextTertiary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        SvgPicture.asset(
                          (solved || isToday)
                              ? FigmaAssets.dayDotToday
                              : FigmaAssets.dayDotNoSolves,
                          width: 4,
                          height: 4,
                        ),
                      ],
                    ),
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
                AppButton(
                  text: 'Complete setup',
                  variant: AppButtonVariant.outlined,
                  isFullWidth: false,
                  foregroundColor: AppColors.primary,
                  borderColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md12,
                  ),
                  onPressed: () => context.push('/onboarding'),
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
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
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
    AppLocalizations? l10n,
  }) {
    final totalAll = allPlatformCounts.values.fold<int>(0, (a, b) => a + b);
    int countFor(String displayName) => allPlatformCounts[displayName] ?? 0;

    final filters = <(String id, String label, String? logo, int? count)>[
      ('all', l10n?.filterAll ?? 'All', null, totalAll),
      ('leetcode', 'LeetCode', 'leetcode', countFor('LeetCode')),
      ('codechef', 'CodeChef', 'codechef', countFor('CodeChef')),
      ('hackerrank', 'HackerRank', 'hackerrank', countFor('HackerRank')),
      ('codeforces', 'Codeforces', 'codeforces', countFor('Codeforces')),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isSelected = selectedFilter == f.$1;
          final badgeCount = f.$4;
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
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryVariant
                      : const Color(0xFF15171A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFF3A3D41),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (f.$3 != null) ...[
                      PlatformLogo(
                        platform: f.$3!,
                        size: 16,
                        showContainer: false,
                      ),
                      const SizedBox(width: 7),
                    ],
                    Text(
                      f.$2,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: const ['NotoSansTamil'],
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? const Color(0xFF19170E)
                            : const Color(0xFFE1E3E7),
                      ),
                    ),
                    if (badgeCount != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF19170E).withValues(alpha: 0.14)
                              : const Color(0xFF23272D),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$badgeCount',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? const Color(0xFF19170E)
                                : const Color(0xFFAAB2BF),
                          ),
                        ),
                      ),
                    ],
                  ],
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
      'codechef' => 'CodeChef',
      'hackerrank' => 'HackerRank',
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
    required String label,
    required int value,
    required String suffix,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 14, 13, 13),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder),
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
              fontFamilyFallback: ['NotoSansTamil'],
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w500,
              color: AppColors.darkTextTertiary,
            ),
          ),
          const SizedBox(height: 6),
          CountUpText(
            target: value,
            suffix: suffix,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              height: 29 / 24,
              fontWeight: FontWeight.w700,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundImportCard(
    BuildContext context,
    BackgroundImportState bgImport, {
    String? leetCodeUsername,
    AppLocalizations? l10n,
  }) {
    final isError = !bgImport.isRunning && bgImport.error != null;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: (isError ? AppColors.error : AppColors.primary)
              .withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (bgImport.isRunning)
                const ThinkingOrb(state: ThinkingOrbState.searching, size: 22)
              else
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.error,
                  size: 18,
                ),
              const SizedBox(width: AppSpacing.sm8),
              Expanded(
                child: Text(
                  isError
                      ? (bgImport.error!)
                      : (bgImport.message ??
                          (l10n?.importingInBackground ??
                              'Importing history in background...')),
                  style: AppTypography.bodySmall.copyWith(
                    color:
                        isError ? AppColors.error : AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (isError)
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  tooltip: 'Dismiss',
                  color: AppColors.darkTextSecondary,
                  onPressed: () =>
                      ref.read(backgroundImportProvider.notifier).clearStatus(),
                ),
            ],
          ),
          if (bgImport.isRunning) ...[
            const SizedBox(height: AppSpacing.sm8),
            ClipRRect(
              borderRadius: AppRadii.fullBorder,
              child: LinearProgressIndicator(
                value: bgImport.progressFraction,
                backgroundColor: AppColors.darkSurfaceHigh,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 4,
              ),
            ),
          ] else if (isError) ...[
            const SizedBox(height: AppSpacing.sm8),
            AppButton(
              text: l10n?.retryAction ?? 'Retry',
              variant: AppButtonVariant.outlined,
              isFullWidth: false,
              foregroundColor: AppColors.primary,
              borderColor: AppColors.primary,
              onPressed: () {
                final errLower = (bgImport.error ?? '').toLowerCase();
                if (leetCodeUsername == null ||
                    leetCodeUsername.isEmpty ||
                    errLower.contains('expired')) {
                  _handleSignInLeetCodeForFullImport(context);
                } else {
                  ref
                      .read(backgroundImportProvider.notifier)
                      .startAuthenticatedLeetCodeImport(
                        username: leetCodeUsername,
                      );
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExpiredSessionCard(
    BuildContext context, {
    AppLocalizations? l10n,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.warning,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm8),
              Expanded(
                child: Text(
                  l10n?.leetCodeSessionExpired ??
                      'LeetCode session expired. Sign in to LeetCode again.',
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
            'Your previously imported solves and notes remain saved on this device.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md12),
          AppButton(
            text: l10n?.signInToLeetCode ?? 'Sign in to LeetCode',
            icon: Icons.login_rounded,
            onPressed: () => _handleSignInLeetCodeForFullImport(context),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSignInLeetCodeForFullImport(BuildContext context) async {
    final imported = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => const LeetCodeLoginWebView(),
      ),
    );
    if ((imported ?? false) && mounted) {
      ref.invalidate(allActivitiesStreamProvider);
      ref.invalidate(connectedAccountsStreamProvider);
    }
  }

  Widget _buildPartialImportCard(
    BuildContext context, {
    required String username,
    required LeetCodeSyncSummary summary,
    AppLocalizations? l10n,
  }) {
    final importedCount = summary.importedUniqueCount;
    final platformTotal = summary.detectedTotal ?? importedCount;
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
                  summary.buildTruthfulStatusMessage(),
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
            'Detected: $platformTotal • Imported: $importedCount • With code: ${summary.withSourceCodeCount} • Need code: ${summary.needManualCodeCount}',
            style: AppTypography.codeSmall.copyWith(
              color: AppColors.darkTextTertiary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n?.partialImportSubtitle ??
                'Public LeetCode queries expose at most 20 recent solves without code. Use Tier 2 import or add manual code to complete your history.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md12),
          AppButton(
            text: l10n?.signInToLeetCode ?? 'Sign in to LeetCode',
            icon: Icons.login_rounded,
            onPressed: () => _handleSignInLeetCodeForFullImport(context),
          ),
          const SizedBox(height: AppSpacing.xs4),
          Wrap(
            spacing: AppSpacing.sm8,
            runSpacing: AppSpacing.xs4,
            children: [
              AppButton(
                text: 'Import JSON/CSV',
                variant: AppButtonVariant.text,
                isFullWidth: false,
                foregroundColor: AppColors.primary,
                onPressed: () async {
                  await showDialog<bool>(
                    context: context,
                    builder: (_) => const LeetCodeExportImportDialog(),
                  );
                },
              ),
              if (summary.needManualCodeCount > 0)
                AppButton(
                  text: 'Missing code (${summary.needManualCodeCount})',
                  variant: AppButtonVariant.text,
                  isFullWidth: false,
                  foregroundColor: AppColors.warning,
                  onPressed: () async {
                    await showDialog<void>(
                      context: context,
                      builder: (_) => const MissingCodeDialog(),
                    );
                  },
                ),
              AppButton(
                text: l10n?.keepPublicDataOnly ?? 'Keep public data only',
                variant: AppButtonVariant.text,
                isFullWidth: false,
                foregroundColor: AppColors.darkTextTertiary,
                onPressed: () {
                  ref
                      .read(leetCodeImportPreferencesProvider.notifier)
                      .dismissBannerForSnapshot(
                        username: username,
                        importedCount: importedCount,
                        totalSolved: platformTotal,
                      );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
