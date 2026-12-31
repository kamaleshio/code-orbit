import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/thinking_orb.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_sync_summary.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:flutter/material.dart';

/// Explicit UI lifecycle states rendered on the Dashboard LeetCode Sync Card.
enum DashboardLeetCodeCardState {
  notConnected,
  authPending,
  connected,
  syncing,
  completed,
  partiallySynced,
  authExpired,
  networkError,
  syncFailed,
}

/// Cohesive status, progress, and health card for LeetCode synchronization.
class LeetCodeSyncStatusCard extends StatelessWidget {
  const LeetCodeSyncStatusCard({
    super.key,
    required this.account,
    required this.summary,
    required this.bgImport,
    this.gitHubReconnectRequired = false,
    this.repoLabel,
    this.onSyncNow,
    this.onReconnect,
    this.onCancelSync,
    this.onImportFile,
    this.onViewMissingCode,
    this.onDismiss,
  });

  final ConnectedAccountEntry? account;
  final LeetCodeSyncSummary summary;
  final BackgroundImportState bgImport;
  final bool gitHubReconnectRequired;
  final String? repoLabel;
  final VoidCallback? onSyncNow;
  final VoidCallback? onReconnect;
  final VoidCallback? onCancelSync;
  final VoidCallback? onImportFile;
  final VoidCallback? onViewMissingCode;
  final VoidCallback? onDismiss;

  DashboardLeetCodeCardState resolveCardState() {
    if (bgImport.isRunning) {
      return DashboardLeetCodeCardState.syncing;
    }
    if (bgImport.error != null && bgImport.error!.trim().isNotEmpty) {
      final lower = bgImport.error!.toLowerCase();
      if (lower.contains('expired') ||
          lower.contains('revoked') ||
          lower.contains('authorize')) {
        return DashboardLeetCodeCardState.authExpired;
      }
      if (lower.contains('internet') ||
          lower.contains('network') ||
          lower.contains('timed out') ||
          lower.contains('offline')) {
        return DashboardLeetCodeCardState.networkError;
      }
      return DashboardLeetCodeCardState.syncFailed;
    }

    final acct = account;
    if (acct == null) {
      return DashboardLeetCodeCardState.notConnected;
    }

    final status = acct.status.trim().toLowerCase();
    final err = acct.lastErrorCode?.trim().toUpperCase() ?? '';
    final isGitHubMode =
        acct.mode.toLowerCase() == 'github_oauth' || acct.mode == 'github';

    if (err == 'SESSION_EXPIRED' ||
        status == 'session_expired' ||
        err == 'AUTH_FAILED' ||
        status == 'auth_failed' ||
        (isGitHubMode && gitHubReconnectRequired)) {
      return DashboardLeetCodeCardState.authExpired;
    }
    if (status == 'authenticating' || status == 'validating') {
      return DashboardLeetCodeCardState.authPending;
    }
    if (status == 'syncing') {
      return DashboardLeetCodeCardState.syncing;
    }
    if (err == 'NETWORK_ERROR' || status == 'network_error') {
      return DashboardLeetCodeCardState.networkError;
    }
    if (err == 'SYNC_FAILED' || status == 'sync_failed' || status == 'error') {
      return DashboardLeetCodeCardState.syncFailed;
    }
    if (err == 'PARTIAL_SYNC' ||
        status == 'partial_sync' ||
        err == 'RATE_LIMITED' ||
        status == 'rate_limited') {
      return DashboardLeetCodeCardState.partiallySynced;
    }
    if (status == 'connected' && acct.lastSyncAt == null) {
      return DashboardLeetCodeCardState.connected;
    }
    if (isGitHubMode && summary.remainingUnfetchedCount > 0) {
      return DashboardLeetCodeCardState.partiallySynced;
    }
    if (status == 'synced' ||
        acct.lastSyncAt != null ||
        acct.mode == 'local_export') {
      return DashboardLeetCodeCardState.completed;
    }
    if (status == 'connected' || status == 'manual_only') {
      return DashboardLeetCodeCardState.connected;
    }
    return DashboardLeetCodeCardState.connected;
  }

