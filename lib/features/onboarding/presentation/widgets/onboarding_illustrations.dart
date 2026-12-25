import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';

/// Screen 1 Illustration: Code brackets connected to orbiting platform satellites
class OnboardingOrbitSatellitesIllustration extends StatelessWidget {
  const OnboardingOrbitSatellitesIllustration({
    super.key,
    this.animationValue = 0.0,
  });

  final double animationValue;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 220,
      child: CustomPaint(
        painter: _SatellitesPainter(animationValue: animationValue),
      ),
    );
  }
}

class _SatellitesPainter extends CustomPainter {
  _SatellitesPainter({required this.animationValue});

  final double animationValue;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radiusX = size.width * 0.42;
    final radiusY = size.height * 0.28;

    // Draw central glowing core with `< >` brackets
    final corePaint = Paint()
      ..color = AppColors.darkSurfaceHigh
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 34, corePaint);

    final coreBorder = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, 34, coreBorder);

    // Brackets in core
    final bracketPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leftBracket = Path()
      ..moveTo(center.dx - 4, center.dy - 10)
      ..lineTo(center.dx - 12, center.dy)
      ..lineTo(center.dx - 4, center.dy + 10);
    canvas.drawPath(leftBracket, bracketPaint);

    final rightBracket = Path()
      ..moveTo(center.dx + 4, center.dy - 10)
      ..lineTo(center.dx + 12, center.dy)
      ..lineTo(center.dx + 4, center.dy + 10);
    canvas.drawPath(rightBracket, bracketPaint);

    // Orbit Ring tilted
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-math.pi / 7);

    final orbitPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: radiusX * 2,
      height: radiusY * 2,
    );
    canvas.drawOval(rect, orbitPaint);

    // Orbiting platform nodes
    final nodeAngles = [
      0.0 + animationValue * 2 * math.pi,
      math.pi * 0.6 + animationValue * 2 * math.pi,
      math.pi * 1.3 + animationValue * 2 * math.pi,
      math.pi * 1.8 + animationValue * 2 * math.pi,
    ];
    final nodeColors = [
      const Color(0xFFFFA116), // LeetCode
      const Color(0xFF00EA64), // HackerRank
      const Color(0xFF3B5998), // Codeforces
      const Color(0xFF2F80ED), // Other / GeeksforGeeks
    ];

    for (int i = 0; i < nodeAngles.length; i++) {
      final angle = nodeAngles[i];
      final nx = radiusX * math.cos(angle);
      final ny = radiusY * math.sin(angle);
      final nodePos = Offset(nx, ny);

      // Node shadow glow
      final glowPaint = Paint()
        ..color = nodeColors[i].withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(nodePos, 10, glowPaint);

      // Node body
      final nodeBody = Paint()
        ..color = AppColors.darkSurface
        ..style = PaintingStyle.fill;
      canvas.drawCircle(nodePos, 8, nodeBody);

      final nodeBorder = Paint()
        ..color = nodeColors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(nodePos, 8, nodeBorder);

      final dotPaint = Paint()
        ..color = nodeColors[i]
        ..style = PaintingStyle.fill;
      canvas.drawCircle(nodePos, 3, dotPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SatellitesPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

/// Screen 2 Illustration: Multi-layered streak rings and milestone stars
class OnboardingStreakRingsIllustration extends StatelessWidget {
  const OnboardingStreakRingsIllustration({
    super.key,
    this.animationValue = 0.0,
  });

  final double animationValue;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 220,
      child: CustomPaint(
        painter: _StreakRingsPainter(animationValue: animationValue),
      ),
    );
  }
}

class _StreakRingsPainter extends CustomPainter {
  _StreakRingsPainter({required this.animationValue});

  final double animationValue;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Draw concentric habit orbit arcs
    final radii = [42.0, 68.0, 94.0];
    final arcFills = [0.85, 0.65, 0.40];
    final colors = [
      AppColors.primary,
      AppColors.success,
      const Color(0xFF64B5F6)
    ];

