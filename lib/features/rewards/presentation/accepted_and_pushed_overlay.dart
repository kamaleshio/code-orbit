import 'dart:async';
import 'dart:math' as math;

import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/utils/url_validator.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Full-screen ~2.5s skippable success celebration after an Accepted LeetCode
/// submission is recorded and pushed (or queued as pending when offline).
class AcceptedAndPushedOverlay extends ConsumerStatefulWidget {
  const AcceptedAndPushedOverlay({
    required this.problemTitle,
    required this.difficulty,
    this.pushedToRepo,
    this.commitUrl,
    this.pendingPush = false,
    this.streakDays = 0,
    super.key,
  });

  final String problemTitle;
  final String difficulty;
  final String? pushedToRepo;
  final String? commitUrl;
  final bool pendingPush;
  final int streakDays;

  static Future<void> show(
    BuildContext context, {
    required String problemTitle,
    required String difficulty,
    String? pushedToRepo,
    String? commitUrl,
    bool pendingPush = false,
    int streakDays = 0,
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Solve Recorded',
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (dialogContext, _, __) => AcceptedAndPushedOverlay(
        problemTitle: problemTitle,
        difficulty: difficulty,
        pushedToRepo: pushedToRepo,
        commitUrl: commitUrl,
        pendingPush: pendingPush,
        streakDays: streakDays,
      ),
    );
  }

  @override
  ConsumerState<AcceptedAndPushedOverlay> createState() =>
      _AcceptedAndPushedOverlayState();
}

