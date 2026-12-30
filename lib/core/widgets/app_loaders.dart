import 'dart:async';

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/thinking_orb.dart';
import 'package:flutter/material.dart';

/// Unified 8-pattern loading system for CodeOrbit:
/// 1. [OrbitSpinnerLoader]
/// 2. Screen skeletons (`SkeletonPulseScope` / `SkeletonContainer`)
/// 3. [OrbitProgressLoader]
/// 4. [OrbitPulsePill]
/// 5. [OrbitBlockingOverlay]
/// 6. [AppButton] loading state
/// 7. [OrbitPaginationFooter]
/// 8. [ThinkingOrbLoader]

/// 1. Compact spinner loader with optional accessible caption.
class OrbitSpinnerLoader extends StatelessWidget {
  const OrbitSpinnerLoader({
    super.key,
    this.size = 24,
    this.strokeWidth = 2.5,
    this.color = AppColors.primary,
    this.label,
  });

  final double size;
  final double strokeWidth;
  final Color color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final spinner = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        color: color,
      ),
    );
    if (label == null || label!.trim().isEmpty) return spinner;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        spinner,
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            label!,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// 3. Honest progress bar loader (determinate only with real counts, never fake %).
class OrbitProgressLoader extends StatelessWidget {
  const OrbitProgressLoader({
    super.key,
    required this.message,
    this.processed,
    this.total,
    this.onCancel,
    this.orbState = ThinkingOrbState.working,
  });

  final String message;
  final int? processed;
  final int? total;
  final VoidCallback? onCancel;
  final ThinkingOrbState orbState;

  @override
  Widget build(BuildContext context) {
    final hasKnownProgress =
        processed != null && total != null && total! > 0 && processed! >= 0;
    final ratio =
        hasKnownProgress ? (processed! / total!).clamp(0.0, 1.0) : null;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.goldBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ThinkingOrb(state: orbState, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (hasKnownProgress)
                Text(
                  '$processed / $total',
                  style: AppTypography.codeSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 5,
              backgroundColor: AppColors.darkBorderSubtle,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          if (onCancel != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton(
                text: 'Cancel',
                variant: AppButtonVariant.text,
                isFullWidth: false,
                height: 36,
                foregroundColor: AppColors.darkTextSecondary,
                onPressed: onCancel,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 4. Subtle pulsing inline pill indicator for non-blocking background activity.
class OrbitPulsePill extends StatefulWidget {
  const OrbitPulsePill({
    super.key,
    required this.label,
    this.color = AppColors.primary,
  });

  final String label;
  final Color color;

  @override
  State<OrbitPulsePill> createState() => _OrbitPulsePillState();
}

class _OrbitPulsePillState extends State<OrbitPulsePill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MotionPolicy.resolve(context).reduced) {
      _controller.stop();
      _controller.value = 0.7;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: widget.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (_, __) => Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(
                  alpha: 0.4 + 0.6 * _controller.value,
                ),
              ),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: widget.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// 5. Full-screen blocking modal loader with ThinkingOrb and optional cancellation.
class OrbitBlockingOverlay extends StatelessWidget {
  const OrbitBlockingOverlay({
    super.key,
    required this.message,
    this.subtitle,
    this.state = ThinkingOrbState.working,
    this.onCancel,
  });

  final String message;
  final String? subtitle;
  final ThinkingOrbState state;
  final VoidCallback? onCancel;

  static Future<T> run<T>(
    BuildContext context, {
    required String message,
    String? subtitle,
    ThinkingOrbState state = ThinkingOrbState.working,
    required Future<T> Function() action,
  }) async {
    final completer = Completer<void>();
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: OrbitBlockingOverlay(
            message: message,
            subtitle: subtitle,
            state: state,
          ),
        ),
      ),
    );
    try {
      return await action();
    } finally {
      if (!completer.isCompleted && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        completer.complete();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(AppSpacing.lg24),
          padding: const EdgeInsets.all(AppSpacing.lg24),
          constraints: const BoxConstraints(maxWidth: 320),
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: AppRadii.cardRadius,
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ThinkingOrb(state: state, size: 64),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                ),
              ],
              if (onCancel != null) ...[
                const SizedBox(height: 12),
                AppButton(
                  text: 'Cancel',
                  variant: AppButtonVariant.text,
                  isFullWidth: false,
                  onPressed: onCancel,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 7. Pagination footer loader for History & infinite scroll lists.
class OrbitPaginationFooter extends StatelessWidget {
  const OrbitPaginationFooter({
    super.key,
    required this.isLoading,
    this.hasMore = false,
    this.errorMessage,
    this.onRetry,
  });

  final bool isLoading;
  final bool hasMore;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                errorMessage!,
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
              if (onRetry != null)
                AppButton(
                  text: 'Retry',
                  variant: AppButtonVariant.text,
                  isFullWidth: false,
                  onPressed: onRetry,
                ),
            ],
          ),
        ),
      );
    }
    if (!isLoading) return const SizedBox.shrink();
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ThinkingOrb(state: ThinkingOrbState.searching, size: 24),
            SizedBox(width: 10),
            Text(
              'Loading more solves...',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                color: AppColors.darkTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 8. Contextual ThinkingOrb loader card for auth, sync, and PDF generation.
class ThinkingOrbLoader extends StatelessWidget {
  const ThinkingOrbLoader({
    super.key,
    required this.state,
    this.message,
    this.size = 56,
  });

  final ThinkingOrbState state;
  final String? message;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ThinkingOrb(
      state: state,
      size: size,
      label: message,
    );
  }
}
