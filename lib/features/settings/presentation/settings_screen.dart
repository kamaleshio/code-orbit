import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/constants/developer_config.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/services/background_sync_service.dart';
import 'package:codeorbit/core/services/cloud_sync_service.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/action_throttler.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_logo.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/user_avatar.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/singularity_avatar_frame.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_envelope.dart';
import 'package:codeorbit/features/integrations/data/secure_store/session_wipe_service.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';
import 'package:codeorbit/features/settings/presentation/controllers/settings_controller.dart';
import 'package:codeorbit/features/settings/presentation/widgets/about_developer_card.dart';
import 'package:codeorbit/features/settings/presentation/widgets/pdf_report_export_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  String _formatTimeSince(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Future<void> _showCloudSignInModal(
      BuildContext context, WidgetRef ref) async {
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.darkBorder)),
        ),
        padding: EdgeInsets.only(
          left: AppSpacing.lg24,
          right: AppSpacing.lg24,
          top: AppSpacing.lg24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.darkBorder,
                    borderRadius: AppRadii.pillRadius,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              Text(
                'Cloud Sync (Optional)',
                style: AppTypography.headingSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Sync your practice history and settings seamlessly across your devices. Code Orbit is 100% local-first and fully usable without an account.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.darkTextPrimary),
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'you@example.com',
                  prefixIcon:
                      Icon(Icons.email_outlined, color: AppColors.primary),
                ),
                validator: (val) {
                  final trimmed = val?.trim() ?? '';
                  if (trimmed.isEmpty || !trimmed.contains('@')) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg24),
              AppButton(
                text: 'Connect Cloud Sync',
                icon: Icons.cloud_sync_rounded,
                onPressed: () async {
                  if (formKey.currentState?.validate() ?? false) {
                    final notifier = ref.read(cloudSyncProvider.notifier);
                    final success =
                        await notifier.signInOrCreate(emailController.text);
                    if (!context.mounted) return;
                    Navigator.of(ctx).pop();
                    if (success) {
                      AppSnackbar.showSuccess(context,
                          'Cloud sync enabled for ${emailController.text.trim()}');
                    } else {
                      AppSnackbar.showError(
                          context, 'Failed to connect cloud account.');
                    }
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _syncCloud(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(cloudSyncProvider.notifier);
    final result = await notifier.syncNow();
    if (!context.mounted) return;
    if (result.success) {
      if (!context.mounted) return;
      AppSnackbar.showSuccess(context,
          'Cloud sync complete (${result.syncedCount} items in sync).');
    } else {
      AppSnackbar.showError(context, result.error ?? 'Sync failed.');
    }
  }

  Future<void> _signOutCloud(BuildContext context, WidgetRef ref) async {
    await ref.read(cloudSyncProvider.notifier).signOut();
    if (!context.mounted) return;
    AppSnackbar.showInfo(
        context, 'Signed out of cloud sync. Local data preserved.');
  }

  Future<void> _deleteCloudAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await UndoService.showStagedConfirmationSheet(
      context: context,
      title: 'Delete Cloud Account?',
      description:
          'This permanently removes your account and cloud sync backup. Your local database on this phone will remain untouched.',
      confirmButtonText: 'Delete Cloud Account',
    );

    if (confirmed && context.mounted) {
      await ref.read(cloudSyncProvider.notifier).deleteAccount();
      if (!context.mounted) return;
      AppSnackbar.showSuccess(context, 'Cloud account deleted.');
    }
  }

  Future<void> _pushAllToGitHub(BuildContext context, WidgetRef ref) async {
    final repoSettings = ref.read(repoSettingsStreamProvider).valueOrNull;
    String? token;
    try {
      token = await ref.read(secureStoreProvider).getGitHubToken();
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
        repoSettings == null ||
        repoSettings.repoOwner.isEmpty ||
        repoSettings.repoName.isEmpty) {
      await context.push('/settings/github-repo');
      return;
    }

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
            onAction: () => _pushAllToGitHub(context, ref),
          );
        }
      }
    } on TimeoutException {
      if (context.mounted) {
        AppSnackbar.showError(
          context,
          'Request timed out after 15 seconds. Please try again.',
          actionLabel: 'Retry',
          onAction: () => _pushAllToGitHub(context, ref),
        );
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.showError(
          context,
          GitHubErrorMapper.toFriendlyMessage(e),
          actionLabel: 'Retry',
          onAction: () => _pushAllToGitHub(context, ref),
        );
      }
    }
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    await ActionThrottler.instance.runAsync('export_data', () async {
      final activities = await ref.read(allActivitiesStreamProvider.future);
      if (activities.isEmpty) {
        if (context.mounted) {
          AppSnackbar.showInfo(context, 'No activities logged to export.');
        }
        return;
      }

      final accounts = await ref.read(connectedAccountsStreamProvider.future);
      if (!context.mounted) return;
      await PdfReportExportSheet.show(
        context,
        allActivities: activities,
        accounts: accounts,
      );
    });
  }

  Future<void> _clearAllData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _EraseConfirmationDialog(),
    );

    if ((confirmed ?? false) && context.mounted) {
      final wipeResult =
          await ref.read(settingsRepositoryProvider).clearAllData();
      await ref.read(cloudSyncProvider.notifier).signOut();
      await ref.read(userProfileProvider.notifier).clearProfile();
      ref.invalidate(userProfileProvider);
      if (context.mounted) {
        if (wipeResult.isCompleteSuccess) {
          AppSnackbar.showInfo(context, 'All practice data has been reset.');
        } else {
          AppSnackbar.showError(
            context,
            'Practice data reset, but credential cleanup failed (${wipeResult.failureSummary}). Please retry.',
          );
        }
      }
    }
  }

  Future<void> _disconnectAllAccounts(
      BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Disconnect All Accounts?',
          style: AppTypography.headingMedium
              .copyWith(color: AppColors.darkTextPrimary),
        ),
        content: Text(
          'This will disconnect all linked platforms (GitHub, LeetCode, Codeforces), wipe all stored tokens and session cookies from secure storage, clear in-app WebView cookies and storage, and pause background synchronization.',
          style: AppTypography.bodyMedium
              .copyWith(color: AppColors.darkTextSecondary),
        ),
        actions: [
          AppButton(
            text: 'Cancel',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.darkTextSecondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          AppButton(
            text: 'Disconnect & Scrub',
            variant: AppButtonVariant.danger,
            isFullWidth: false,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      final syncEngine = ref.read(syncEngineProvider);
      await syncEngine.disconnectAccount(
          platform: 'leetcode', deleteImportedData: true);
      await syncEngine.disconnectAccount(
          platform: 'codeforces', deleteImportedData: true);
      await ref.read(githubDeviceFlowProvider.notifier).disconnect();
      final wipeResult =
          await SessionWipeService(secureStore: ref.read(secureStoreProvider))
              .wipeAllSessionsAndCredentials();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('github_push_consent_granted');
      } catch (_) {}
      await BackgroundSyncService().cancelAll();
      ref.invalidate(connectedAccountsStreamProvider);

      if (context.mounted) {
        if (wipeResult.isCompleteSuccess) {
          AppSnackbar.showSuccess(context,
              'All accounts disconnected and credentials & cookies scrubbed.');
        } else {
          AppSnackbar.showError(
            context,
            'Accounts disconnected, but cleanup failed (${wipeResult.failureSummary}). Retry before sharing device.',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final weeklyGoal = ref.watch(weeklyGoalProvider);
    final connectedAccounts =
        ref.watch(connectedAccountsStreamProvider).valueOrNull ?? [];
    final connectedPlatformCount = connectedAccounts
        .where((a) =>
            a.username.trim().isNotEmpty &&
            a.status.trim().toLowerCase() != 'disconnected')
        .length;
    final cloudAccount = ref.watch(cloudSyncProvider);
    final l10n = AppLocalizations.of(context);
    final isNarrow = MediaQuery.sizeOf(context).width < 350;
    final hasSingularity = ref
            .watch(stonesSnapshotProvider)
            .valueOrNull
            ?.badges[RarityBadgeId.singularityArchitect]
            ?.earned ??
        false;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. FIGMA TOP BAR (Settings + Edit profile pill)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg20,
                  20,
                  AppSpacing.lg20,
                  6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n?.navSettings ?? AppStrings.navSettings,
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
                    ),
                    const SizedBox(width: 12),
                    InkWell(
                      onTap: () => context.push('/settings/profile'),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B281A),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFF534727)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              FigmaAssets.editPencil,
                              width: 15,
                              height: 15,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n?.editProfile ?? 'Edit profile',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: ['NotoSansTamil'],
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Pull-to-refresh below Settings heading matching Figma 46:2024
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
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg20,
                      6,
                      AppSpacing.lg20,
                      32,
                    ),
                    children: [
                      // ==========================================
                      // A. PROFILE SUMMARY
                      // ==========================================
                      _buildSectionHeader('Profile'),
                      InkWell(
                        onTap: () => context.push('/settings/profile'),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF191C22),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF282D35)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SingularityAvatarFrame(
                                active: hasSingularity,
                                reduceMotion: profile.reduceMotion,
                                child: UserAvatar(
                                  initials: profile.initials,
                                  photoPath: profile.photoPath,
                                  size: 72,
                                  borderWidth: 3.5,
                                  showEditBadge: false,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      profile.displayName.isNotEmpty
                                          ? profile.displayName
                                          : 'Set display name',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 22,
                                        height: 1.15,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.4,
                                        color: profile.displayName.isNotEmpty
                                            ? AppColors.darkTextPrimary
                                            : AppColors.darkTextTertiary,
                                      ),
                                    ),
                                    if (profile.username.trim().isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        '@${profile.username.trim()}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                    if (profile.bio.trim().isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        profile.bio.trim(),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12.5,
                                          height: 1.35,
                                          color: Color(0xFFA3A7AB),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 6),
                                    Builder(
                                      builder: (context) {
                                        final rewards =
                                            ref.watch(rewardsProvider);
                                        final equippedTitle =
                                            RewardsCatalog.titleById(
                                          rewards.equippedTitleId,
                                        );
                                        return Wrap(
                                          spacing: 8,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            if (equippedTitle != null)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFF2B281A),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color:
                                                        const Color(0xFF534727),
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      equippedTitle.icon,
                                                      size: 12,
                                                      color: AppColors.primary,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Flexible(
                                                      child: Text(
                                                        equippedTitle.title,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontFamily: 'Inter',
                                                          fontSize: 11.5,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              AppColors.primary,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    'View and edit profile',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Color(0xFFA3A7AB),
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 2),
                                                Icon(
                                                  Icons.chevron_right_rounded,
                                                  size: 16,
                                                  color: Color(0xFFA3A7AB),
                                                ),
                                              ],
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // ==========================================
                      // B. PREFERENCES (Weekly Goal + Integrations)
                      // ==========================================
                      _buildSectionHeader('Preferences'),
                      Container(
                        padding: EdgeInsets.all(isNarrow ? 12 : 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF191C22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFF22262E),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: SvgPicture.asset(
                                FigmaAssets.weeklyGoalIcon,
                                width: 18,
                                height: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Weekly goal',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkTextPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Problems per week',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFFA3A7AB),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF22262A),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildStepperBox(
                                    svgPath: FigmaAssets.decreaseWeeklyGoal,
                                    isIncrement: false,
                                    size: isNarrow ? 34.0 : 40.0,
                                    enabled: weeklyGoal > 1,
                                    semanticLabel: 'Decrease weekly goal',
                                    onTap: weeklyGoal > 1
                                        ? () {
                                            ref
                                                .read(
                                                    weeklyGoalProvider.notifier)
                                                .setGoal(weeklyGoal - 1);
                                            ref
                                                .read(userProfileProvider
                                                    .notifier)
                                                .updateWeeklyGoal(
                                                    weeklyGoal - 1);
                                          }
                                        : null,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      '$weeklyGoal',
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.darkTextPrimary,
                                        fontFeatures: [
                                          FontFeature.tabularFigures()
                                        ],
                                      ),
                                    ),
                                  ),
                                  _buildStepperBox(
                                    svgPath: FigmaAssets.increaseWeeklyGoal,
                                    isIncrement: true,
                                    size: isNarrow ? 34.0 : 40.0,
                                    enabled: weeklyGoal < 14,
                                    semanticLabel: 'Increase weekly goal',
                                    onTap: weeklyGoal < 14
                                        ? () {
                                            ref
                                                .read(
                                                    weeklyGoalProvider.notifier)
                                                .setGoal(weeklyGoal + 1);
                                            ref
                                                .read(userProfileProvider
                                                    .notifier)
                                                .updateWeeklyGoal(
                                                    weeklyGoal + 1);
                                          }
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // ==========================================
                      // C. ACCOUNT & INTEGRATIONS
                      // ==========================================
                      _buildSectionHeader('Account & Integrations'),
                      _buildGroupedCard([
                        Builder(
                          builder: (context) {
                            final countBadge = Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: connectedPlatformCount > 0
                                    ? const Color(0xFF2B281A)
                                    : const Color(0xFF22262E),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: connectedPlatformCount > 0
                                      ? const Color(0xFF534727)
                                      : const Color(0xFF303640),
                                ),
                              ),
                              child: Text(
                                '$connectedPlatformCount connected',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: connectedPlatformCount > 0
                                      ? AppColors.primary
                                      : const Color(0xFFA3A7AB),
                                ),
                              ),
                            );
                            return _buildSettingsRow(
                              icon: Icons.hub_outlined,
                              title: 'Platform Accounts',
                              subtitle:
                                  'Manage your connected coding platforms.',
                              belowSubtitle: isNarrow ? countBadge : null,
                              trailing: isNarrow
                                  ? null
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        countBadge,
                                        const SizedBox(width: 6),
                                        SvgPicture.asset(
                                          FigmaAssets.openSettingChevron,
                                          width: 16,
                                          height: 16,
                                        ),
                                      ],
                                    ),
                              onTap: () =>
                                  context.push('/settings/connected-accounts'),
                            );
                          },
                        ),
                        const Divider(height: 1, color: Color(0xFF2C3033)),
                        _buildSettingsRow(
                          svgPath: FigmaAssets.gitHubRepositoryIcon,
                          title: 'GitHub Repository Target',
                          subtitle: 'Auto-push solutions to GitHub',
                          onTap: () => context.push('/settings/github-repo'),
                        ),
                      ]),
                      const SizedBox(height: 22),

                      // ==========================================
                      // D. DATA & SYNC
                      // ==========================================
                      _buildSectionHeader('Data & Sync'),
                      _buildGroupedCard([
                        if (!cloudAccount.isSignedIn)
                          _buildSettingsRow(
                            svgPath: FigmaAssets.cloudSyncIcon,
                            title: 'Cloud Sync (Optional)',
                            subtitle:
                                'Sync across devices · Code Orbit is 100% local-first',
                            onTap: () => _showCloudSignInModal(context, ref),
                          )
                        else ...[
                          _buildSettingsRow(
                            icon: Icons.cloud_done_rounded,
                            iconColor: AppColors.easy,
                            title: cloudAccount.email ?? 'Cloud Account',
                            subtitle: cloudAccount.lastSyncedAt != null
                                ? 'Last synced: ${_formatTimeSince(cloudAccount.lastSyncedAt!)}'
                                : 'Online sync active',
                            trailing: cloudAccount.isSyncing
                                ? const OrbitLoader(size: 20)
                                : AppButton(
                                    text: 'Sync Now',
                                    variant: AppButtonVariant.text,
                                    isFullWidth: false,
                                    onPressed: () => _syncCloud(context, ref),
                                  ),
                          ),
                          const Divider(height: 1, color: Color(0xFF2C3033)),
                          _buildSettingsRow(
                            icon: Icons.logout_rounded,
                            iconColor: AppColors.warning,
                            title: 'Sign Out of Cloud',
                            subtitle:
                                'Keeps all local practice data intact on device',
                            onTap: () => _signOutCloud(context, ref),
                          ),
                          const Divider(height: 1, color: Color(0xFF2C3033)),
                          _buildSettingsRow(
                            icon: Icons.delete_sweep_outlined,
                            iconColor: AppColors.dangerText,
                            titleColor: AppColors.dangerText,
                            title: 'Delete Cloud Account',
                            subtitle:
                                'Deletes cloud copy with 10s staged countdown',
                            onTap: () => _deleteCloudAccount(context, ref),
                          ),
                        ],
                      ]),
                      const SizedBox(height: 22),

                      // ==========================================
                      // E. DATA & PRIVACY GROUP
                      // ==========================================
                      _buildSectionHeader(
                          l10n?.dataAndPrivacy ?? 'Data & privacy'),
                      _buildGroupedCard([
                        _buildSettingsRow(
                          svgPath: FigmaAssets.uploadIcon,
                          title: 'Push All to GitHub',
                          subtitle:
                              'Sync all pending problem solutions to repository',
                          onTap: () => _pushAllToGitHub(context, ref),
                        ),
                        const Divider(height: 1, color: Color(0xFF2C3033)),
                        _buildSettingsRow(
                          svgPath: FigmaAssets.recentlyDeletedIcon,
                          title: 'Recently Deleted',
                          subtitle:
                              'Restore or permanently delete items (30-day retention)',
                          onTap: () =>
                              context.push('/settings/recently-deleted'),
                        ),
                        const Divider(height: 1, color: Color(0xFF2C3033)),
                        _buildSettingsRow(
                          svgPath: FigmaAssets.exportPracticeHistoryIcon,
                          title: 'Export Practice History',
                          subtitle: 'Branded offline PDF report with filters',
                          onTap: () => _exportData(context, ref),
                        ),
                        const Divider(height: 1, color: Color(0xFF2C3033)),
                        _buildSettingsRow(
                          icon: Icons.verified_user_outlined,
                          iconColor: AppColors.primary,
                          title: 'Privacy & Consent Controls',
                          subtitle:
                              'Manage optional consents, policy versions & personal export',
                          onTap: () => context.push('/legal/consent'),
                        ),
                        const Divider(height: 1, color: Color(0xFF2C3033)),
                        _buildSettingsRow(
                          icon: Icons.gavel_rounded,
                          iconColor: AppColors.primary,
                          title: 'Terms & Conditions',
                          subtitle: 'Review active terms and revision history',
                          onTap: () => context.push('/legal/terms'),
                        ),
                      ]),
                      const SizedBox(height: 22),

                      // ==========================================
                      // E. RESET & DISCONNECT (Figma #251D21 card, r: 20)
                      // ==========================================
                      Padding(
                        padding: const EdgeInsets.only(left: 2, bottom: 10),
                        child: Text(
                          l10n?.resetAndDisconnect ?? 'Reset & disconnect',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: ['NotoSansTamil'],
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFFA0A5),
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF251D21),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 3,
                          ),
                          child: Column(
                            children: [
                              _buildSettingsRow(
                                svgPath: FigmaAssets.disconnectAllAccountsIcon,
                                iconBoxColor: const Color(0xFF39272D),
                                titleColor: const Color(0xFFFFA0A5),
                                trailing: SvgPicture.asset(
                                  FigmaAssets.openSettingDangerChevron,
                                  width: 16,
                                  height: 16,
                                ),
                                title: 'Disconnect All Accounts',
                                subtitle:
                                    'Scrub tokens and reset sync connections',
                                onTap: () =>
                                    _disconnectAllAccounts(context, ref),
                              ),
                              const Divider(
                                height: 1,
                                color: Color(0xFF48323A),
                              ),
                              _buildSettingsRow(
                                svgPath: FigmaAssets.eraseAllLocalDataIcon,
                                iconBoxColor: const Color(0xFF39272D),
                                titleColor: const Color(0xFFFFA0A5),
                                trailing: SvgPicture.asset(
                                  FigmaAssets.openSettingDangerChevron,
                                  width: 16,
                                  height: 16,
                                ),
                                title: 'Erase All Local Data',
                                subtitle:
                                    'Permanently wipe database and restart',
                                onTap: () => _clearAllData(context, ref),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // ==========================================
                      // F. ABOUT, PRIVACY & TRADEMARK DISCLAIMER
                      // ==========================================
                      _AboutAndDeveloperSection(
                        sectionTitle: l10n?.aboutSection ?? 'About',
                        onShowPrivacyPolicy: () =>
                            context.push('/legal/privacy'),
                        buildSectionHeader: _buildSectionHeader,
                        buildGroupedCard: _buildGroupedCard,
                        buildSettingsRow: _buildSettingsRow,
                      ),
                      const SizedBox(height: 22),

                      // ==========================================
                      // G. ABOUT THE DEVELOPER (ABSOLUTE BOTTOM)
                      // ==========================================
                      const AboutDeveloperCard(),
                      const SizedBox(height: AppSpacing.xl32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepperBox({
    required String svgPath,
    required bool isIncrement,
    double size = 44,
    required bool enabled,
    required String semanticLabel,
    required VoidCallback? onTap,
  }) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          width: size,
          height: 44,
          decoration: BoxDecoration(
            color:
                isIncrement ? const Color(0xFF322B19) : const Color(0xFF252A32),
            borderRadius: BorderRadius.circular(13),
          ),
          alignment: Alignment.center,
          child: Opacity(
            opacity: enabled ? 1.0 : 0.4,
            child: SvgPicture.asset(
              svgPath,
              width: 16,
              height: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontFamilyFallback: ['NotoSansTamil'],
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFFA3A7AB),
        ),
      ),
    );
  }

  Widget _buildGroupedCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF191C22),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _buildSettingsRow({
    String? svgPath,
    IconData? icon,
    Color iconColor = AppColors.primary,
    Color iconBoxColor = const Color(0xFF22262E),
    Widget? customLeading,
    required String title,
    String? subtitle,
    Widget? belowSubtitle,
    Color titleColor = AppColors.darkTextPrimary,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final rowContent = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBoxColor,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: customLeading ??
                  (svgPath != null
                      ? SvgPicture.asset(
                          svgPath,
                          width: 18,
                          height: 18,
                        )
                      : Icon(
                          icon ?? Icons.settings_outlined,
                          size: 18,
                          color: iconColor,
                        )),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: const ['NotoSansTamil'],
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFFA3A7AB),
                      ),
                    ),
                  ],
                  if (belowSubtitle != null) ...[
                    const SizedBox(height: 6),
                    belowSubtitle,
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                (onTap != null
                    ? SvgPicture.asset(
                        FigmaAssets.openSettingChevron,
                        width: 16,
                        height: 16,
                      )
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );

    if (onTap == null) return rowContent;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: rowContent,
    );
  }
}