class _AcceptedAndPushedOverlayState
    extends ConsumerState<AcceptedAndPushedOverlay>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _reduceMotion = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final prefReduce = ref.read(userProfileProvider).reduceMotion;
    final platformReduce =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _reduceMotion = prefReduce || platformReduce;

    _controller = AnimationController(
      vsync: this,
      duration: _reduceMotion
          ? const Duration(milliseconds: 300)
          : const Duration(milliseconds: 2500),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {});
        }
      });

    unawaited(_controller!.forward());
    if (ref.read(userProfileProvider).hapticsEnabled) {
      unawaited(AppHaptics.lightImpact());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  bool get _isComplete => (_controller?.value ?? 1.0) >= 0.99;

  void _skipAnimation() {
    if (_controller == null || _isComplete) return;
    _controller!.value = 1.0;
    setState(() {});
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'hard':
        return AppColors.hard;
      case 'medium':
        return AppColors.medium;
      default:
        return AppColors.easy;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();

    final isPending = widget.pendingPush;
    final streakLabel =
        'Streak: ${widget.streakDays} ${widget.streakDays == 1 ? 'day' : 'days'}';

    return Material(
      color: AppColors.darkBackground.withValues(alpha: 0.97),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _isComplete ? null : _skipAnimation,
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
                            const SizedBox(height: AppSpacing.md16),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 260,
                                  height: 140,
                                  child: CustomPaint(
                                    painter: _AcceptPushPainter(
                                      progress: animT,
                                      pendingPush: isPending,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg24),
                                Opacity(
                                  opacity: contentT,
                                  child: Transform.translate(
                                    offset: Offset(0, (1.0 - contentT) * 18),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          isPending
                                              ? 'Saved locally'
                                              : 'Accepted and pushed',
                                          textAlign: TextAlign.center,
                                          style: AppTypography.headingLarge
                                              .copyWith(
                                            color: AppColors.darkTextPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.sm8),
                                        Text(
                                          widget.problemTitle,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.headingSmall
                                              .copyWith(
                                            color: AppColors.darkTextSecondary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.md16),
                                        Wrap(
                                          spacing: AppSpacing.sm8,
                                          runSpacing: AppSpacing.sm8,
                                          alignment: WrapAlignment.center,
                                          children: [
                                            _PillChip(
                                              label: widget.difficulty,
                                              color: _difficultyColor(
                                                widget.difficulty,
                                              ),
                                            ),
                                            _PillChip(
                                              label: streakLabel,
                                              color: AppColors.primary,
                                              icon: Icons
                                                  .local_fire_department_rounded,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.md16),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.md16,
                                            vertical: AppSpacing.md12,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.darkSurface,
                                            borderRadius: AppRadii.cardRadius,
                                            border: Border.all(
                                              color: isPending
                                                  ? AppColors.darkBorder
                                                  : AppColors.success
                                                      .withValues(alpha: 0.4),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                isPending
                                                    ? Icons.cloud_queue_rounded
                                                    : Icons.cloud_done_rounded,
                                                size: 18,
                                                color: isPending
                                                    ? AppColors
                                                        .darkTextSecondary
                                                    : AppColors.success,
                                              ),
                                              const SizedBox(
                                                  width: AppSpacing.sm8),
                                              Flexible(
                                                child: Text(
                                                  isPending
                                                      ? 'Saved. Will push when you are online.'
                                                      : 'Pushed to ${widget.pushedToRepo ?? 'GitHub'}',
                                                  textAlign: TextAlign.center,
                                                  style: AppTypography
                                                      .bodyMedium
                                                      .copyWith(
                                                    color: AppColors
                                                        .darkTextPrimary,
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
                              ],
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
                                          color: AppColors.darkTextTertiary,
                                        ),
                                      ),
                                    ),
                                  Opacity(
                                    opacity: contentT,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        if (!isPending &&
                                            widget.commitUrl != null &&
                                            widget.commitUrl!.isNotEmpty) ...[
                                          AppButton(
                                            text: 'View commit',
                                            variant: AppButtonVariant.secondary,
                                            icon: Icons.open_in_new_rounded,
                                            onPressed: () {
                                              unawaited(
                                                UrlValidator.launchWebUrl(
                                                  context,
                                                  widget.commitUrl!,
                                                ),
                                              );
                                            },
                                          ),
                                          const SizedBox(
                                              height: AppSpacing.sm8),
                                        ],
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

class _PillChip extends StatelessWidget {
  const _PillChip({
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md12,
        vertical: AppSpacing.xs4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: AppRadii.fullBorder,
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: AppSpacing.xs4),
          ],
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders the 3-stage vector choreography:
/// 1) LeetCode checkmark draw-in (left)
/// 2) Code file icon flying along a quadratic arc (middle)
/// 3) Destination GitHub cloud (or calm offline vault) + ring pulse (right)
class _AcceptPushPainter extends CustomPainter {
  const _AcceptPushPainter({
    required this.progress,
    required this.pendingPush,
  });

  final double progress;
  final bool pendingPush;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height * 0.56;
    final leftCenter = Offset(size.width * 0.2, centerY);
    final rightCenter = Offset(size.width * 0.8, centerY);
    const badgeRadius = 30.0;

    // 1. Checkmark phase (0.00 -> 0.30)
    final checkT = const Interval(0.0, 0.30, curve: Curves.easeOutBack)
        .transform(progress);
    if (checkT > 0) {
      final circlePaint = Paint()
        ..color =
            AppColors.success.withValues(alpha: 0.18 * checkT.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        leftCenter,
        badgeRadius * checkT.clamp(0.0, 1.1),
        circlePaint,
      );

      final ringPaint = Paint()
        ..color = AppColors.success
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawCircle(
        leftCenter,
        badgeRadius * checkT.clamp(0.0, 1.0),
        ringPaint,
      );

      final markT =
          const Interval(0.10, 0.32, curve: Curves.easeOut).transform(progress);
      if (markT > 0) {
        final checkPath = Path()
          ..moveTo(leftCenter.dx - 11, leftCenter.dy + 1)
          ..lineTo(leftCenter.dx - 3, leftCenter.dy + 9)
          ..lineTo(leftCenter.dx + 12, leftCenter.dy - 8);
        final metric = checkPath.computeMetrics().first;
        final partial = metric.extractPath(0, metric.length * markT);
        canvas.drawPath(
          partial,
          Paint()
            ..color = AppColors.success
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }

    // 2. Destination GitHub Cloud or Calm Local Queue (appears cleanly by 0.45)
    final destT =
        const Interval(0.28, 0.55, curve: Curves.easeOut).transform(progress);
    final destColor =
        pendingPush ? AppColors.darkTextSecondary : AppColors.primary;
    if (destT > 0) {
      canvas.drawCircle(
        rightCenter,
        badgeRadius,
        Paint()
          ..color = destColor.withValues(alpha: 0.14 * destT)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        rightCenter,
        badgeRadius,
        Paint()
          ..color = destColor.withValues(alpha: destT)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      _drawCloudIcon(canvas, rightCenter, destColor.withValues(alpha: destT));
    }

    // 3. Flying code-file icon (0.28 -> 0.65)
    final flyT = const Interval(0.28, 0.65, curve: Curves.easeInOutCubic)
        .transform(progress);
    if (flyT > 0 && flyT < 1.0) {
      final ctrl = Offset(size.width * 0.5, size.height * 0.10);
      final pos = _quadBezier(leftCenter, ctrl, rightCenter, flyT);
      final scale = 1.0 - (math.sin(flyT * math.pi) * 0.15);

      // Subtle stardust trail dots
      for (var i = 1; i <= 4; i++) {
        final trailT = (flyT - i * 0.045).clamp(0.0, 1.0);
        final trailPos = _quadBezier(leftCenter, ctrl, rightCenter, trailT);
        canvas.drawCircle(
          trailPos,
          3.2 - i * 0.5,
          Paint()
            ..color =
                destColor.withValues(alpha: (0.45 - i * 0.1).clamp(0.0, 1.0)),
        );
      }

      _drawFileBadge(canvas, pos, scale, destColor);
    }

    // 4. Ring pulse at destination (0.58 -> 0.88)
    final pulseT =
        const Interval(0.58, 0.88, curve: Curves.easeOut).transform(progress);
    if (pulseT > 0 && pulseT < 1.0 && !pendingPush) {
      final r = badgeRadius + pulseT * 28.0;
      canvas.drawCircle(
        rightCenter,
        r,
        Paint()
          ..color = AppColors.primary.withValues(alpha: (1.0 - pulseT) * 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * (1.0 - pulseT * 0.5),
      );
    }
  }

  Offset _quadBezier(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1.0 - t;
    return p0 * (u * u) + p1 * (2 * u * t) + p2 * (t * t);
  }

  void _drawFileBadge(
      Canvas canvas, Offset center, double scale, Color accent) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-12, -14, 24, 28),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = AppColors.darkSurface
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    // Two code lines inside file icon
    final linePaint = Paint()
      ..color = AppColors.darkTextPrimary
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-6, -3), const Offset(6, -3), linePaint);
    canvas.drawLine(const Offset(-6, 4), const Offset(3, 4), linePaint);
    canvas.restore();
  }

  void _drawCloudIcon(Canvas canvas, Offset center, Color color) {
    final path = Path()
      ..moveTo(center.dx - 11, center.dy + 7)
      ..lineTo(center.dx + 10, center.dy + 7)
      ..cubicTo(
        center.dx + 15,
        center.dy + 7,
        center.dx + 15,
        center.dy - 1,
        center.dx + 9,
        center.dy - 1,
      )
      ..cubicTo(
        center.dx + 8,
        center.dy - 8,
        center.dx - 3,
        center.dy - 9,
        center.dx - 5,
        center.dy - 2,
      )
      ..cubicTo(
        center.dx - 13,
        center.dy - 2,
        center.dx - 14,
        center.dy + 7,
        center.dx - 11,
        center.dy + 7,
      )
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _AcceptPushPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.pendingPush != pendingPush;
}
