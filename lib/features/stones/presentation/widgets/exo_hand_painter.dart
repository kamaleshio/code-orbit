import 'dart:math' as math;

import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';

/// Shared cybernetic hand / core canvas painter used by deploy finale overlay
/// and shareable stone milestone card.
class ExoHandPainter extends CustomPainter {
  const ExoHandPainter({
    required this.handCenter,
    required this.hexRadius,
    required this.socketCenters,
    required this.stoneStates,
    required this.pulseFactor,
    required this.starPhase,
    this.coreFusionProgress = 0.0,
  });

  final Offset handCenter;
  final double hexRadius;
  final List<Offset> socketCenters;
  final List<ReconciledStoneState> stoneStates;
  final double pulseFactor;
  final double starPhase;
  final double coreFusionProgress;

  static const _cyanCircuit = Color(0xFF22D3EE);

  @override
  void paint(Canvas canvas, Size size) {
    _paintStarfield(canvas, size);

    final unit = hexRadius; // proportional scale unit (~52px)
    final handPath = _buildOpenHandSilhouette(handCenter, unit);

    // Subtle outer cyan glow around the hand silhouette
    final slottedColors = stoneStates
        .where((s) => s.evaluation.unlocked)
        .map((s) => s.evaluation.definition.color)
        .toList();
    final auraColor = slottedColors.isEmpty
        ? _cyanCircuit
        : Color.lerp(_cyanCircuit, slottedColors.last, 0.45)!;

    // Subtle outer cyan halo around the hand silhouette
    canvas.drawPath(
      handPath,
      Paint()
        ..color = auraColor.withValues(
          alpha: 0.12 + slottedColors.length * 0.03,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.0
        ..strokeJoin = StrokeJoin.round,
    );

    // Matte-black titanium open hand fill
    const bodyGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF1A2232),
        Color(0xFF0E131E),
        Color(0xFF080B12),
      ],
    );
    final handBounds = handPath.getBounds();
    canvas.drawPath(
      handPath,
      Paint()
        ..shader = bodyGradient.createShader(handBounds)
        ..style = PaintingStyle.fill,
    );

    // Edge titanium bevel
    canvas.drawPath(
      handPath,
      Paint()
        ..color = _cyanCircuit.withValues(
          alpha: 0.32 + slottedColors.length * 0.06,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Glass dorsal palm core hexagon
    final glassVerts = List<Offset>.generate(6, (i) {
      final a = (math.pi / 3) * i - (math.pi / 2);
      return Offset(
        handCenter.dx + unit * 1.18 * math.cos(a),
        handCenter.dy + unit * 1.18 * math.sin(a),
      );
    });
    final glassPath = Path()..addPolygon(glassVerts, true);
    canvas.drawPath(
      glassPath,
      Paint()
        ..color = const Color(0xFF0F1B2E).withValues(alpha: 0.65)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      glassPath,
      Paint()
        ..color =
            _cyanCircuit.withValues(alpha: 0.28 + 0.05 * slottedColors.length)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Circuit lines extending from wrist & glass core up each finger
    _paintHandCircuits(canvas, handCenter, unit, slottedColors);

    // Radial socket power traces bleeding with each slotted Stone's color
    final hexRingPath = Path();
    for (var i = 0; i < socketCenters.length; i++) {
      final pt = socketCenters[i];
      if (i == 0) {
        hexRingPath.moveTo(pt.dx, pt.dy);
      } else {
        hexRingPath.lineTo(pt.dx, pt.dy);
      }

      final state = stoneStates[i];
      final stage = state.displayStage;
      final stoneColor = state.evaluation.definition.color;
      final traceColor = stage == StoneStage.release
          ? stoneColor
          : (stage == StoneStage.locked
              ? _cyanCircuit.withValues(alpha: 0.18)
              : Color.lerp(_cyanCircuit, stoneColor, 0.55)!
                  .withValues(alpha: stage == StoneStage.beta ? 0.65 : 0.35));

      canvas.drawLine(
        handCenter,
        pt,
        Paint()
          ..color = traceColor
          ..strokeWidth = stage == StoneStage.release ? 2.4 : 1.3
          ..strokeCap = StrokeCap.round,
      );

      // Colored bleed halo on the dorsal plate when Release is slotted
      if (stage == StoneStage.release) {
        canvas.drawCircle(
          pt,
          unit * 0.38,
          Paint()
            ..color = stoneColor.withValues(alpha: 0.18 * pulseFactor)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }
    }
    hexRingPath.close();

    canvas.drawPath(
      hexRingPath,
      Paint()
        ..color =
            auraColor.withValues(alpha: 0.25 + slottedColors.length * 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );

    // Central core reactor node (brightens when stones slot or during Deploy fusion)
    final coreGlowAlpha = coreFusionProgress > 0
        ? (0.5 + coreFusionProgress * 0.5).clamp(0.0, 1.0)
        : (0.2 + slottedColors.length * 0.1).clamp(0.0, 0.9);
    canvas.drawCircle(
      handCenter,
      unit * (0.24 + coreFusionProgress * 0.18),
      Paint()
        ..color = (coreFusionProgress > 0.3 ? Colors.white : auraColor)
            .withValues(alpha: coreGlowAlpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawCircle(
      handCenter,
      unit * 0.14,
      Paint()
        ..color = coreFusionProgress > 0.3 ? Colors.white : auraColor
        ..style = PaintingStyle.fill,
    );
  }

  void _paintStarfield(Canvas canvas, Size size) {
    const starCount = 34;
    for (var i = 0; i < starCount; i++) {
      final rx = ((i * 73 + 19) % 97) / 97.0;
      final ry = ((i * 41 + 11) % 89) / 89.0;
      final twinkle = 0.25 +
          0.55 * (0.5 + 0.5 * math.sin((starPhase * 2 * math.pi) + i * 0.9));
      canvas.drawCircle(
        Offset(rx * size.width, ry * size.height),
        (i % 3 == 0) ? 1.5 : 0.9,
        Paint()
          ..color = Colors.white.withValues(alpha: twinkle.clamp(0.1, 0.85)),
      );
    }
  }

  /// Constructs an original cybernetic open hand facing the viewer from wrist
  /// through 5 articulated digits (thumb left + 4 fingers upward).
  Path _buildOpenHandSilhouette(Offset c, double u) {
    final p = Path();
    p.moveTo(c.dx - u * 0.72, c.dy + u * 2.15);
    p.lineTo(c.dx - u * 0.86, c.dy + u * 1.15);

    p.quadraticBezierTo(
      c.dx - u * 1.45,
      c.dy + u * 0.78,
      c.dx - u * 1.88,
      c.dy + u * 0.16,
    );
    p.quadraticBezierTo(
      c.dx - u * 2.02,
      c.dy - u * 0.08,
      c.dx - u * 1.72,
      c.dy - u * 0.14,
    );
    p.lineTo(c.dx - u * 1.05, c.dy + u * 0.25);

    p.lineTo(c.dx - u * 1.08, c.dy - u * 1.78);
    p.quadraticBezierTo(
      c.dx - u * 1.06,
      c.dy - u * 2.05,
      c.dx - u * 0.76,
      c.dy - u * 2.02,
    );
    p.lineTo(c.dx - u * 0.58, c.dy - u * 0.92);

    p.lineTo(c.dx - u * 0.34, c.dy - u * 2.26);
    p.quadraticBezierTo(
      c.dx - u * 0.16,
      c.dy - u * 2.48,
      c.dx + u * 0.04,
      c.dy - u * 2.24,
    );
    p.lineTo(c.dx + u * 0.08, c.dy - u * 0.96);

    p.lineTo(c.dx + u * 0.36, c.dy - u * 2.04);
    p.quadraticBezierTo(
      c.dx + u * 0.56,
      c.dy - u * 2.24,
      c.dx + u * 0.72,
      c.dy - u * 1.98,
    );
    p.lineTo(c.dx + u * 0.62, c.dy - u * 0.84);

    p.lineTo(c.dx + u * 0.94, c.dy - u * 1.56);
    p.quadraticBezierTo(
      c.dx + u * 1.12,
      c.dy - u * 1.74,
      c.dx + u * 1.24,
      c.dy - u * 1.48,
    );
    p.lineTo(c.dx + u * 1.04, c.dy + u * 0.58);

    p.quadraticBezierTo(
      c.dx + u * 1.00,
      c.dy + u * 1.28,
      c.dx + u * 0.74,
      c.dy + u * 2.15,
    );
    p.close();
    return p;
  }

  void _paintHandCircuits(
    Canvas canvas,
    Offset c,
    double u,
    List<Color> slottedColors,
  ) {
    final baseColor = slottedColors.isEmpty
        ? _cyanCircuit.withValues(alpha: 0.42)
        : Color.lerp(_cyanCircuit, slottedColors.first, 0.35)!.withValues(
            alpha: (0.48 + slottedColors.length * 0.08).clamp(0.0, 0.95));

    final tracePaint = Paint()
      ..color = baseColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final fingerTips = [
      Offset(c.dx - u * 1.72, c.dy + u * 0.04),
      Offset(c.dx - u * 0.88, c.dy - u * 1.78),
      Offset(c.dx - u * 0.14, c.dy - u * 2.16),
      Offset(c.dx + u * 0.54, c.dy - u * 1.90),
      Offset(c.dx + u * 1.06, c.dy - u * 1.38),
    ];

    for (var i = 0; i < fingerTips.length; i++) {
      final tip = fingerTips[i];
      final color = i < slottedColors.length ? slottedColors[i] : baseColor;
      final paint = Paint()
        ..color =
            color.withValues(alpha: i < slottedColors.length ? 0.85 : 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = i < slottedColors.length ? 1.8 : 1.2
        ..strokeCap = StrokeCap.round;

      final mid = Offset(
        c.dx + (tip.dx - c.dx) * 0.55,
        c.dy + (tip.dy - c.dy) * 0.55,
      );
      canvas.drawLine(mid, tip, paint);
      canvas.drawCircle(tip, 2.2, Paint()..color = color);
    }

    canvas.drawLine(
      Offset(c.dx - u * 0.25, c.dy + u * 1.15),
      Offset(c.dx - u * 0.25, c.dy + u * 2.05),
      tracePaint,
    );
    canvas.drawLine(
      Offset(c.dx + u * 0.25, c.dy + u * 1.15),
      Offset(c.dx + u * 0.25, c.dy + u * 2.05),
      tracePaint,
    );
  }

  @override
  bool shouldRepaint(covariant ExoHandPainter oldDelegate) =>
      oldDelegate.pulseFactor != pulseFactor ||
      oldDelegate.starPhase != starPhase ||
      oldDelegate.coreFusionProgress != coreFusionProgress ||
      oldDelegate.stoneStates != stoneStates;
}
