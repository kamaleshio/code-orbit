import 'dart:async';

import 'package:codeorbit/core/constants/developer_config.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/app_state_view.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/platform_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/skeleton_system.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_sync_summary.dart';
import 'package:codeorbit/features/integrations/domain/platform_sync_state.dart';
import 'package:codeorbit/features/integrations/presentation/connect_account_sheet.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_export_import_dialog.dart';
import 'package:codeorbit/features/integrations/presentation/manual_platform_connect_dialog.dart';
import 'package:codeorbit/features/integrations/presentation/missing_code_dialog.dart';
import 'package:codeorbit/features/integrations/presentation/widgets/sync_status_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ConnectedAccountsScreen extends ConsumerStatefulWidget {
  const ConnectedAccountsScreen({super.key});

  @override
  ConsumerState<ConnectedAccountsScreen> createState() =>
      _ConnectedAccountsScreenState();
}

class _ConnectedAccountsScreenState
    extends ConsumerState<ConnectedAccountsScreen> {
  final Map<String, bool> _syncingMap = {};

  Future<void> _syncNow(String platform) async {
    if (_syncingMap[platform] ?? false) return;
    setState(() => _syncingMap[platform] = true);

    try {
      final engine = ref.read(syncEngineProvider);
      final result = await engine.syncAccount(platform: platform);
      if (mounted) {
        if (result.success) {
          AppSnackbar.showSuccess(
            context,
            'Synced $platform: +${result.importedCount} new solves.',
          );
        } else {
          AppSnackbar.showError(
            context,
            result.error ?? 'Sync failed for $platform.',
            actionLabel: 'Retry',
            onAction: () => _syncNow(platform),
          );
        }
      }
    } on TimeoutException {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'Request timed out after 15 seconds. Please try again.',
          actionLabel: 'Retry',
          onAction: () => _syncNow(platform),
        );
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          LeetCodeErrorMapper.toFriendlyMessage(e),
          actionLabel: 'Retry',
          onAction: () => _syncNow(platform),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _syncingMap[platform] = false);
        ref.invalidate(connectedAccountsStreamProvider);
      }
    }
  }

  Future<void> _switchLeetCodeToManual() async {
    await ref.read(syncEngineProvider).enableManualLeetCodeTracking();
    ref.invalidate(connectedAccountsStreamProvider);
    if (mounted) {
      AppSnackbar.showInfo(
        context,
        'Switched LeetCode to manual tracking. Your saved solves remain intact.',
      );
    }
  }

  Future<void> _openLeetCodeGitHubSync() async {
    final ghUser = ref.read(gitHubUserFutureProvider).valueOrNull;
    final repoSettings = ref.read(repoSettingsStreamProvider).valueOrNull;
    if (ghUser != null &&
        repoSettings != null &&
        repoSettings.repoOwner.trim().isNotEmpty &&
        repoSettings.repoName.trim().isNotEmpty) {
      await ref.read(backgroundImportProvider.notifier).syncLeetCodeViaGitHub(
            owner: repoSettings.repoOwner,
            repo: repoSettings.repoName,
            branch: repoSettings.defaultBranch,
          );
      if (mounted) {
        ref.invalidate(connectedAccountsStreamProvider);
      }
      return;
    }
    if (mounted) {
      await context.push('/settings/github-repo');
      if (mounted) {
        ref.invalidate(connectedAccountsStreamProvider);
      }
    }
  }

  Future<void> _showDisconnectDialog(
    BuildContext context,
    String platform,
    String username,
  ) async {
    var deleteImported = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.darkSurface,
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadii.cardRadius,
                side: BorderSide(color: AppColors.darkBorder),
              ),
              title: Text(
                'Disconnect this platform?',
                style: AppTypography.headingMedium.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your existing imported solves and local practice history will remain on this device. Future synchronization for this account will stop.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md16),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: deleteImported,
                    activeColor: AppColors.error,
                    title: Text(
                      'Also delete imported data',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'Removes all problems imported from $platform from your local database',
                      style: AppTypography.codeSmall.copyWith(
                        color: AppColors.darkTextTertiary,
                      ),
                    ),
                    onChanged: (val) {
                      setDialogState(() {
                        deleteImported = val ?? false;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                AppButton(
                  text: 'Cancel',
                  variant: AppButtonVariant.text,
                  isFullWidth: false,
                  foregroundColor: AppColors.darkTextSecondary,
                  onPressed: () => Navigator.of(ctx).pop(false),
                ),
                AppButton(
                  text: 'Disconnect',
                  variant: AppButtonVariant.text,
                  isFullWidth: false,
                  foregroundColor: AppColors.error,
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
              ],
            );
          },
        );
      },
    );

    if ((confirmed ?? false) && mounted) {
      final engine = ref.read(syncEngineProvider);
      await engine.disconnectAccount(
        platform: platform,
        deleteImportedData: deleteImported,
      );
      ref.invalidate(connectedAccountsStreamProvider);
      if (context.mounted) {
        AppSnackbar.showSuccess(
          context,
          'Disconnected $platform${deleteImported ? ' and removed imported data' : ''}.',
        );
      }
    }
  }

  void _showPrivacyTransparencyModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.darkBorder),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shield_outlined, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.sm8),
                  Text(
                    'Data Transparency & Privacy',
                    style: AppTypography.headingMedium.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md12),
              Text(
                'Code Orbit is 100% offline-first. Your credentials and code are never routed through third-party servers.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              _buildPrivacyRow(
                icon: Icons.vpn_key_outlined,
                title: 'Hardware-Backed Keystore',
                description:
                    'Tokens and session cookies live only in encrypted secure storage, excluded from backups and logs.',
              ),
              const SizedBox(height: AppSpacing.sm8),
              _buildPrivacyRow(
                icon: Icons.alt_route_rounded,
                title: 'Strict Network Destinations',
                description:
                    'Network traffic connects ONLY to leetcode.com, codeforces.com, and api.github.com. Zero telemetry or ads.',
              ),
              const SizedBox(height: AppSpacing.sm8),
              _buildPrivacyRow(
                icon: Icons.delete_sweep_outlined,
                title: 'Scrub on Disconnect',
                description:
                    'Disconnecting an account immediately deletes session credentials from the hardware keystore.',
              ),
              const SizedBox(height: AppSpacing.xl24),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  text: 'Understood',
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyRow({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: AppSpacing.sm8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openConnectSheet(String platform, String displayName) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ConnectAccountSheet(
        platform: platform,
        displayName: displayName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(connectedAccountsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        title: Text(
          'Platform Accounts',
          style: AppTypography.headingMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.darkTextPrimary,
            size: 20,
          ),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.privacy_tip_outlined,
              color: AppColors.primary,
              size: 20,
            ),
            tooltip: 'Data Privacy & Destinations',
            onPressed: () => _showPrivacyTransparencyModal(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: accountsAsync.when(
            loading: () => const ConnectedAccountsSkeleton(),
            error: (_, __) => OrbitPullRefreshView(
              onRefresh: () =>
                  ref.read(syncCoordinatorProvider).refreshAllAndCheckStatus(),
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: AppStateView(
                      kind: AppStateKind.databaseFailure,
                      title: 'Could not load connected accounts',
                      message:
                          'Pull down to refresh or tap Retry to load your connected platforms.',
                      onAction: () =>
                          ref.invalidate(connectedAccountsStreamProvider),
                    ),
                  ),
                ),
              ),
            ),
            data: (accounts) {
              ConnectedAccountEntry? leetCodeAccount;
              ConnectedAccountEntry? codeforcesAccount;
              ConnectedAccountEntry? codeChefAccount;
              ConnectedAccountEntry? hackerRankAccount;
              ConnectedAccountEntry? errorAccount;

              for (final a in accounts) {
                final plat = a.platform.trim().toLowerCase();
                if (plat == 'leetcode') leetCodeAccount = a;
                if (plat == 'codeforces') codeforcesAccount = a;
                if (plat == 'codechef') codeChefAccount = a;
                if (plat == 'hackerrank') hackerRankAccount = a;
                if (a.status == 'needs_attention') errorAccount = a;
              }

              return OrbitPullRefreshView(
                onRefresh: () async {
                  final res = await ref
                      .read(syncCoordinatorProvider)
                      .refreshAllAndCheckStatus();
                  if (!context.mounted) return;
                  if (!res.success && res.errorMessage != null) {
                    AppSnackbar.showError(
                      context,
                      res.errorMessage!,
                      actionLabel: 'Retry',
                      onAction: () => ref
                          .read(syncCoordinatorProvider)
                          .refreshAllAndCheckStatus(),
                    );
                  }
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: AppSpacing.pagePadding,
                  children: [
                    Text(
                      'Manage the coding platforms you use to track your practice and progress.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md16),

                    // 1. Sync Banner if attention needed
                    if (errorAccount != null)
                      SyncStatusBanner(
                        isError: true,
                        message:
                            '${errorAccount.platform} sync failed: ${errorAccount.lastErrorMessage ?? 'Network error'}.',
                        actionLabel: 'Retry',
                        onAction: () => _syncNow(errorAccount!.platform),
                      ),

                    // 2. Platform Sync Section
                    Text(
                      'Connected Platforms',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm8),

                    // LeetCode Card
                    _buildPlatformCard(
                      platform: 'leetcode',
                      title: 'LeetCode',
                      badge: switch (leetCodeAccount?.mode) {
                        'github_oauth' => 'GitHub OAuth',
                        'local_export' => 'File Export',
                        'manual_only' => 'Manual Tracking',
                        _ => 'Authorized Sync',
                      },
                      color: AppColors.leetCode,
                      account: leetCodeAccount,
                      isSyncing: _syncingMap['leetcode'] ?? false,
                      onManage: () =>
                          context.push('/settings/platform/leetcode'),
                      onConnect: () =>
                          _openConnectSheet('leetcode', 'LeetCode'),
                      onReconnect: _openLeetCodeGitHubSync,
                      onSync: () => _syncNow('leetcode'),
                      onDisconnect: () => _showDisconnectDialog(
                        context,
                        'leetcode',
                        leetCodeAccount?.username ?? '',
                      ),
                      description: switch (leetCodeAccount?.mode) {
                        'github_oauth' =>
                          'Full accepted history, source code, and notes synced from your GitHub repository.',
                        'local_export' =>
                          'Imported from local JSON/CSV export file with solve dates and code.',
                        'manual_only' =>
                          'Manual solve logging active. Authorize GitHub OAuth or import a file anytime.',
                        _ =>
                          'Sync solutions via authorized GitHub OAuth repo, offline JSON/CSV export, or manual logging.',
                      },
                      extraAction: leetCodeAccount != null
                          ? Wrap(
                              spacing: AppSpacing.sm8,
                              runSpacing: AppSpacing.sm8,
                              children: [
                                AppButton(
                                  text: leetCodeAccount.lastErrorCode ==
                                          'SESSION_EXPIRED'
                                      ? 'Reconnect GitHub'
                                      : 'Sync via GitHub',
                                  variant: AppButtonVariant.outlined,
                                  isFullWidth: false,
                                  icon: Icons.sync_rounded,
                                  onPressed: _openLeetCodeGitHubSync,
                                ),
                                AppButton(
                                  text: 'Import JSON/CSV',
                                  variant: AppButtonVariant.outlined,
                                  isFullWidth: false,
                                  icon: Icons.upload_file_rounded,
                                  onPressed: () async {
                                    await showDialog<bool>(
                                      context: context,
                                      builder: (_) =>
                                          const LeetCodeExportImportDialog(),
                                    );
                                  },
                                ),
                                if (leetCodeAccount.mode != 'manual_only')
                                  AppButton(
                                    text: 'Manual Mode',
                                    variant: AppButtonVariant.text,
                                    isFullWidth: false,
                                    foregroundColor:
                                        AppColors.darkTextSecondary,
                                    onPressed: _switchLeetCodeToManual,
                                  ),
                              ],
                            )
                          : null,
                    ),

                    if (leetCodeAccount != null) ...[
                      const SizedBox(height: AppSpacing.sm8),
                      _buildLeetCodeBreakdownCard(
                        context,
                        leetCodeAccount,
                        ref.watch(allActivitiesStreamProvider).valueOrNull ??
                            const [],
                        ref.watch(practiceEventsStreamProvider).valueOrNull ??
                            const [],
                      ),
                    ],

                    const SizedBox(height: AppSpacing.md16),

                    // Codeforces Card
                    _buildPlatformCard(
                      platform: 'codeforces',
                      title: 'Codeforces',
                      badge: 'Public Handle',
                      color: AppColors.codeforces,
                      account: codeforcesAccount,
                      isSyncing: _syncingMap['codeforces'] ?? false,
                      onManage: () =>
                          context.push('/settings/platform/codeforces'),
                      onConnect: () =>
                          _openConnectSheet('codeforces', 'Codeforces'),
                      onSync: () => _syncNow('codeforces'),
                      onDisconnect: () => _showDisconnectDialog(
                        context,
                        'codeforces',
                        codeforcesAccount?.username ?? '',
                      ),
                      description:
                          'Accepted problem solves, contest ratings & submission tags.',
                    ),

                    const SizedBox(height: AppSpacing.xl24),

                    // 4. Other Practice Profiles
                    Text(
                      'Other Practice Profiles',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs4),
                    Text(
                      'These platforms do not provide public submission APIs. Solutions on these platforms are recorded via manual logging.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm8),

                    _buildTierBCard(
                      platform: 'codechef',
                      title: 'CodeChef',
                      color: AppColors.codeChef,
                      account: codeChefAccount,
                      fallbackSubtitle:
                          'Link profile & log CodeChef solves manually',
                      onTap: () => ManualPlatformConnectDialog.show(
                        context,
                        platform: 'codechef',
                        displayName: 'CodeChef',
                        existingAccount: codeChefAccount,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    _buildTierBCard(
                      platform: 'hackerrank',
                      title: 'HackerRank',
                      color: AppColors.hackerRank,
                      account: hackerRankAccount,
                      fallbackSubtitle:
                          'Link profile & log HackerRank solves manually',
                      onTap: () => ManualPlatformConnectDialog.show(
                        context,
                        platform: 'hackerrank',
                        displayName: 'HackerRank',
                        existingAccount: hackerRankAccount,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    _buildTierBCard(
                      platform: 'geeksforgeeks',
                      title: 'GeeksforGeeks',
                      color: AppColors.geeksForGeeks,
                      fallbackSubtitle: 'Manual log entry & profile link',
                      onTap: () => context.push('/activity/add'),
                    ),
                    const SizedBox(height: AppSpacing.md12),
                    AppButton(
                      text: 'Log a practice session manually',
                      variant: AppButtonVariant.outlined,
                      icon: Icons.edit_note_rounded,
                      foregroundColor: AppColors.primary,
                      borderColor: AppColors.primary,
                      borderRadius: AppRadii.mdBorder,
                      onPressed: () => context.push('/activity/add'),
                    ),
                    const SizedBox(height: AppSpacing.md16),
                    Text(
                      kPlatformTrademarkDisclaimer,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11,
                        color: AppColors.darkTextTertiary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformCard({
    required String platform,
    required String title,
    required String badge,
    required Color color,
    required ConnectedAccountEntry? account,
    required bool isSyncing,
    required VoidCallback onManage,
    required VoidCallback onConnect,
    VoidCallback? onReconnect,
    required VoidCallback onSync,
    required VoidCallback onDisconnect,
    required String description,
    Widget? extraAction,
  }) {
    final entity = PlatformAccountEntity.fromDb(
      platform,
      account,
      isActivelySyncing: isSyncing,
    );
    final isConnected = account != null && entity.isConnected;
    final hasError = entity.lifecycle == PlatformSyncLifecycle.networkError ||
        entity.lifecycle == PlatformSyncLifecycle.syncFailed ||
        entity.lifecycle == PlatformSyncLifecycle.rateLimited;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PlatformLogo(
                platform: platform,
                size: 16,
                boxSize: 30,
              ),
              const SizedBox(width: AppSpacing.sm8),
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.sm8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.darkSurfaceHigh,
                        borderRadius: AppRadii.smBorder,
                        border: Border.all(color: AppColors.darkBorder),
                      ),
                      child: Text(
                        badge,
                        style: AppTypography.codeSmall.copyWith(
                          color: AppColors.darkTextSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: entity.statusColor.withValues(alpha: 0.14),
                  borderRadius: AppRadii.smBorder,
                  border: Border.all(
                    color: entity.statusColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      entity.statusIcon,
                      size: 12,
                      color: entity.statusColor,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        entity.statusLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.codeSmall.copyWith(
                          color: entity.statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm8),
          if (isConnected) ...[
            Text(
              '@${account.username}',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs4),
            Text(
              'Last synced: ${account.lastSyncAt != null ? _formatDateTime(account.lastSyncAt!) : 'Never'} · +${account.lastSyncAddedCount} added',
              style: AppTypography.codeSmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            if (account.lastErrorMessage != null &&
                account.lastErrorMessage!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs4),
              Text(
                account.lastErrorMessage!,
                style: AppTypography.bodySmall.copyWith(
                  color: account.status == 'needs_attention'
                      ? AppColors.error
                      : entity.statusColor,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: isSyncing
                        ? 'Syncing...'
                        : (entity.needsReauth && onReconnect != null
                            ? 'Reconnect'
                            : (hasError ? 'Retry' : 'Manage')),
                    isLoading: isSyncing,
                    icon: entity.needsReauth
                        ? Icons.login_rounded
                        : (hasError
                            ? Icons.refresh_rounded
                            : Icons.tune_rounded),
                    onPressed: isSyncing
                        ? null
                        : (entity.needsReauth && onReconnect != null
                            ? onReconnect
                            : (hasError ? onSync : onManage)),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm8),
                IconButton(
                  icon: const Icon(
                    Icons.sync_rounded,
                    color: AppColors.primary,
                  ),
                  tooltip: 'Sync Now',
                  onPressed: isSyncing ? null : onSync,
                ),
                IconButton(
                  icon: const Icon(
                    Icons.link_off_rounded,
                    color: AppColors.error,
                  ),
                  tooltip: 'Disconnect',
                  onPressed: isSyncing ? null : onDisconnect,
                ),
              ],
            ),
            if (extraAction != null) ...[
              const SizedBox(height: AppSpacing.sm8),
              extraAction,
            ],
          ] else ...[
            Text(
              description,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md12),
            AppButton(
              text: 'Connect $title',
              onPressed: onConnect,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTierBCard({
    required String platform,
    required String title,
    required Color color,
    ConnectedAccountEntry? account,
    required String fallbackSubtitle,
    required VoidCallback onTap,
  }) {
    final entity = PlatformAccountEntity.fromDb(platform, account);
    final isLinked = account != null && entity.isConnected;
    final subtitle = isLinked
        ? '@${account.username} · ${entity.statusLabel}'
        : fallbackSubtitle;

    return AppTapSurface(
      onTap: onTap,
      borderRadius: AppRadii.cardRadius,
      child: AppCard(
        child: Row(
          children: [
            PlatformLogo(platform: platform, size: 18, boxSize: 34),
            const SizedBox(width: AppSpacing.md12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.darkTextPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: entity.statusColor.withValues(alpha: 0.14),
                          borderRadius: AppRadii.smBorder,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              entity.statusIcon,
                              size: 11,
                              color: entity.statusColor,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                entity.statusLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.codeSmall.copyWith(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: entity.statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: isLinked
                          ? AppColors.darkTextSecondary
                          : AppColors.darkTextTertiary,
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
    );
  }

  Widget _buildLeetCodeBreakdownCard(
    BuildContext context,
    ConnectedAccountEntry account,
    List<ActivityEntry> activities,
    List<PracticeEventEntry> practiceEvents,
  ) {
    final lcAttempts = practiceEvents
        .where((e) => e.platform.trim().toLowerCase() == 'leetcode')
        .length;
    final summary = LeetCodeSyncSummary.fromDatabaseRows(
      activities: activities,
      account: account,
      practiceEventCount: lcAttempts,
    );

    Widget statPill(String label, String value, {Color? valueColor}) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm8,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: AppColors.darkBackground,
          borderRadius: AppRadii.smBorder,
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.codeSmall.copyWith(
                fontSize: 10,
                color: AppColors.darkTextTertiary,
              ),
            ),
            Text(
              value,
              style: AppTypography.labelLarge.copyWith(
                color: valueColor ?? AppColors.darkTextPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            summary.buildTruthfulStatusMessage(),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm8),
          Wrap(
            spacing: AppSpacing.sm8,
            runSpacing: AppSpacing.sm8,
            children: [
              statPill('Detected', '${summary.detectedTotal ?? '--'}'),
              statPill('Imported', '${summary.importedUniqueCount}'),
              statPill('Unmatched', '${summary.remainingUnfetchedCount}'),
              statPill('Attempts', '${summary.practiceEventCount}'),
              statPill(
                'With Code',
                '${summary.withSourceCodeCount}',
                valueColor: AppColors.success,
              ),
              statPill(
                'Need Code',
                '${summary.needManualCodeCount}',
                valueColor: summary.needManualCodeCount > 0
                    ? AppColors.warning
                    : AppColors.darkTextPrimary,
              ),
              statPill(
                'Failed',
                '${summary.failedCount}',
                valueColor: summary.failedCount > 0
                    ? AppColors.error
                    : AppColors.darkTextSecondary,
              ),
            ],
          ),
          if (summary.needManualCodeCount > 0) ...[
            const SizedBox(height: AppSpacing.md12),
            AppButton(
              text: 'View Missing Code (${summary.needManualCodeCount})',
              variant: AppButtonVariant.outlined,
              icon: Icons.code_rounded,
              onPressed: () async {
                await showDialog<void>(
                  context: context,
                  builder: (_) => const MissingCodeDialog(),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${_twoDigits(dt.month)}-${_twoDigits(dt.day)} ${_twoDigits(dt.hour)}:${_twoDigits(dt.minute)}';
  }

  String _twoDigits(int n) => n >= 10 ? '$n' : '0$n';
}