class _AboutAndDeveloperSection extends StatefulWidget {
  const _AboutAndDeveloperSection({
    required this.sectionTitle,
    required this.onShowPrivacyPolicy,
    required this.buildSectionHeader,
    required this.buildGroupedCard,
    required this.buildSettingsRow,
  });

  final String sectionTitle;
  final VoidCallback onShowPrivacyPolicy;
  final Widget Function(String title) buildSectionHeader;
  final Widget Function(List<Widget> children) buildGroupedCard;
  final Widget Function({
    String? svgPath,
    IconData? icon,
    Color iconColor,
    Color iconBoxColor,
    Widget? customLeading,
    required String title,
    String? subtitle,
    Color titleColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) buildSettingsRow;

  @override
  State<_AboutAndDeveloperSection> createState() =>
      _AboutAndDeveloperSectionState();
}

class _AboutAndDeveloperSectionState extends State<_AboutAndDeveloperSection> {
  int _versionTapCount = 0;
  bool _developerMenuUnlocked = false;

  void _onVersionTap() {
    if (_developerMenuUnlocked) return;
    setState(() {
      _versionTapCount++;
      if (_versionTapCount >= 7) {
        _developerMenuUnlocked = true;
      }
    });
    if (_developerMenuUnlocked) {
      AppSnackbar.showInfo(context, 'Developer options unlocked.');
    } else if (_versionTapCount >= 4) {}
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        widget.buildSectionHeader(widget.sectionTitle),
        widget.buildGroupedCard([
          widget.buildSettingsRow(
            customLeading: const AppLogo(size: 26),
            iconBoxColor: Colors.transparent,
            title: AppStrings.appName,
            subtitle: 'v${AppStrings.appVersion} · Local-first practice orbit',
            trailing: const SizedBox.shrink(),
            onTap: _onVersionTap,
          ),
          const Divider(height: 1, color: Color(0xFF2C3033)),
          widget.buildSettingsRow(
            svgPath: FigmaAssets.privacyPolicyIcon,
            title: 'Privacy Policy',
            subtitle: 'Zero ads, zero telemetry, local storage',
            onTap: widget.onShowPrivacyPolicy,
          ),
        ]),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xFF15181D),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF252A32)),
          ),
          child: const Text(
            kPlatformTrademarkDisclaimer,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              height: 1.4,
              color: Color(0xFF87919F),
            ),
          ),
        ),
        if (_developerMenuUnlocked) ...[
          const SizedBox(height: 16),
          widget.buildSectionHeader('Diagnostics'),
          widget.buildGroupedCard([
            widget.buildSettingsRow(
              icon: Icons.monitor_heart_outlined,
              iconColor: AppColors.primary,
              title: 'App Health & Diagnostics',
              subtitle: 'Integrity checks, latency profiler, and logs',
              onTap: () => context.push('/settings/diagnostics'),
            ),
          ]),
        ],
      ],
    );
  }
}

