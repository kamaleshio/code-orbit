import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/core/utils/url_validator.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/platform_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/domain/platform_sync_state.dart';
import 'package:codeorbit/features/integrations/presentation/connect_account_sheet.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_login_webview.dart';
import 'package:codeorbit/features/integrations/presentation/manual_platform_connect_dialog.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Dedicated per-platform management screen showing account status, capabilities,
/// remote rating/rank, sync controls, recent history, errors, and disconnect options.
class PlatformDetailScreen extends ConsumerStatefulWidget {
  const PlatformDetailScreen({
    super.key,
    required this.platform,
  });

  final String platform;

  @override
  ConsumerState<PlatformDetailScreen> createState() =>
      _PlatformDetailScreenState();
}

class _PlatformDetailScreenState extends ConsumerState<PlatformDetailScreen> {
  bool _isSyncing = false;
  SyncProgress? _progress;

  String get _normalizedPlatform => widget.platform.trim().toLowerCase();

  String? _profileUrl(String username) {
    final encoded = Uri.encodeComponent(username.trim());
    if (encoded.isEmpty) return null;
    return switch (_normalizedPlatform) {
      'leetcode' => 'https://leetcode.com/u/$encoded/',
      'codeforces' => 'https://codeforces.com/profile/$encoded',
      'codechef' => 'https://www.codechef.com/users/$encoded',
      'hackerrank' => 'https://www.hackerrank.com/profile/$encoded',
      _ => null,
    };
  }

  Future<void> _syncNow({bool forceFullSync = false}) async {
    if (_isSyncing) return;
    setState(() {
      _isSyncing = true;
      _progress = null;
    });
    try {
      final res = await ref.read(syncEngineProvider).syncAccount(
            platform: _normalizedPlatform,
            forceFullSync: forceFullSync,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      if (!mounted) return;
      ref.invalidate(connectedAccountsStreamProvider);
      ref.invalidate(allActivitiesStreamProvider);
      ref.invalidate(platformMetadataProvider(_normalizedPlatform));
      if (res.success) {
        AppSnackbar.showSuccess(
          context,
          '${PlatformAccountEntity.displayNameFor(_normalizedPlatform)} synced (+${res.importedCount} new solves).',
        );
      } else {
        AppSnackbar.showError(
          context,
          res.error ?? 'Could not complete sync.',
          actionLabel: 'Retry',
          onAction: () => _syncNow(forceFullSync: forceFullSync),
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'Network error during sync. Please check your connection.',
          actionLabel: 'Retry',
          onAction: () => _syncNow(forceFullSync: forceFullSync),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _progress = null;
        });
      }
    }
  }

