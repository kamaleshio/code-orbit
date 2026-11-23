import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';

enum CompanionAnimState { idle, celebrate, sleep }

class CompanionView extends StatefulWidget {
  const CompanionView({
    required this.companionId,
    this.animState = CompanionAnimState.idle,
    this.size = 140,
    super.key,
  });

  final String companionId;
  final CompanionAnimState animState;
  final double size;

  @override
  State<CompanionView> createState() => _CompanionViewState();
}

class _CompanionViewState extends State<CompanionView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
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
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _CompanionCanvasPainter(
            companionId: widget.companionId,
            animState: widget.animState,
            progress: _controller.value,
          ),
        );
      },
    );
  }
}

class _CompanionCanvasPainter extends CustomPainter {
  _CompanionCanvasPainter({
    required this.companionId,
    required this.animState,
    required this.progress,
  });

  final String companionId;
  final CompanionAnimState animState;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background cosmic habitat pod
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.primary.withValues(alpha: 0.12),
          AppColors.darkSurfaceMedium.withValues(alpha: 0.8),
          AppColors.darkSurface,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // Pod rim ring
    final rimPaint = Paint()
      ..color = AppColors.darkBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius - 2, rimPaint);

    // Breathing / animation offset
    final bob = animState == CompanionAnimState.sleep
        ? math.sin(progress * math.pi) * 2
        : animState == CompanionAnimState.celebrate
            ? math.sin(progress * math.pi * 3) * 6
            : math.sin(progress * math.pi) * 4;

    final drawCenter = Offset(center.dx, center.dy + bob);

    switch (companionId) {
      case 'companion_owl':
        _drawCyberOwl(canvas, drawCenter, size);
      case 'companion_bear':
        _drawStellarBear(canvas, drawCenter, size);
      case 'companion_dragon':
        _drawVoidDragon(canvas, drawCenter, size);
      case 'companion_fox':
      default:
        _drawAstroFox(canvas, drawCenter, size);
    }

    // State decorative badges (sleep z's or celebration sparks)
    if (animState == CompanionAnimState.sleep) {
      _drawSleepIndicators(canvas, center, size);
    } else if (animState == CompanionAnimState.celebrate) {
      _drawCelebrationSparks(canvas, center, size);
    }
  }

  void _drawAstroFox(Canvas canvas, Offset center, Size size) {
    final scale = size.width / 140;

    // Body
    final bodyPaint = Paint()
      ..color = const Color(0xFFF97316) // Energetic Orange
      ..style = PaintingStyle.fill;

    // Head
    final headRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 44 * scale, height: 38 * scale),
      Radius.circular(16 * scale),
    );
    canvas.drawRRect(headRect, bodyPaint);

    // Antenna ears
    final earPathLeft = Path()
      ..moveTo(center.dx - 18 * scale, center.dy - 14 * scale)
      ..lineTo(center.dx - 32 * scale, center.dy - 40 * scale)
      ..lineTo(center.dx - 4 * scale, center.dy - 20 * scale)
      ..close();
    final earPathRight = Path()
      ..moveTo(center.dx + 18 * scale, center.dy - 14 * scale)
      ..lineTo(center.dx + 32 * scale, center.dy - 40 * scale)
      ..lineTo(center.dx + 4 * scale, center.dy - 20 * scale)
      ..close();
    canvas.drawPath(earPathLeft, bodyPaint);
    canvas.drawPath(earPathRight, bodyPaint);

    // Inner ear glow
    final innerEarPaint = Paint()
      ..color = const Color(0xFFFDE047)
      ..style = PaintingStyle.fill;
    final innerEarL = Path()
      ..moveTo(center.dx - 16 * scale, center.dy - 15 * scale)
      ..lineTo(center.dx - 26 * scale, center.dy - 34 * scale)
      ..lineTo(center.dx - 7 * scale, center.dy - 20 * scale)
      ..close();
    canvas.drawPath(innerEarL, innerEarPaint);

    // Visor / Eyes
    final visorPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.fill;
    final visorRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - 2 * scale),
        width: 32 * scale,
        height: 12 * scale,
      ),
      Radius.circular(6 * scale),
    );
    canvas.drawRRect(visorRect, visorPaint);

    // Visor HUD glint
    final glintPaint = Paint()
      ..color = animState == CompanionAnimState.sleep
          ? Colors.transparent
          : const Color(0xFF38BDF8)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx - 6 * scale, center.dy - 2 * scale),
      3 * scale,
      glintPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + 6 * scale, center.dy - 2 * scale),
      3 * scale,
      glintPaint,
    );

    // Nose
    final nosePaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(center.dx, center.dy + 10 * scale),
      2.5 * scale,
      nosePaint,
    );
  }

  void _drawCyberOwl(Canvas canvas, Offset center, Size size) {
    final scale = size.width / 140;

    // Body
    final bodyPaint = Paint()
      ..color = const Color(0xFF3B82F6) // Celestial Blue
      ..style = PaintingStyle.fill;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 50 * scale, height: 48 * scale),
      Radius.circular(22 * scale),
    );
    canvas.drawRRect(bodyRect, bodyPaint);

    // Feather Tufts
    final tuftL = Path()
      ..moveTo(center.dx - 20 * scale, center.dy - 20 * scale)
      ..lineTo(center.dx - 28 * scale, center.dy - 38 * scale)
      ..lineTo(center.dx - 10 * scale, center.dy - 24 * scale)
      ..close();
    final tuftR = Path()
      ..moveTo(center.dx + 20 * scale, center.dy - 20 * scale)
      ..lineTo(center.dx + 28 * scale, center.dy - 38 * scale)
      ..lineTo(center.dx + 10 * scale, center.dy - 24 * scale)
      ..close();
    canvas.drawPath(tuftL, bodyPaint);
    canvas.drawPath(tuftR, bodyPaint);

    // Lens Eyes
    final lensPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx - 11 * scale, center.dy - 4 * scale),
      10 * scale,
      lensPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + 11 * scale, center.dy - 4 * scale),
      10 * scale,
      lensPaint,
    );

    // Pupil glowing aperture
    final pupilPaint = Paint()
      ..color = animState == CompanionAnimState.sleep
          ? const Color(0xFF64748B)
          : const Color(0xFF10B981) // Emerald scan
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx - 11 * scale, center.dy - 4 * scale),
      5 * scale,
      pupilPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + 11 * scale, center.dy - 4 * scale),
      5 * scale,
      pupilPaint,
    );

    // Golden Beak
    final beakPaint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..style = PaintingStyle.fill;
    final beakPath = Path()
      ..moveTo(center.dx - 4 * scale, center.dy + 3 * scale)
      ..lineTo(center.dx + 4 * scale, center.dy + 3 * scale)
      ..lineTo(center.dx, center.dy + 12 * scale)
      ..close();
    canvas.drawPath(beakPath, beakPaint);
  }

  void _drawStellarBear(Canvas canvas, Offset center, Size size) {
    final scale = size.width / 140;

    // Body
    final bodyPaint = Paint()
      ..color = const Color(0xFF6366F1) // Deep Indigo
      ..style = PaintingStyle.fill;

    // Round ears
    canvas.drawCircle(
      Offset(center.dx - 22 * scale, center.dy - 22 * scale),
      10 * scale,
      bodyPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + 22 * scale, center.dy - 22 * scale),
      10 * scale,
      bodyPaint,
    );

    // Head
    canvas.drawCircle(center, 28 * scale, bodyPaint);

    // Chest Constellation Star
    final starPaint = Paint()
      ..color = const Color(0xFFFBBF24) // Gold Star
      ..style = PaintingStyle.fill;
    _drawStar(
        canvas, Offset(center.dx, center.dy + 8 * scale), 7 * scale, starPaint);

    // Eyes
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(center.dx - 9 * scale, center.dy - 6 * scale),
      3 * scale,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(center.dx + 9 * scale, center.dy - 6 * scale),
      3 * scale,
      eyePaint,
    );

    // Muzzle
    final muzzlePaint = Paint()
      ..color = const Color(0xFF818CF8)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + 1 * scale),
        width: 14 * scale,
        height: 10 * scale,
      ),
      muzzlePaint,
    );
  }

  void _drawVoidDragon(Canvas canvas, Offset center, Size size) {
    final scale = size.width / 140;

    // Body
    final bodyPaint = Paint()
      ..color = const Color(0xFF8B5CF6) // Royal Violet
      ..style = PaintingStyle.fill;

    // Horns
    final hornL = Path()
      ..moveTo(center.dx - 12 * scale, center.dy - 16 * scale)
      ..quadraticBezierTo(
        center.dx - 34 * scale,
        center.dy - 32 * scale,
        center.dx - 24 * scale,
        center.dy - 46 * scale,
      )
      ..lineTo(center.dx - 8 * scale, center.dy - 22 * scale)
      ..close();
    final hornR = Path()
      ..moveTo(center.dx + 12 * scale, center.dy - 16 * scale)
      ..quadraticBezierTo(
        center.dx + 34 * scale,
        center.dy - 32 * scale,
        center.dx + 24 * scale,
        center.dy - 46 * scale,
      )
      ..lineTo(center.dx + 8 * scale, center.dy - 22 * scale)
      ..close();
    canvas.drawPath(hornL, bodyPaint);
    canvas.drawPath(hornR, bodyPaint);

    // Head
    final headRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 44 * scale, height: 42 * scale),
      Radius.circular(14 * scale),
    );
    canvas.drawRRect(headRect, bodyPaint);

    // Slit Reptilian Eyes
    final eyePaint = Paint()
      ..color = animState == CompanionAnimState.sleep
          ? const Color(0xFF4C1D95)
          : const Color(0xFFEC4899)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - 10 * scale, center.dy - 4 * scale),
        width: 8 * scale,
        height: 12 * scale,
      ),
      eyePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + 10 * scale, center.dy - 4 * scale),
        width: 8 * scale,
        height: 12 * scale,
      ),
      eyePaint,
    );
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final aOuter = (i * 72 - 18) * math.pi / 180;
      final aInner = (i * 72 + 18) * math.pi / 180;
      final pOuter = Offset(
        center.dx + radius * math.cos(aOuter),
        center.dy + radius * math.sin(aOuter),
      );
      final pInner = Offset(
        center.dx + (radius * 0.45) * math.cos(aInner),
        center.dy + (radius * 0.45) * math.sin(aInner),
      );
      if (i == 0) {
        path.moveTo(pOuter.dx, pOuter.dy);
      } else {
        path.lineTo(pOuter.dx, pOuter.dy);
      }
      path.lineTo(pInner.dx, pInner.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawSleepIndicators(Canvas canvas, Offset center, Size size) {
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'z Z',
        style: TextStyle(
          color: AppColors.darkTextTertiary,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(center.dx + size.width * 0.22, center.dy - size.height * 0.38),
    );
  }

  void _drawCelebrationSparks(Canvas canvas, Offset center, Size size) {
    final sparkPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 + progress * 30) * math.pi / 180;
      final dist = size.width * 0.4;
      final p = Offset(center.dx + math.cos(angle) * dist,
          center.dy + math.sin(angle) * dist);
      canvas.drawCircle(p, 2.5, sparkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CompanionCanvasPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.companionId != companionId ||
        oldDelegate.animState != animState;
  }
}
