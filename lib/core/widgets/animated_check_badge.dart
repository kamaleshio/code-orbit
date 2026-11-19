import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';

class AnimatedCheckBadge extends StatefulWidget {
  const AnimatedCheckBadge({
    super.key,
    this.size = 64,
    this.color = AppColors.success,
  });

  final double size;
  final Color color;

  @override
  State<AnimatedCheckBadge> createState() => _AnimatedCheckBadgeState();
}

class _AnimatedCheckBadgeState extends State<AnimatedCheckBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _checkProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
      ),
    );

    _checkProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.40, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _CheckBadgePainter(
                color: widget.color,
                checkProgress: _checkProgress.value,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CheckBadgePainter extends CustomPainter {
  _CheckBadgePainter({
    required this.color,
    required this.checkProgress,
  });

  final Color color;
  final double checkProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // Border ring
    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, size.width * 0.05);
    canvas.drawCircle(center, radius - 2, ringPaint);

    if (checkProgress <= 0.0) return;

    // Checkmark path: starts at left, goes to pivot, then to right tip
    final checkPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = math.max(2.5, size.width * 0.07);

    final startPoint = Offset(size.width * 0.28, size.height * 0.52);
    final pivotPoint = Offset(size.width * 0.44, size.height * 0.68);
    final endPoint = Offset(size.width * 0.72, size.height * 0.36);

    final checkPath = Path();
    checkPath.moveTo(startPoint.dx, startPoint.dy);

    if (checkProgress < 0.5) {
      final t = checkProgress / 0.5;
      final currentX = startPoint.dx + (pivotPoint.dx - startPoint.dx) * t;
      final currentY = startPoint.dy + (pivotPoint.dy - startPoint.dy) * t;
      checkPath.lineTo(currentX, currentY);
    } else {
      checkPath.lineTo(pivotPoint.dx, pivotPoint.dy);
      final t = (checkProgress - 0.5) / 0.5;
      final currentX = pivotPoint.dx + (endPoint.dx - pivotPoint.dx) * t;
      final currentY = pivotPoint.dy + (endPoint.dy - pivotPoint.dy) * t;
      checkPath.lineTo(currentX, currentY);
    }

    canvas.drawPath(checkPath, checkPaint);
  }

  @override
  bool shouldRepaint(covariant _CheckBadgePainter oldDelegate) {
    return oldDelegate.checkProgress != checkProgress ||
        oldDelegate.color != color;
  }
}