  Future<void> _openConnectFlow(ConnectedAccountEntry? account) async {
    final displayName =
        PlatformAccountEntity.displayNameFor(_normalizedPlatform);
    if (_normalizedPlatform == 'leetcode') {
      if (account?.lastErrorCode == 'SESSION_EXPIRED' ||
          account?.mode == 'authenticated') {
        await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => const LeetCodeLoginWebView(),
          ),
        );
      } else {
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => ConnectAccountSheet(
            platform: _normalizedPlatform,
            displayName: displayName,
          ),
        );
      }
    } else if (_normalizedPlatform == 'codeforces') {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ConnectAccountSheet(
          platform: _normalizedPlatform,
          displayName: displayName,
        ),
      );
    } else {
      await ManualPlatformConnectDialog.show(
        context,
        platform: _normalizedPlatform,
        displayName: displayName,
        existingAccount: account,
      );
    }
    if (mounted) {
      ref.invalidate(connectedAccountsStreamProvider);
      ref.invalidate(platformMetadataProvider(_normalizedPlatform));
    }
  }

  Future<void> _disconnectAccount(ConnectedAccountEntry account) async {
    var deleteImported = false;
    final displayName =
        PlatformAccountEntity.displayNameFor(_normalizedPlatform);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.darkSurface,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.cardRadius,
            side: BorderSide(color: AppColors.darkBorder),
          ),
          title: const Text('Disconnect this platform?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your existing imported solves and local practice history will remain on this device. Future synchronization for this account will stop.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: deleteImported,
                activeColor: AppColors.error,
                title: Text(
                  'Also remove imported $displayName solves',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onChanged: (v) =>
                    setDialogState(() => deleteImported = v ?? false),
              ),
            ],
          ),
          actions: [
            AppButton(
              text: 'Cancel',
              variant: AppButtonVariant.text,
              isFullWidth: false,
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
        ),
      ),
    );

    if ((confirmed ?? false) && mounted) {
      await ref.read(syncEngineProvider).disconnectAccount(
            platform: _normalizedPlatform,
            deleteImportedData: deleteImported,
          );
      ref.invalidate(connectedAccountsStreamProvider);
      ref.invalidate(allActivitiesStreamProvider);
      if (mounted) {
        AppSnackbar.showInfo(context, 'Disconnected $displayName.');
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts =
        ref.watch(connectedAccountsStreamProvider).valueOrNull ?? const [];
    final activities =
        ref.watch(allActivitiesStreamProvider).valueOrNull ?? const [];
    final meta =
        ref.watch(platformMetadataProvider(_normalizedPlatform)).valueOrNull;

    ConnectedAccountEntry? account;
    for (final a in accounts) {
      if (a.platform.trim().toLowerCase() == _normalizedPlatform) {
        account = a;
        break;
      }
    }

    final entity = PlatformAccountEntity.fromDb(
      _normalizedPlatform,
      account,
      isActivelySyncing: _isSyncing,
    );

    final platformActivities = activities
        .where((a) => a.platform.trim().toLowerCase() == _normalizedPlatform)
        .toList();

    final profileUrl =
        entity.username != null ? _profileUrl(entity.username!) : null;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        title: Text(entity.displayName),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () =>
                account != null ? _syncNow() : _openConnectFlow(null),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          PlatformLogo(
                            platform: _normalizedPlatform,
                            size: 28,
                            boxSize: 48,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entity.displayName,
                                  style: AppTypography.headingMedium.copyWith(
                                    color: AppColors.darkTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  entity.isConnected
                                      ? '@${entity.username}'
                                      : 'No handle connected',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.darkTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: entity.statusColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color:
                                    entity.statusColor.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  entity.statusIcon,
                                  size: 13,
                                  color: entity.statusColor,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  entity.statusLabel,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: entity.statusColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        entity.capabilityNote,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Stats & Metadata Card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tracked Overview',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.darkTextPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          _StatTile(
                            label: 'Local Solves',
                            value: '${platformActivities.length}',
                          ),
                          if (account?.platformTotalSolved != null)
                            _StatTile(
                              label: 'Remote Solved',
                              value: '${account!.platformTotalSolved}',
                            ),
                          if (meta?.rating != null)
                            _StatTile(
                              label: 'Rating / Level',
                              value: '${meta!.rating}',
                            ),
                          if (meta?.rank != null && meta!.rank!.isNotEmpty)
                            _StatTile(
                              label: 'Rank / Tier',
                              value: meta.rank!,
                            ),
                        ],
                      ),
                      if (account?.lastSyncAt != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Last synced: ${DateFormatter.formatFull(account!.lastSyncAt!.toLocal())} at ${DateFormatter.formatTime(account.lastSyncAt!.toLocal())} (+${account.lastSyncAddedCount} added)',
                          style: AppTypography.codeSmall.copyWith(
                            color: AppColors.darkTextTertiary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                if (account?.lastErrorMessage != null &&
                    account!.lastErrorMessage!.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: entity.statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: entity.statusColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          entity.needsReauth
                              ? Icons.lock_clock_outlined
                              : Icons.info_outline_rounded,
                          color: entity.statusColor,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            account.lastErrorMessage!,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.darkTextPrimary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (_isSyncing && _progress != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.goldBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _progress!.message ?? 'Syncing...',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: _progress!.totalItems > 0
                              ? (_progress!.itemsProcessed /
                                      _progress!.totalItems)
                                  .clamp(0.0, 1.0)
                              : null,
                          color: AppColors.primary,
                          backgroundColor: AppColors.darkBorder,
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Primary Actions
                if (account == null) ...[
                  AppButton(
                    text: 'Connect ${entity.displayName}',
                    icon: Icons.link_rounded,
                    onPressed: () => _openConnectFlow(null),
                  ),
                ] else ...[
                  if (entity.needsReauth && _normalizedPlatform == 'leetcode')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppButton(
                        text: 'Sign in to LeetCode',
                        icon: Icons.login_rounded,
                        onPressed: () => _openConnectFlow(account),
                      ),
                    ),
                  AppButton(
                    text: _isSyncing ? 'Syncing...' : 'Sync Now',
                    icon: Icons.sync_rounded,
                    isLoading: _isSyncing,
                    onPressed: _isSyncing ? null : _syncNow,
                  ),
                  const SizedBox(height: 10),
                  if (_normalizedPlatform == 'leetcode' &&
                      account.mode == 'authenticated') ...[
                    AppButton(
                      text: 'Re-run Full History Reconciliation',
                      variant: AppButtonVariant.outlined,
                      isLoading: _isSyncing,
                      onPressed: _isSyncing
                          ? null
                          : () => _syncNow(forceFullSync: true),
                    ),
                    const SizedBox(height: 10),
                  ] else if (_normalizedPlatform == 'leetcode') ...[
                    AppButton(
                      text: 'Upgrade to Full WebView Sign-In',
                      variant: AppButtonVariant.outlined,
                      icon: Icons.login_rounded,
                      onPressed: () async {
                        await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => const LeetCodeLoginWebView(),
                          ),
                        );
                        if (mounted) {
                          ref.invalidate(connectedAccountsStreamProvider);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      if (profileUrl != null)
                        Expanded(
                          child: AppButton(
                            text: 'View Profile',
                            variant: AppButtonVariant.outlined,
                            icon: Icons.open_in_new_rounded,
                            onPressed: () =>
                                UrlValidator.launchWebUrl(context, profileUrl),
                          ),
                        ),
                      if (profileUrl != null) const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          text: 'Log Solve',
                          variant: AppButtonVariant.outlined,
                          icon: Icons.add_rounded,
                          onPressed: () => context.push('/activity/add'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    text: 'Disconnect ${entity.displayName}',
                    variant: AppButtonVariant.danger,
                    icon: Icons.link_off_rounded,
                    onPressed:
                        _isSyncing ? null : () => _disconnectAccount(account!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 112),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              color: AppColors.darkTextTertiary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
