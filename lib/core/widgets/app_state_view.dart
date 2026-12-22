import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

enum AppStateKind {
  noInternet,
  timeout,
  apiUnavailable,
  sessionExpired,
  gitHubFailure,
  leetCodeFailure,
  databaseFailure,
  permissionDenied,
  emptyHistory,
  noConnectedPlatforms,
  noSearchResults,
  unexpected,
  success,
}

/// Consistent, human-readable presentation for error, empty, offline, permission,
/// and success states across CodeOrbit without exposing raw exceptions or traces.
class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.kind,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.compact = false,
  });

  final AppStateKind kind;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final bool compact;

  ({
    IconData icon,
    Color accent,
    String defaultTitle,
    String defaultMessage,
    String defaultActionLabel,
  }) _defaults() {
    return switch (kind) {
      AppStateKind.noInternet => (
          icon: Icons.wifi_off_rounded,
          accent: AppColors.warning,
          defaultTitle: 'No Internet Connection',
          defaultMessage:
              'Your local solves are safe. Reconnect to Wi-Fi or mobile data and try syncing again.',
          defaultActionLabel: 'Retry Sync',
        ),
      AppStateKind.timeout => (
          icon: Icons.hourglass_bottom_rounded,
          accent: AppColors.warning,
          defaultTitle: 'Request Timed Out',
          defaultMessage:
              'The server took too long to respond. Your existing records are unchanged.',
          defaultActionLabel: 'Try Again',
        ),
      AppStateKind.apiUnavailable => (
          icon: Icons.cloud_off_rounded,
          accent: AppColors.warning,
          defaultTitle: 'Service Temporarily Unavailable',
          defaultMessage:
              'The external platform API is temporarily unavailable or rate-limited. Try again in a few moments.',
          defaultActionLabel: 'Retry',
        ),
      AppStateKind.sessionExpired => (
          icon: Icons.lock_clock_rounded,
          accent: AppColors.warning,
          defaultTitle: 'Session Expired',
          defaultMessage:
              'Your session needs to be refreshed. Your already-imported solves remain preserved on this device.',
          defaultActionLabel: 'Reconnect',
        ),
      AppStateKind.gitHubFailure => (
          icon: Icons.merge_type_rounded,
          accent: AppColors.error,
          defaultTitle: 'GitHub Synchronization Failed',
          defaultMessage:
              'Could not reach your GitHub repository right now. Check permissions, repository access, or reconnect.',
          defaultActionLabel: 'Check GitHub',
        ),
      AppStateKind.leetCodeFailure => (
          icon: Icons.code_off_rounded,
          accent: AppColors.error,
          defaultTitle: 'LeetCode Sync Incomplete',
          defaultMessage:
              'Unable to update your LeetCode submissions right now. Your saved history has not been altered.',
          defaultActionLabel: 'Retry LeetCode',
        ),
      AppStateKind.databaseFailure => (
          icon: Icons.storage_rounded,
          accent: AppColors.error,
          defaultTitle: 'Local Storage Read Failed',
          defaultMessage:
              'Unable to read local database records right now. Please retry.',
          defaultActionLabel: 'Reload Data',
        ),
      AppStateKind.permissionDenied => (
          icon: Icons.notifications_paused_outlined,
          accent: AppColors.info,
          defaultTitle: 'Permission Not Granted',
          defaultMessage:
              'You can continue using CodeOrbit normally, or enable this permission in Android Settings anytime.',
          defaultActionLabel: 'Open Settings',
        ),
      AppStateKind.emptyHistory => (
          icon: Icons.history_toggle_off_rounded,
          accent: AppColors.primary,
          defaultTitle: 'No Practice History Yet',
          defaultMessage:
              'Log a problem manually or connect a platform to start tracking your solves.',
          defaultActionLabel: 'Log a Problem',
        ),
      AppStateKind.noConnectedPlatforms => (
          icon: Icons.link_off_rounded,
          accent: AppColors.accent,
          defaultTitle: 'No Platforms Connected',
          defaultMessage:
              'Connect LeetCode, Codeforces, or GitHub whenever you want—CodeOrbit also works 100% offline.',
          defaultActionLabel: 'Connect Account',
        ),
      AppStateKind.noSearchResults => (
          icon: Icons.search_off_rounded,
          accent: AppColors.info,
          defaultTitle: 'No Matching Problems',
          defaultMessage:
              'Try clearing active filters or adjusting your search query.',
          defaultActionLabel: 'Clear Filters',
        ),
      AppStateKind.unexpected => (
          icon: Icons.error_outline_rounded,
          accent: AppColors.error,
          defaultTitle: 'Something Went Wrong',
          defaultMessage:
              'An unexpected issue interrupted this view. Your local practice data remains safe.',
          defaultActionLabel: 'Try Again',
        ),
      AppStateKind.success => (
          icon: Icons.check_circle_outline_rounded,
          accent: AppColors.success,
          defaultTitle: 'All Set',
          defaultMessage: 'Completed cleanly.',
          defaultActionLabel: 'Done',
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final spec = _defaults();
    final reduceMotion = MotionPolicy.resolve(context).reduced;
    final effectiveTitle = title ?? spec.defaultTitle;
    final effectiveMessage = message ?? spec.defaultMessage;
    final effectiveActionLabel = actionLabel ?? spec.defaultActionLabel;

    final content = Container(
      padding: EdgeInsets.all(compact ? AppSpacing.md16 : AppSpacing.lg24),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(
          color: spec.accent.withValues(alpha: 0.28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 46 : 58,
            height: compact ? 46 : 58,
            decoration: BoxDecoration(
              color: spec.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: spec.accent.withValues(alpha: 0.35),
              ),
            ),
            child: Icon(
              spec.icon,
              color: spec.accent,
              size: compact ? 24 : 28,
            ),
          ),
          SizedBox(height: compact ? AppSpacing.sm8 : AppSpacing.md16),
          Text(
            effectiveTitle,
            textAlign: TextAlign.center,
            style: (compact
                    ? AppTypography.headingSmall
                    : AppTypography.headingMedium)
                .copyWith(color: AppColors.darkTextPrimary),
          ),
          const SizedBox(height: AppSpacing.xs4 + 2),
          Text(
            effectiveMessage,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.darkTextSecondary,
              height: 1.45,
            ),
          ),
          if (onAction != null || onSecondaryAction != null) ...[
            const SizedBox(height: AppSpacing.md16),
            Wrap(
              spacing: AppSpacing.sm8,
              runSpacing: AppSpacing.sm8,
              alignment: WrapAlignment.center,
              children: [
                if (onAction != null)
                  AppButton(
                    text: effectiveActionLabel,
                    isFullWidth: false,
                    variant: AppButtonVariant.outlined,
                    foregroundColor: spec.accent,
                    borderColor: spec.accent.withValues(alpha: 0.5),
                    onPressed: onAction,
                  ),
                if (onSecondaryAction != null && secondaryActionLabel != null)
                  AppButton(
                    text: secondaryActionLabel!,
                    isFullWidth: false,
                    variant: AppButtonVariant.text,
                    foregroundColor: AppColors.darkTextSecondary,
                    onPressed: onSecondaryAction,
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    return Semantics(
      container: true,
      label: '$effectiveTitle. $effectiveMessage',
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AppSpacing.md12 : AppSpacing.lg20,
            vertical: compact ? AppSpacing.sm8 : AppSpacing.md16,
          ),
          child: reduceMotion
              ? content
              : TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, child) => Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, (1 - t) * 8),
                      child: child,
                    ),
                  ),
                  child: content,
                ),
        ),
      ),
    );
  }
}
