import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/integrations/presentation/connect_account_sheet.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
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
    setState(() => _syncingMap[platform] = true);
    await Haptics.selectionClick();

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
            'Sync failed for $platform: ${result.error}',
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _syncingMap[platform] = false);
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
                'Disconnect $platform?',
                style: AppTypography.headingMedium.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Are you sure you want to disconnect @$username? Sync will stop.',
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
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(
                    'Cancel',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(
                    'Disconnect',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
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
          'Connected Accounts',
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
            loading: () => const Center(child: OrbitLoader(size: 48)),
            error: (err, _) => Center(
              child: Text(
                'Error loading accounts: $err',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
            data: (accounts) {
              ConnectedAccountEntry? leetCodeAccount;
              ConnectedAccountEntry? codeforcesAccount;
              ConnectedAccountEntry? errorAccount;

              for (final a in accounts) {
                if (a.platform == 'leetcode') leetCodeAccount = a;
                if (a.platform == 'codeforces') codeforcesAccount = a;
                if (a.status == 'needs_attention') errorAccount = a;
              }

              return ListView(
                padding: AppSpacing.pagePadding,
                children: [
                  // 1. Sync Banner if attention needed
                  if (errorAccount != null)
                    SyncStatusBanner(
                      isError: true,
                      message:
                          '${errorAccount.platform} sync failed: ${errorAccount.lastErrorMessage ?? 'Network error'}.',
                      actionLabel: 'Retry',
                      onAction: () => _syncNow(errorAccount!.platform),
                    ),

                  // 2. GitHub Auto-Push Target Banner (Prompt Item 1)
                  InkWell(
                    onTap: () => context.push('/settings/github-repo'),
                    borderRadius: AppRadii.cardRadius,
                    child: AppCard(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.sm8),
                            decoration: BoxDecoration(
                              color: AppColors.darkSurfaceHigh,
                              borderRadius: AppRadii.smBorder,
                            ),
                            child: const Icon(
                              Icons.cloud_upload_outlined,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'GitHub Repository Target',
                                  style: AppTypography.labelLarge.copyWith(
                                    color: AppColors.darkTextPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs4),
                                Text(
                                  'Auto-push solutions with sketches & notes',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.darkTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl24),

                  // 3. Platform Sync Section
                  Text(
                    'Sync Platforms',
                    style: AppTypography.headingSmall.copyWith(
                      color: AppColors.darkTextPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm8),

                  // LeetCode Card
                  _buildPlatformCard(
                    title: 'LeetCode',
                    badge: leetCodeAccount?.mode == 'authenticated'
                        ? 'Session Token'
                        : 'Public Profile',
                    color: AppColors.leetCode,
                    account: leetCodeAccount,
                    isSyncing: _syncingMap['leetcode'] ?? false,
                    onConnect: () => _openConnectSheet('leetcode', 'LeetCode'),
                    onSync: () => _syncNow('leetcode'),
                    onDisconnect: () => _showDisconnectDialog(
                      context,
                      'leetcode',
                      leetCodeAccount?.username ?? '',
                    ),
                    description: leetCodeAccount?.mode == 'authenticated'
                        ? 'Full accepted history, source code, percentiles & GitHub push enabled.'
                        : 'Public totals, difficulty breakdown, calendar & recent accepted solves.',
                  ),

                  const SizedBox(height: AppSpacing.md16),

                  // Codeforces Card
                  _buildPlatformCard(
                    title: 'Codeforces',
                    badge: 'Public Handle',
                    color: AppColors.codeforces,
                    account: codeforcesAccount,
                    isSyncing: _syncingMap['codeforces'] ?? false,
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
                    title: 'HackerRank',
                    color: AppColors.hackerRank,
                    subtitle: 'Manual log entry & profile link',
                  ),
                  const SizedBox(height: AppSpacing.sm8),
                  _buildTierBCard(
                    title: 'CodeChef',
                    color: AppColors.codeChef,
                    subtitle: 'Manual log entry & profile link',
                  ),
                  const SizedBox(height: AppSpacing.sm8),
                  _buildTierBCard(
                    title: 'GeeksforGeeks',
                    color: AppColors.geeksForGeeks,
                    subtitle: 'Manual log entry & profile link',
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      minimumSize: const Size(double.infinity, 48),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.mdBorder,
                      ),
                    ),
                    icon: const Icon(Icons.edit_note_rounded, size: 20),
                    label: const Text('Log a practice session manually'),
                    onPressed: () => context.push('/activity/add'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformCard({
    required String title,
    required String badge,
    required Color color,
    required ConnectedAccountEntry? account,
    required bool isSyncing,
    required VoidCallback onConnect,
    required VoidCallback onSync,
    required VoidCallback onDisconnect,
    required String description,
  }) {
    final isConnected = account != null;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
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
              if (isConnected) ...[
                const SizedBox(width: AppSpacing.xs4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.15),
                    borderRadius: AppRadii.smBorder,
                  ),
                  child: Text(
                    'CONNECTED',
                    style: AppTypography.codeSmall.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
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
                      : AppColors.warning,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: isSyncing ? 'Syncing...' : 'Sync Now',
                    isLoading: isSyncing,
                    icon: Icons.sync,
                    onPressed: isSyncing ? null : onSync,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm8),
                IconButton(
                  icon: const Icon(
                    Icons.link_off_rounded,
                    color: AppColors.error,
                  ),
                  tooltip: 'Disconnect',
                  onPressed: onDisconnect,
                ),
              ],
            ),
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
    required String title,
    required Color color,
    required String subtitle,
  }) {
    return InkWell(
      onTap: () => context.push('/activity/add'),
      borderRadius: AppRadii.cardRadius,
      child: AppCard(
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.md12),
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
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextTertiary,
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

  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${_twoDigits(dt.month)}-${_twoDigits(dt.day)} ${_twoDigits(dt.hour)}:${_twoDigits(dt.minute)}';
  }

  String _twoDigits(int n) => n >= 10 ? '$n' : '0$n';
}