  String _stateTitle(DashboardLeetCodeCardState cardState) {
    return switch (cardState) {
      DashboardLeetCodeCardState.notConnected => 'Not connected',
      DashboardLeetCodeCardState.authPending => 'Authentication pending',
      DashboardLeetCodeCardState.connected => 'Account connected',
      DashboardLeetCodeCardState.syncing => 'Initial synchronization running',
      DashboardLeetCodeCardState.completed => 'Synchronization completed',
      DashboardLeetCodeCardState.partiallySynced => 'Partially synchronized',
      DashboardLeetCodeCardState.authExpired => 'Authentication expired',
      DashboardLeetCodeCardState.networkError => 'Network error',
      DashboardLeetCodeCardState.syncFailed => 'Synchronization failed',
    };
  }

  Color _accentColor(DashboardLeetCodeCardState cardState) {
    return switch (cardState) {
      DashboardLeetCodeCardState.notConnected => AppColors.darkTextSecondary,
      DashboardLeetCodeCardState.authPending ||
      DashboardLeetCodeCardState.syncing =>
        AppColors.primary,
      DashboardLeetCodeCardState.connected ||
      DashboardLeetCodeCardState.completed =>
        AppColors.success,
      DashboardLeetCodeCardState.partiallySynced ||
      DashboardLeetCodeCardState.authExpired =>
        AppColors.warning,
      DashboardLeetCodeCardState.networkError ||
      DashboardLeetCodeCardState.syncFailed =>
        AppColors.error,
    };
  }

  IconData _stateIcon(DashboardLeetCodeCardState cardState) {
    return switch (cardState) {
      DashboardLeetCodeCardState.notConnected => Icons.link_off_rounded,
      DashboardLeetCodeCardState.authPending => Icons.hourglass_top_rounded,
      DashboardLeetCodeCardState.connected =>
        Icons.check_circle_outline_rounded,
      DashboardLeetCodeCardState.syncing => Icons.sync_rounded,
      DashboardLeetCodeCardState.completed => Icons.verified_outlined,
      DashboardLeetCodeCardState.partiallySynced => Icons.timelapse_rounded,
      DashboardLeetCodeCardState.authExpired => Icons.lock_clock_outlined,
      DashboardLeetCodeCardState.networkError => Icons.wifi_off_rounded,
      DashboardLeetCodeCardState.syncFailed => Icons.error_outline_rounded,
    };
  }

