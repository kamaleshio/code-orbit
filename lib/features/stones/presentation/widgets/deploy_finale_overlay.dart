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
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_showcase.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Full-screen ~3.5s Deploy finale: six hex Stones lift from the Exo-Hand into
/// the white-hot central core, trigger a cyan/amber pulse sweep and a 0.8s
/// chromatic glitch pass, then settle onto the Full Stack badge.
class DeployFinaleOverlay extends ConsumerStatefulWidget {
  const DeployFinaleOverlay({
    this.onShare,
    super.key,
  });

  final VoidCallback? onShare;

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onShare,
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Deploy Finale',
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (_, __, ___) => DeployFinaleOverlay(onShare: onShare),
    );
  }

  @override
  ConsumerState<DeployFinaleOverlay> createState() =>
      _DeployFinaleOverlayState();
}

class _DeployFinaleOverlayState extends ConsumerState<DeployFinaleOverlay>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _reduceMotion = false;
  bool _initialized = false;
  int _lastHapticStep = -1;

  static final List<ReconciledStoneState> _allReleasedStates = StoneCatalog.all
      .map(
        (def) => ReconciledStoneState(
          evaluation: StoneEvaluation(
            definition: def,
            progress: 1.0,
            currentValue: 1,
            targetValue: 1,
            progressLabel: 'Unlocked',
            stage: StoneStage.release,
            unlocked: true,
          ),
          displayStage: StoneStage.release,
          unlockAnimationPlayed: true,
        ),
      )
      .toList();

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
          : const Duration(milliseconds: 3500),
    )
      ..addListener(() {
        if (!_reduceMotion && profile.hapticsEnabled && _controller != null) {
          final v = _controller!.value;
          final step = v >= 0.85 ? 2 : (v >= 0.45 ? 1 : 0);
          if (step > _lastHapticStep) {
            _lastHapticStep = step;
            if (step == 1) {
              unawaited(AppHaptics.heavyImpact());
            } else {
              unawaited(AppHaptics.mediumImpact());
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
      unawaited(AppHaptics.mediumImpact());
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
    unawaited(
      Share.share(
        'Full Stack achieved in Code Orbit! All six stones deployed. Zero downtime.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();

    return Material(
      color: AppColors.darkBackground.withValues(alpha: 0.98),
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
              final settledT = _reduceMotion
                  ? 1.0
                  : const Interval(0.84, 1.0, curve: Curves.easeOutCubic)
                      .transform(animT);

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
                            SizedBox(
                              width: 280,
                              height: 270,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomPaint(
                                    size: const Size(280, 270),
                                    painter: _DeployCorePainter(
                                      progress: animT,
                                      stoneStates: _allReleasedStates,
                                    ),
                                  ),
                                  if (settledT > 0.01)
                                    Opacity(
                                      opacity: settledT,
                                      child: Transform.scale(
                                        scale: 0.72 + 0.28 * settledT,
                                        child: _FullStackEmblem(
                                          pulse: animT,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Opacity(
                              opacity: settledT,
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md12,
                                      vertical: AppSpacing.xs4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.14),
                                      borderRadius: AppRadii.fullBorder,
                                      border: Border.all(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.55),
                                      ),
                                    ),
                                    child: Text(
                                      'RARITY BADGE UNLOCKED',
                                      style: AppTypography.labelSmall.copyWith(
                                        fontSize: 12,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm8),
                                  Text(
                                    'Full Stack',
                                    textAlign: TextAlign.center,
                                    style:
                                        AppTypography.headingLarge.copyWith(
                                      color: AppColors.darkTextPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm8),
                                  Text(
                                    'All six stones deployed. Zero downtime.',
                                    textAlign: TextAlign.center,
                                    style: AppTypography.bodyLarge.copyWith(
                                      fontSize: 15,
                                      color: AppColors.darkTextSecondary,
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
                                    opacity: settledT,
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
}

class _FullStackEmblem extends StatelessWidget {
  const _FullStackEmblem({required this.pulse});

  final double pulse;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.darkSurface,
        border: Border.all(color: AppColors.primary, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 24,
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(64, 64),
          painter: _HexEmblemPainter(angle: pulse * math.pi / 3),
        ),
      ),
    );
  }
}

class _HexEmblemPainter extends CustomPainter {
  const _HexEmblemPainter({required this.angle});

  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final a = angle + i * math.pi / 3;
      final pt = Offset(
        center.dx + 24 * math.cos(a),
        center.dy + 24 * math.sin(a),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()..color = AppColors.primary.withValues(alpha: 0.22),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(center, 6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_HexEmblemPainter oldDelegate) =>
      oldDelegate.angle != angle;
}

class _DeployCorePainter extends CustomPainter {
  const _DeployCorePainter({
    required this.progress,
    required this.stoneStates,
  });

  final double progress;
  final List<ReconciledStoneState> stoneStates;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const hexRadius = 74.0;
    final socketCenters = List<Offset>.generate(6, (i) {
      final angle = -math.pi / 2 + i * (math.pi / 3);
      return Offset(
        center.dx + hexRadius * math.cos(angle),
        center.dy + hexRadius * math.sin(angle),
      );
    });

    // Phase 1 (0..0.48): Exo-Hand with six stones lifting into white-hot core.
    final fusionT = (progress / 0.48).clamp(0.0, 1.0);
    final handAlpha =
        progress < 0.72 ? 1.0 : (1.0 - ((progress - 0.72) / 0.16)).clamp(0.0, 1.0);
    if (handAlpha > 0.01) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()..color = Colors.white.withValues(alpha: handAlpha),
      );
      ExoHandPainter(
        handCenter: center,
        hexRadius: hexRadius,
        socketCenters: socketCenters,
        stoneStates: stoneStates,
        pulseFactor: progress,
        starPhase: progress * math.pi,
        coreFusionProgress: fusionT,
      ).paint(canvas, size);
      canvas.restore();
    }

    // Converging hexagonal stone orbs during Phase 1 -> 2.
    if (progress < 0.62) {
      final lift = Curves.easeInOutCubic.transform(fusionT);
      for (var i = 0; i < 6; i++) {
        final def = StoneCatalog.all[i];
        final orbitAngle = -math.pi / 2 + i * (math.pi / 3) + lift * math.pi;
        final r = hexRadius * (1.0 - lift);
        final pos = Offset(
          center.dx + r * math.cos(orbitAngle),
          center.dy + r * math.sin(orbitAngle),
        );
        canvas.drawCircle(
          pos,
          12 * (1.0 - 0.4 * lift),
          Paint()..color = def.color.withValues(alpha: 0.85),
        );
        canvas.drawCircle(
          pos,
          5 * (1.0 - 0.3 * lift),
          Paint()..color = Colors.white.withValues(alpha: 0.9),
        );
      }
    }

    // Phase 2 (0.45..0.68): White-hot core + pulse sweep.
    if (progress >= 0.42 && progress < 0.88) {
      final p = ((progress - 0.42) / 0.32).clamp(0.0, 1.0);
      final ringR = 18 + 135 * Curves.easeOut.transform(p);
      canvas.drawCircle(
        center,
        ringR,
        Paint()
          ..color = const Color(0xFF22D3EE).withValues(alpha: (1.0 - p) * 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5,
      );
      canvas.drawCircle(
        center,
        ringR * 0.72,
        Paint()
          ..color = AppColors.primary.withValues(alpha: (1.0 - p) * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }

    // Phase 3 (0.65..0.88): Sleek chromatic scan-slice glitch effect (~0.8s).
    if (progress >= 0.65 && progress < 0.88) {
      final gp = (progress - 0.65) / 0.23;
      final env = math.sin(gp * math.pi);
      for (var i = 0; i < 7; i++) {
        final y = 38.0 + i * 28.0 + math.sin(gp * 24 + i) * 3;
        final dx = math.sin(gp * 38 + i * 1.9) * 16 * env;
        final w = 90.0 + (i % 3) * 42;
        canvas.drawRect(
          Rect.fromCenter(center: Offset(center.dx + dx, y), width: w, height: 3),
          Paint()
            ..color = (i.isEven ? const Color(0xFF22D3EE) : AppColors.primary)
                .withValues(alpha: 0.55 * env),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DeployCorePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
