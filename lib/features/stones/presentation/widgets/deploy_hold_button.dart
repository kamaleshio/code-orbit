import 'dart:async';

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:flutter/material.dart';

/// Press-and-hold (2 seconds) button unlocking the Deploy finale once all 6
/// Stones are slotted. When already deployed, exposes a "Replay Deploy" action.
class DeployHoldButton extends StatefulWidget {
  const DeployHoldButton({
    required this.alreadyDeployed,
    required this.reduceMotion,
    required this.hapticsEnabled,
    required this.onDeployTriggered,
    super.key,
  });

  final bool alreadyDeployed;
  final bool reduceMotion;
  final bool hapticsEnabled;
  final Future<void> Function() onDeployTriggered;

  static const Duration holdDuration = Duration(seconds: 2);

  @override
  State<DeployHoldButton> createState() => _DeployHoldButtonState();
}

class _DeployHoldButtonState extends State<DeployHoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _holdController;
  bool _isHolding = false;
  bool _releasedEarly = false;
  bool _triggered = false;
  int _lastTickStep = -1;

  @override
  void initState() {
    super.initState();
    _holdController = AnimationController(
      vsync: this,
      duration: DeployHoldButton.holdDuration,
    )
      ..addListener(_handleTick)
      ..addStatusListener(_handleStatus);
  }

  @override
  void dispose() {
    _holdController.dispose();
    super.dispose();
  }

  void _handleTick() {
    if (!widget.hapticsEnabled || !_isHolding || _triggered) return;
    final v = _holdController.value;
    final step = v >= 0.75 ? 3 : (v >= 0.50 ? 2 : (v >= 0.25 ? 1 : 0));
    if (step > _lastTickStep) {
      _lastTickStep = step;
      unawaited(AppHaptics.lightImpact());
    }
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_triggered) {
      _triggered = true;
      _isHolding = false;
      _releasedEarly = false;
      if (widget.hapticsEnabled) {
        unawaited(AppHaptics.mediumImpact());
      }
      _holdController.value = 0.0;
      _lastTickStep = -1;
      setState(() {});
      unawaited(widget.onDeployTriggered().whenComplete(() {
        if (mounted) {
          _triggered = false;
        }
      }));
    }
  }

  void _startHold() {
    if (widget.alreadyDeployed || _triggered) return;
    setState(() {
      _isHolding = true;
      _releasedEarly = false;
      _lastTickStep = -1;
    });
    _holdController.forward(from: 0.0);
  }

  void _cancelHold() {
    if (!_isHolding || _triggered) return;
    final wasIncomplete = _holdController.value < 1.0;
    _holdController.stop();
    _holdController.value = 0.0;
    setState(() {
      _isHolding = false;
      _lastTickStep = -1;
      _releasedEarly = wasIncomplete;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.alreadyDeployed) {
      return Semantics(
        button: true,
        label: 'Replay Deploy finale animation',
        child: SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _triggered ? null : () => widget.onDeployTriggered(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary.withValues(alpha: 0.7)),
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md16,
                vertical: AppSpacing.md12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.inputBorder,
              ),
            ),
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: Text(
              'Replay Deploy',
              style: AppTypography.headingSmall.copyWith(
                fontSize: 14,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _holdController,
      builder: (context, _) {
        final t = _holdController.value;
        final pct = (t * 100).round().clamp(0, 100);
        return Semantics(
          button: true,
          label: 'Deploy all six stones, hold for 2 seconds',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Listener(
                onPointerDown: (_) => _startHold(),
                onPointerUp: (_) => _cancelHold(),
                onPointerCancel: (_) => _cancelHold(),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: AppRadii.inputBorder,
                    color: AppColors.darkSurfaceHigh,
                    border: Border.all(
                      color: _isHolding
                          ? AppColors.primary
                          : AppColors.primary.withValues(alpha: 0.65),
                      width: _isHolding ? 2.0 : 1.3,
                    ),
                    boxShadow: (!widget.reduceMotion && _isHolding)
                        ? [
                            BoxShadow(
                              color: AppColors.primary
                                  .withValues(alpha: 0.25 + 0.35 * t),
                              blurRadius: 16 + 10 * t,
                            ),
                          ]
                        : null,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      if (!widget.reduceMotion)
                        Positioned.fill(
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: t.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary.withValues(alpha: 0.35),
                                    const Color(0xFF22D3EE)
                                        .withValues(alpha: 0.35),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md16,
                          vertical: AppSpacing.md12,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.rocket_launch_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: AppSpacing.sm8),
                                Flexible(
                                  child: Text(
                                    _isHolding
                                        ? 'Deploying... $pct%'
                                        : 'Hold to Deploy',
                                    style: AppTypography.headingSmall.copyWith(
                                      fontSize: 14,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            if (widget.reduceMotion && (_isHolding || t > 0))
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.sm8,
                                ),
                                child: ClipRRect(
                                  borderRadius: AppRadii.fullBorder,
                                  child: LinearProgressIndicator(
                                    value: t.clamp(0.0, 1.0),
                                    minHeight: 6,
                                    backgroundColor: AppColors.darkSurface,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs4 + 2),
              Text(
                _releasedEarly
                    ? 'Hold for 2 seconds without releasing to Deploy'
                    : 'Press and hold for 2s to fuse all 6 Stones',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12,
                  color: _releasedEarly
                      ? AppColors.primary
                      : AppColors.darkTextSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
