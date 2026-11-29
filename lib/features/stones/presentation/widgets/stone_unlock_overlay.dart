import 'dart:async';
import 'dart:math' as math;

import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_unlock_painters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Full-screen 3.2s skippable slot-in unlock animation tailored per Stone.
class StoneUnlockOverlay extends ConsumerStatefulWidget {
  const StoneUnlockOverlay({
    required this.evaluation,
    this.onShare,
    super.key,
  });

  final StoneEvaluation evaluation;
  final VoidCallback? onShare;

  static Future<void> show(
    BuildContext context, {
    required StoneEvaluation evaluation,
    VoidCallback? onShare,
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: '${evaluation.definition.name} Unlocked',
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (_, __, ___) => StoneUnlockOverlay(
        evaluation: evaluation,
        onShare: onShare,
      ),
    );
  }

  @override
  ConsumerState<StoneUnlockOverlay> createState() => _StoneUnlockOverlayState();
}

class _StoneUnlockOverlayState extends ConsumerState<StoneUnlockOverlay>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _reduceMotion = false;
  bool _initialized = false;
  int _lastHapticStep = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final profile = ref.read(userProfileProvider);
    final sysReduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _reduceMotion = profile.reduceMotion || sysReduce;

    _controller = AnimationController(
      vsync: this,
      duration: _reduceMotion
          ? const Duration(milliseconds: 300)
          : const Duration(milliseconds: 3200),
    )
      ..addListener(() {
        if (!_reduceMotion && profile.hapticsEnabled && _controller != null) {
          final v = _controller!.value;
          final step = v >= 0.72 ? 2 : (v >= 0.35 ? 1 : 0);
          if (step > _lastHapticStep) {
            _lastHapticStep = step;
            if (step == 2) {
              unawaited(AppHaptics.mediumImpact());
            } else {
              unawaited(AppHaptics.lightImpact());
            }
          }
        }
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {});
        }
      });

    unawaited(_controller!.forward());
    if (_reduceMotion && profile.hapticsEnabled) {
      unawaited(AppHaptics.lightImpact());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  bool get _isComplete => (_controller?.value ?? 1.0) >= 0.99;

  void _skip() {
    if (_controller == null || _isComplete) return;
    _controller!.value = 1.0;
    setState(() {});
  }

  void _handleShare() {
    if (widget.onShare != null) {
      widget.onShare!();
      return;
    }
    final def = widget.evaluation.definition;
    unawaited(
      Share.share(
        'Unlocked ${def.name} in Code Orbit! "${def.unlockMessage}"',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();

    final def = widget.evaluation.definition;

    return Material(
      color: AppColors.darkBackground.withValues(alpha: 0.97),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _isComplete ? null : _skip,
        child: SafeArea(
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final rawT = controller.value;
              final fadeOpacity =
                  _reduceMotion ? Curves.easeOut.transform(rawT) : 1.0;
              final animT = _reduceMotion ? 1.0 : rawT;
              final contentT = _reduceMotion
                  ? 1.0
                  : const Interval(0.68, 1.0, curve: Curves.easeOutCubic)
                      .transform(animT);

              // Subtle screen shake only for Kernel Stone
              var shakeOffset = Offset.zero;
              if (!_reduceMotion &&
                  def.stoneId == StoneId.kernelStone &&
                  animT > 0.15 &&
                  animT < 0.72) {
                final decay = 1.0 - ((animT - 0.15) / 0.57);
                shakeOffset = Offset(
                  math.sin(animT * 75) * 6.0 * decay,
                  math.cos(animT * 62) * 4.0 * decay,
                );
              }

              return Opacity(
                opacity: fadeOpacity,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: AppSpacing.pagePadding,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight:
                              (constraints.maxHeight - AppSpacing.lg24 * 2)
                                  .clamp(0.0, double.infinity),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(height: AppSpacing.sm8),
                            Transform.translate(
                              offset: shakeOffset,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  StoneUnlockStageVisual(
                                    stoneId: def.stoneId,
                                    definition: def,
                                    progress: animT,
                                  ),
                                  _buildStoneDynamicStatus(def, animT),
                                  const SizedBox(height: AppSpacing.md16),
                                  Opacity(
                                    opacity: contentT,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          def.name,
                                          textAlign: TextAlign.center,
                                          style: AppTypography.headingLarge
                                              .copyWith(
                                            color: AppColors.darkTextPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.sm8),
                                        Text(
                                          def.unlockMessage,
                                          textAlign: TextAlign.center,
                                          style:
                                              AppTypography.bodyLarge.copyWith(
                                            color: AppColors.darkTextSecondary,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: AppSpacing.lg24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (!_isComplete && !_reduceMotion)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.md12,
                                      ),
                                      child: Text(
                                        'Tap anywhere to skip',
                                        textAlign: TextAlign.center,
                                        style:
                                            AppTypography.labelSmall.copyWith(
                                          fontSize: 12,
                                          color: AppColors.darkTextSecondary,
                                        ),
                                      ),
                                    ),
                                  Opacity(
                                    opacity: contentT,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        AppButton(
                                          text: 'Share',
                                          variant: AppButtonVariant.secondary,
                                          icon: Icons.share_rounded,
                                          onPressed: _handleShare,
                                        ),
                                        const SizedBox(height: AppSpacing.sm8),
                                        AppButton(
                                          text: 'Continue',
                                          icon: Icons.check_rounded,
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStoneDynamicStatus(StoneDefinition def, double t) {
    switch (def.stoneId) {
      case StoneId.uptimeStone:
        final days = (t * 100).round().clamp(0, 100);
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md16,
            vertical: AppSpacing.sm8,
          ),
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: AppRadii.fullBorder,
            border: Border.all(color: def.color.withValues(alpha: 0.5)),
          ),
          child: Text(
            '$days days',
            style: AppTypography.codeSmall.copyWith(
              fontSize: 14,
              color: def.color,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      case StoneId.compilerStone:
        final buildDone = t >= 0.70;
        final barVal = (t / 0.70).clamp(0.0, 1.0);
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: AppRadii.fullBorder,
                child: LinearProgressIndicator(
                  value: barVal,
                  minHeight: 8,
                  backgroundColor: AppColors.darkSurfaceHigh,
                  valueColor: AlwaysStoppedAnimation<Color>(def.color),
                ),
              ),
              const SizedBox(height: AppSpacing.sm8),
              Text(
                buildDone ? 'Build succeeded' : 'Compiling pipeline...',
                style: AppTypography.codeSmall.copyWith(
                  fontSize: 12,
                  color: buildDone ? def.color : AppColors.darkTextSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      case StoneId.runtimeStone:
        const fullCmd = 'mount runtime_stone';
        final typedCount =
            ((t / 0.40).clamp(0.0, 1.0) * fullCmd.length).round();
        final showOutput = t >= 0.50;
        return Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.all(AppSpacing.md12),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0F18),
            borderRadius: AppRadii.cardRadius,
            border: Border.all(color: def.color.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '> ${fullCmd.substring(0, typedCount)}',
                style: AppTypography.codeSmall.copyWith(
                  fontSize: 12,
                  color: AppColors.darkTextPrimary,
                ),
              ),
              if (showOutput) ...[
                const SizedBox(height: AppSpacing.xs4),
                Text(
                  'Exit code 0 / OK',
                  style: AppTypography.codeSmall.copyWith(
                    fontSize: 12,
                    color: def.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        );
      case StoneId.kernelStone:
      case StoneId.pointerStone:
      case StoneId.daemonStone:
        return const SizedBox(height: AppSpacing.sm8);
    }
  }
}