class _EraseConfirmationDialog extends StatefulWidget {
  const _EraseConfirmationDialog();

  @override
  State<_EraseConfirmationDialog> createState() =>
      _EraseConfirmationDialogState();
}

class _EraseConfirmationDialogState extends State<_EraseConfirmationDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEraseTyped = _controller.text.trim() == 'ERASE';
    return AlertDialog(
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.cardRadius,
        side: BorderSide(color: AppColors.error),
      ),
      title: Text(
        'Erase All Local Data?',
        style: AppTypography.headingMedium
            .copyWith(color: AppColors.darkTextPrimary),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This will permanently reset your logged problems, streaks, and settings. Type ERASE below to confirm.',
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.darkTextSecondary),
          ),
          const SizedBox(height: AppSpacing.md12),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.darkTextPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Type ERASE',
              filled: true,
              fillColor: AppColors.darkSurfaceHigh,
              border: OutlineInputBorder(
                borderRadius: AppRadii.inputRadius,
                borderSide: const BorderSide(color: AppColors.darkBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadii.inputRadius,
                borderSide: const BorderSide(color: AppColors.darkBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadii.inputRadius,
                borderSide: const BorderSide(color: AppColors.error),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        AppButton(
          text: 'Cancel',
          variant: AppButtonVariant.text,
          isFullWidth: false,
          foregroundColor: AppColors.darkTextSecondary,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          text: 'Erase Data',
          variant: AppButtonVariant.text,
          isFullWidth: false,
          foregroundColor: AppColors.error,
          onPressed:
              isEraseTyped ? () => Navigator.of(context).pop(true) : null,
        ),
      ],
    );
  }
}