  String _formatTimestamp(DateTime dt) {
    String two(int n) => n >= 10 ? '$n' : '0$n';
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final cardState = resolveCardState();
    final accent = _accentColor(cardState);
    final isRunning = cardState == DashboardLeetCodeCardState.syncing;
    final progressValue = isRunning
        ? bgImport.progressFraction
        : (cardState == DashboardLeetCodeCardState.partiallySynced
            ? summary.syncProgressFraction
            : null);

    final acct = account;
    final subtitleText = switch (cardState) {
      DashboardLeetCodeCardState.syncing =>
        bgImport.message ?? 'Importing accepted solutions and source code...',
      DashboardLeetCodeCardState.authExpired =>
        'GitHub OAuth authorization expired. Reconnect GitHub to resume syncing. Existing solves remain saved on-device.',
      DashboardLeetCodeCardState.networkError => bgImport.error ??
          acct?.lastErrorMessage ??
          'Cannot reach GitHub right now. Saved solves are preserved.',
      DashboardLeetCodeCardState.syncFailed => bgImport.error ??
          acct?.lastErrorMessage ??
          'Synchronization did not complete. Retry to import remaining items.',
      DashboardLeetCodeCardState.partiallySynced =>
        acct?.lastErrorMessage ?? summary.buildTruthfulStatusMessage(),
      DashboardLeetCodeCardState.notConnected =>
        'Connect via GitHub OAuth or import a JSON/CSV export to populate your history.',
      DashboardLeetCodeCardState.authPending =>
        'Complete GitHub authorization to begin syncing your solutions.',
      _ => summary.buildTruthfulStatusMessage(),
    };

    final metaParts = <String>[];
    if (acct != null && acct.username.trim().isNotEmpty) {
      metaParts.add('@${acct.username}');
    }
    if (repoLabel != null && repoLabel!.trim().isNotEmpty) {
      metaParts.add(repoLabel!);
    }
    if (acct?.lastSyncAt != null) {
      metaParts.add('Last sync ${_formatTimestamp(acct!.lastSyncAt!)}');
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accent.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isRunning)
                const ThinkingOrb(state: ThinkingOrbState.searching, size: 20)
              else
                Icon(_stateIcon(cardState), color: accent, size: 20),
              const SizedBox(width: AppSpacing.sm8),
              Expanded(
                child: Text(
                  'LeetCode Sync • ${_stateTitle(cardState)}',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (onDismiss != null &&
                  !isRunning &&
                  cardState != DashboardLeetCodeCardState.authExpired &&
                  cardState != DashboardLeetCodeCardState.syncFailed)
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  tooltip: 'Dismiss',
                  visualDensity: VisualDensity.compact,
                  color: AppColors.darkTextTertiary,
                  onPressed: onDismiss,
                ),
            ],
          ),
          if (metaParts.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              metaParts.join(' · '),
              style: AppTypography.codeSmall.copyWith(
                color: AppColors.darkTextTertiary,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            subtitleText,
            style: AppTypography.bodySmall.copyWith(
              color: cardState == DashboardLeetCodeCardState.syncFailed ||
                      cardState == DashboardLeetCodeCardState.networkError
                  ? AppColors.error
                  : AppColors.darkTextSecondary,
            ),
          ),
          if (progressValue != null || isRunning) ...[
            const SizedBox(height: AppSpacing.sm8),
            ClipRRect(
              borderRadius: AppRadii.fullBorder,
              child: LinearProgressIndicator(
                value: progressValue,
                backgroundColor: AppColors.darkSurfaceHigh,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
                minHeight: 5,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm8),
          Text(
            'Unique: ${summary.importedUniqueCount}'
            '${summary.detectedTotal != null ? '/${summary.detectedTotal}' : ''}'
            ' • With code: ${summary.withSourceCodeCount}'
            ' • Need code: ${summary.needManualCodeCount}'
            ' • Failed: ${summary.failedCount}',
            style: AppTypography.codeSmall.copyWith(
              color: AppColors.darkTextTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.md12),
          Wrap(
            spacing: AppSpacing.sm8,
            runSpacing: AppSpacing.xs4,
            children: [
              if (isRunning && onCancelSync != null)
                AppButton(
                  text: 'Cancel Sync',
                  variant: AppButtonVariant.outlined,
                  isFullWidth: false,
                  foregroundColor: AppColors.warning,
                  borderColor: AppColors.warning,
                  onPressed: onCancelSync,
                ),
              if (!isRunning &&
                  (cardState == DashboardLeetCodeCardState.authExpired ||
                      cardState == DashboardLeetCodeCardState.notConnected ||
                      cardState == DashboardLeetCodeCardState.authPending) &&
                  onReconnect != null)
                AppButton(
                  text: cardState == DashboardLeetCodeCardState.authExpired
                      ? 'Reconnect GitHub'
                      : 'Authorize GitHub Sync',
                  isFullWidth: false,
                  icon: Icons.login_rounded,
                  onPressed: onReconnect,
                ),
              if (!isRunning &&
                  (cardState == DashboardLeetCodeCardState.networkError ||
                      cardState == DashboardLeetCodeCardState.syncFailed ||
                      cardState == DashboardLeetCodeCardState.partiallySynced ||
                      cardState == DashboardLeetCodeCardState.connected ||
                      cardState == DashboardLeetCodeCardState.completed) &&
                  onSyncNow != null)
                AppButton(
                  text: (cardState == DashboardLeetCodeCardState.networkError ||
                          cardState == DashboardLeetCodeCardState.syncFailed)
                      ? 'Retry Sync'
                      : 'Sync Now',
                  variant: cardState == DashboardLeetCodeCardState.completed
                      ? AppButtonVariant.outlined
                      : AppButtonVariant.primary,
                  isFullWidth: false,
                  icon: Icons.sync_rounded,
                  onPressed: onSyncNow,
                ),
              if (!isRunning && onImportFile != null)
                AppButton(
                  text: 'Import JSON / CSV',
                  variant: AppButtonVariant.text,
                  isFullWidth: false,
                  foregroundColor: AppColors.primary,
                  onPressed: onImportFile,
                ),
              if (!isRunning &&
                  summary.needManualCodeCount > 0 &&
                  onViewMissingCode != null)
                AppButton(
                  text: 'Missing code (${summary.needManualCodeCount})',
                  variant: AppButtonVariant.text,
                  isFullWidth: false,
                  foregroundColor: AppColors.warning,
                  onPressed: onViewMissingCode,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
