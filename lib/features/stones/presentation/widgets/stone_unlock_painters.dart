import 'dart:math' as math;

import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:flutter/material.dart';

/// Stage-specific vector background and socket choreography painters for each
/// of the six Stone slot-in sequences (pure 60fps Canvas, zero bitmaps).
class StoneUnlockStageVisual extends StatelessWidget {
  const StoneUnlockStageVisual({
    required this.stoneId,
    required this.definition,
    required this.progress,
    super.key,
  });

  final StoneId stoneId;
  final StoneDefinition definition;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      width: double.infinity,
      child: CustomPaint(
        painter: _StoneScenePainter(
          stoneId: stoneId,
          color: definition.color,
          glyph: definition.glyph,
          progress: progress,
        ),
      ),
    );
  }
}

class _StoneScenePainter extends CustomPainter {
  const _StoneScenePainter({
    required this.stoneId,
    required this.color,
    required this.glyph,
    required this.progress,
  });

  final StoneId stoneId;
  final Color color;
  final String glyph;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.48);

    switch (stoneId) {
      case StoneId.uptimeStone:
        _paintUptime(canvas, size, center);
      case StoneId.kernelStone:
        _paintKernel(canvas, size, center);
      case StoneId.pointerStone:
        _paintPointer(canvas, size, center);
      case StoneId.compilerStone:
        _paintCompiler(canvas, size, center);
      case StoneId.daemonStone:
        _paintDaemon(canvas, size, center);
      case StoneId.runtimeStone:
        _paintRuntime(canvas, size, center);
    }
  }

  void _paintUptime(Canvas canvas, Size size, Offset center) {
    // 1. Sweeping green ECG waveform across the width
    final ecgT = Curves.easeInOut.transform((progress * 1.15).clamp(0.0, 1.0));
    final ecgY = center.dy + 68;
    final ecgPath = Path();
    const samples = 80;
    final maxX = size.width * ecgT;
    for (var i = 0; i <= samples; i++) {
      final frac = i / samples;
      final x = frac * size.width;
      if (x > maxX) break;
      // 3 distinct heartbeat QRS spikes around 0.25, 0.50, 0.75
      var offset = 0.0;
      for (final beatCenter in const [0.25, 0.50, 0.75]) {
        final d = frac - beatCenter;
        if (d.abs() < 0.045) {
          offset -=
              math.sin((d / 0.045) * math.pi) * 26.0 * (d < 0 ? 0.5 : -1.0);
        }
      }
      if (i == 0) {
        ecgPath.moveTo(x, ecgY + offset);
      } else {
        ecgPath.lineTo(x, ecgY + offset);
      }
    }
    canvas.drawPath(
      ecgPath,
      Paint()
        ..color = color.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // 2. Three brightness beats lighting the gem
    final beats = (progress >= 0.25 ? 1 : 0) +
        (progress >= 0.50 ? 1 : 0) +
        (progress >= 0.75 ? 1 : 0);
    final gemBrightness = (0.25 + beats * 0.25).clamp(0.0, 1.0);
    final beatPulse = progress >= 0.75
        ? Curves.easeOut.transform(((progress - 0.75) / 0.25).clamp(0.0, 1.0))
        : 0.0;

    if (beatPulse > 0) {
      canvas.drawCircle(
        center,
        42 + beatPulse * 38,
        Paint()
          ..color = color.withValues(alpha: (1 - beatPulse) * 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }

    _drawHexGem(canvas, center, 40, color, gemBrightness, glyph);
  }

  void _paintKernel(Canvas canvas, Size size, Offset center) {
    // Energy rings + spinning socket lock + flash
    final ringWave = (progress * 1.4).clamp(0.0, 1.0);
    for (var i = 0; i < 3; i++) {
      final t = (ringWave - i * 0.18).clamp(0.0, 1.0);
      if (t > 0 && t < 1) {
        canvas.drawCircle(
          center,
          36 + t * 75,
          Paint()
            ..color = color.withValues(alpha: (1 - t) * 0.65)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.0 * (1 - t * 0.5),
        );
      }
    }

    // Spinning outer mechanical lock ring
    final spinAngle = progress * math.pi * 2.5;
    final lockRect = Rect.fromCircle(center: center, radius: 54);
    for (var i = 0; i < 4; i++) {
      canvas.drawArc(
        lockRect,
        spinAngle + i * (math.pi / 2),
        math.pi / 3.2,
        false,
        Paint()
          ..color = color.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round,
      );
    }

    // Shockwave flash around 0.65
    if (progress > 0.60 && progress < 0.85) {
      final flashT = math.sin(((progress - 0.60) / 0.25) * math.pi);
      canvas.drawCircle(
        center,
        85 * flashT,
        Paint()
          ..color = Colors.white.withValues(alpha: flashT * 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }

    _drawHexGem(
      canvas,
      center,
      40,
      color,
      Curves.easeOut.transform(progress),
      glyph,
    );
  }

  void _paintPointer(Canvas canvas, Size size, Offset center) {
    final socketCenter = center;
    final startPos = Offset(size.width * 0.12, center.dy + 56);
    final ctrl = Offset(size.width * 0.35, center.dy - 75);
    final flightT = const Interval(0.0, 0.72, curve: Curves.easeInOutCubic)
        .transform(progress);

    // Target socket ring
    canvas.drawCircle(
      socketCenter,
      44,
      Paint()
        ..color = color.withValues(alpha: 0.35 + flightT * 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final pos = _quadBezier(startPos, ctrl, socketCenter, flightT);

    // Cursor trail dots
    for (var i = 1; i <= 6; i++) {
      final t = (flightT - i * 0.045).clamp(0.0, 1.0);
      final tp = _quadBezier(startPos, ctrl, socketCenter, t);
      canvas.drawCircle(
        tp,
        4.0 - i * 0.45,
        Paint()
          ..color = color.withValues(alpha: (0.65 - i * 0.09).clamp(0.0, 1.0)),
      );
    }

    // Dragged gem
    _drawHexGem(
      canvas,
      pos,
      28 + flightT * 12,
      color,
      0.5 + flightT * 0.5,
      glyph,
    );

    // Vector cursor arrow ahead of gem during flight
    if (flightT < 0.96) {
      final arrowTip = pos + const Offset(20, -18);
      final arrow = Path()
        ..moveTo(arrowTip.dx, arrowTip.dy)
        ..lineTo(arrowTip.dx - 16, arrowTip.dy + 7)
        ..lineTo(arrowTip.dx - 10, arrowTip.dy + 11)
        ..lineTo(arrowTip.dx - 14, arrowTip.dy + 19)
        ..close();
      canvas.drawPath(arrow, Paint()..color = Colors.white);
    }

    // Ripple on socket lock
    if (progress > 0.72) {
      final rt = ((progress - 0.72) / 0.28).clamp(0.0, 1.0);
      canvas.drawCircle(
        socketCenter,
        44 + rt * 45,
        Paint()
          ..color = color.withValues(alpha: (1 - rt) * 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    }
  }

  void _paintCompiler(Canvas canvas, Size size, Offset center) {
    // Scrolling pseudo-code lines in background
    final scrollShift = (progress * 120) % 24;
    for (var row = 0; row < 7; row++) {
      final y = 26.0 + row * 28.0 - scrollShift * 0.4;
      final lineWidth = 70.0 + ((row * 37) % 110);
      final indent = (row % 3) * 16.0;
      canvas.drawLine(
        Offset(24 + indent, y),
        Offset(24 + indent + lineWidth, y),
        Paint()
          ..color = color.withValues(alpha: 0.14)
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round,
      );
    }

    // Snap flash once bar fills at 0.70
    final snapT = const Interval(0.66, 0.92, curve: Curves.easeOutBack)
        .transform(progress);
    if (progress > 0.68 && progress < 0.90) {
      final flash = math.sin(((progress - 0.68) / 0.22) * math.pi);
      canvas.drawCircle(
        center,
        72 * flash,
        Paint()
          ..color = color.withValues(alpha: flash * 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      );
    }

    _drawHexGem(
      canvas,
      center,
      32 + snapT * 10,
      color,
      0.35 + snapT * 0.65,
      glyph,
    );
  }

  void _paintDaemon(Canvas canvas, Size size, Offset center) {
    // Rising warm orange embers + subtle flicker fade-in
    final flicker =
        progress < 0.70 ? 0.45 + 0.35 * math.sin(progress * 38.0).abs() : 1.0;

    for (var i = 0; i < 14; i++) {
      final seed = (i * 53 + 17) % 100 / 100.0;
      final cycle = (progress * 1.4 + seed) % 1.0;
      final ex = center.dx + (seed - 0.5) * 150;
      final ey = (center.dy + 90) - cycle * 165;
      canvas.drawCircle(
        Offset(ex, ey),
        2.0 + (i % 3) * 0.9,
        Paint()..color = color.withValues(alpha: (1 - cycle) * 0.8),
      );
    }

    _drawHexGem(
      canvas,
      center,
      40,
      color,
      (progress * flicker).clamp(0.15, 1.0),
      glyph,
    );
  }

  void _paintRuntime(Canvas canvas, Size size, Offset center) {
    final matT =
        const Interval(0.48, 0.95, curve: Curves.easeOut).transform(progress);

    if (progress > 0.55) {
      final pulse = ((progress - 0.55) / 0.45).clamp(0.0, 1.0);
      canvas.drawCircle(
        center,
        36 + pulse * 48,
        Paint()
          ..color = color.withValues(alpha: (1 - pulse) * 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8,
      );
    }

    _drawHexGem(
      canvas,
      center,
      40,
      color,
      0.15 + matT * 0.85,
      glyph,
    );
  }

  Offset _quadBezier(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1 - t;
    return p0 * (u * u) + p1 * (2 * u * t) + p2 * (t * t);
  }

  void _drawHexGem(
    Canvas canvas,
    Offset center,
    double radius,
    Color stoneColor,
    double intensity,
    String label,
  ) {
    final verts = List<Offset>.generate(6, (i) {
      final a = (math.pi / 3) * i - (math.pi / 2);
      return Offset(
        center.dx + radius * math.cos(a),
        center.dy + radius * math.sin(a),
      );
    });
    final path = Path()..addPolygon(verts, true);

    canvas.drawCircle(
      center,
      radius * 1.25,
      Paint()
        ..color = stoneColor.withValues(alpha: 0.35 * intensity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Color.lerp(const Color(0xFF141A24), stoneColor, intensity)!
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Color.lerp(stoneColor, Colors.white, 0.4 * intensity)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: AppTypography.codeSmall.copyWith(
          fontSize: (radius * 0.50).clamp(12.0, 22.0),
          fontWeight: FontWeight.w800,
          color: Colors.white
              .withValues(alpha: (0.4 + 0.6 * intensity).clamp(0.0, 1.0)),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _StoneScenePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.stoneId != stoneId;
}
