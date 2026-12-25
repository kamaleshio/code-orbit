import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/app_button.dart';

class EmptyState extends StatefulWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MotionPolicy.resolve(context).reduced) {
      _controller.stop();
      _controller.value = 0.0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Gentle looping animation: lone dot orbiting an empty ring
            SizedBox(
              width: 120,
              height: 120,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final reduceMotion = MotionPolicy.resolve(context).reduced;
                  return CustomPaint(
                    painter: _EmptyOrbitPainter(
                      angle:
                          reduceMotion ? 0.0 : _controller.value * 2 * math.pi,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg24),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: AppTypography.headingLarge.copyWith(
                color: AppColors.darkTextPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm8),
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            if (widget.actionLabel != null && widget.onAction != null) ...[
              const SizedBox(height: AppSpacing.lg24),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: AppButton(
                  text: widget.actionLabel!,
                  icon: widget.actionIcon,
                  onPressed: widget.onAction,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyOrbitPainter extends CustomPainter {
  _EmptyOrbitPainter({required this.angle});

  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radiusX = size.width * 0.42;
    final radiusY = size.height * 0.22;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-math.pi / 6);

    // Empty orbit ring
    final ringPaint = Paint()
      ..color = AppColors.darkBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: radiusX * 2,
      height: radiusY * 2,
    );
    canvas.drawOval(rect, ringPaint);

    // Lone dot orbiting
    final dotX = radiusX * math.cos(angle);
    final dotY = radiusY * math.sin(angle);

    final dotPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.drawCircle(Offset(dotX, dotY), 6, glowPaint);
    canvas.drawCircle(Offset(dotX, dotY), 4, dotPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EmptyOrbitPainter oldDelegate) {
    return oldDelegate.angle != angle;
  }
}