    for (int i = 0; i < radii.length; i++) {
      final r = radii[i];
      final basePaint = Paint()
        ..color = AppColors.darkBorderSubtle
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0;
      canvas.drawCircle(center, r, basePaint);

      final progressPaint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5.0;

      final startAngle = -math.pi / 2 + (i * 0.4) + (animationValue * 0.5);
      final sweepAngle = 2 * math.pi * arcFills[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );
    }

    // Central flame/streak vector emblem
    final centerCorePaint = Paint()
      ..color = AppColors.darkSurfaceHigh
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 24, centerCorePaint);

    final outerFlame = Path()
      ..moveTo(center.dx, center.dy - 14)
      ..cubicTo(
        center.dx + 10,
        center.dy - 4,
        center.dx + 11,
        center.dy + 9,
        center.dx,
        center.dy + 13,
      )
      ..cubicTo(
        center.dx - 11,
        center.dy + 9,
        center.dx - 10,
        center.dy - 4,
        center.dx,
        center.dy - 14,
      )
      ..close();
    canvas.drawPath(
      outerFlame,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.fill,
    );

    final innerFlame = Path()
      ..moveTo(center.dx, center.dy - 4)
      ..cubicTo(
        center.dx + 5,
        center.dy + 1,
        center.dx + 5,
        center.dy + 8,
        center.dx,
        center.dy + 10,
      )
      ..cubicTo(
        center.dx - 5,
        center.dy + 8,
        center.dx - 5,
        center.dy + 1,
        center.dx,
        center.dy - 4,
      )
      ..close();
    canvas.drawPath(
      innerFlame,
      Paint()
        ..color = const Color(0xFFFF9800)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _StreakRingsPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

/// Screen 3 Illustration: Clock orbit with gentle notification bell wave
class OnboardingReminderIllustration extends StatelessWidget {
  const OnboardingReminderIllustration({
    super.key,
    this.animationValue = 0.0,
  });

  final double animationValue;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 220,
      child: CustomPaint(
        painter: _ReminderIllustrationPainter(animationValue: animationValue),
      ),
    );
  }
}

class _ReminderIllustrationPainter extends CustomPainter {
  _ReminderIllustrationPainter({required this.animationValue});

  final double animationValue;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Glowing bell / radar waves
    for (int i = 1; i <= 3; i++) {
      final waveRadius =
          45.0 + (i * 22) + (math.sin(animationValue * 2 * math.pi + i) * 4);
      final wavePaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.12 * (4 - i))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(center, waveRadius, wavePaint);
    }

    // Central pod
    final podPaint = Paint()
      ..color = AppColors.darkSurfaceHigh
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 36, podPaint);

    final podBorder = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, 36, podBorder);

    // Draw geometric vector Bell icon
    final bellBody = Path()
      ..moveTo(center.dx, center.dy - 14)
      ..cubicTo(
        center.dx + 9,
        center.dy - 14,
        center.dx + 11,
        center.dy - 4,
        center.dx + 13,
        center.dy + 7,
      )
      ..lineTo(center.dx - 13, center.dy + 7)
      ..cubicTo(
        center.dx - 11,
        center.dy - 4,
        center.dx - 9,
        center.dy - 14,
        center.dx,
        center.dy - 14,
      )
      ..close();
    canvas.drawPath(
      bellBody,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy + 11),
      3.5,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.fill,
    );

    // Orbiting mini reminder badge
    final orbitAngle = animationValue * 2 * math.pi;
    final badgeX = center.dx + 58 * math.cos(orbitAngle);
    final badgeY = center.dy + 58 * math.sin(orbitAngle);

    final badgePaint = Paint()
      ..color = AppColors.success
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(badgeX, badgeY), 6, badgePaint);
  }

  @override
  bool shouldRepaint(covariant _ReminderIllustrationPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
