import 'dart:math' as math;

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:flutter/material.dart';

/// Nine contextual animation states for the native [ThinkingOrb].
enum ThinkingOrbState {
  working,
  searching,
  solving,
  listening,
  connecting,
  weaving,
  composing,
  breathing,
  shaping,
}

/// Native Flutter canvas-based orbital state indicator supporting 9 distinct
/// behavioral animations, reduced motion, custom size, speed, theme, and pause.
class ThinkingOrb extends StatefulWidget {
  const ThinkingOrb({
    super.key,
    this.state = ThinkingOrbState.working,
    this.size = 56,
    this.speed = 1.0,
    this.dark = true,
    this.paused = false,
    this.label,
    this.accentColor,
  });

  final ThinkingOrbState state;
  final double size;
  final double speed;
  final bool dark;
  final bool paused;
  final String? label;
  final Color? accentColor;

  @override
  State<ThinkingOrb> createState() => _ThinkingOrbState();
}

class _ThinkingOrbState extends State<ThinkingOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Duration get _cycleDuration {
    final safeSpeed = widget.speed.clamp(0.2, 4.0);
    final baseMs = switch (widget.state) {
      ThinkingOrbState.breathing => 3200,
      ThinkingOrbState.listening => 2200,
      ThinkingOrbState.weaving => 2800,
      ThinkingOrbState.shaping => 2600,
      _ => 1800,
    };
    return Duration(milliseconds: (baseMs / safeSpeed).round());
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _cycleDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant ThinkingOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.speed != widget.speed || oldWidget.state != widget.state) {
      _controller.duration = _cycleDuration;
    }
    if (oldWidget.paused != widget.paused ||
        oldWidget.speed != widget.speed ||
        oldWidget.state != widget.state) {
      _syncTicker();
    }
  }

  void _syncTicker() {
    final reduce = MotionPolicy.resolve(context).reduced;
    if (reduce || widget.paused) {
      _controller.stop();
      if (reduce) {
        _controller.value = 0.28;
      }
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
    final accent = widget.accentColor ?? AppColors.primary;
    final reduced = MotionPolicy.resolve(context).reduced;

    final orb = Semantics(
      label: widget.label ?? 'Processing (${widget.state.name})',
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _ThinkingOrbPainter(
                state: widget.state,
                progress: reduced ? 0.28 : _controller.value,
                dark: widget.dark,
                accent: accent,
              ),
            );
          },
        ),
      ),
    );

    if (widget.label == null || widget.label!.trim().isEmpty) {
      return orb;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        orb,
        const SizedBox(height: 10),
        Text(
          widget.label!,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: widget.dark
                ? AppColors.darkTextSecondary
                : const Color(0xFF334155),
          ),
        ),
      ],
    );
  }
}

class _ThinkingOrbPainter extends CustomPainter {
  _ThinkingOrbPainter({
    required this.state,
    required this.progress,
    required this.dark,
    required this.accent,
  });

  final ThinkingOrbState state;
  final double progress;
  final bool dark;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.42;
    const tau = 2 * math.pi;
    final theta = progress * tau;

    final surfaceColor =
        dark ? const Color(0xFF171A21) : const Color(0xFFF1F5F9);
    final secondaryColor =
        dark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    // Subtle radial ambient backdrop
    final bgGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: dark ? 0.22 : 0.16),
          accent.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.3));
    canvas.drawCircle(center, radius * 1.25, bgGlow);

    switch (state) {
      case ThinkingOrbState.working:
        _paintWorking(canvas, center, radius, theta, surfaceColor);
      case ThinkingOrbState.searching:
        _paintSearching(canvas, center, radius, theta, secondaryColor);
      case ThinkingOrbState.solving:
        _paintSolving(canvas, center, radius, theta, secondaryColor);
      case ThinkingOrbState.listening:
        _paintListening(canvas, center, radius, progress);
      case ThinkingOrbState.connecting:
        _paintConnecting(canvas, center, radius, theta, secondaryColor);
      case ThinkingOrbState.weaving:
        _paintWeaving(canvas, center, radius, theta);
      case ThinkingOrbState.composing:
        _paintComposing(canvas, center, radius, progress, secondaryColor);
      case ThinkingOrbState.breathing:
        _paintBreathing(canvas, center, radius, theta, surfaceColor);
      case ThinkingOrbState.shaping:
        _paintShaping(canvas, center, radius, theta, surfaceColor);
    }
  }

  void _paintWorking(
    Canvas canvas,
    Offset center,
    double radius,
    double theta,
    Color surfaceColor,
  ) {
    final corePaint = Paint()..color = surfaceColor;
    canvas.drawCircle(center, radius * 0.56, corePaint);

    final arcPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.8, radius * 0.12)
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.94),
      theta,
      math.pi * 1.15,
      false,
      arcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.72),
      -theta * 1.4,
      math.pi * 0.9,
      false,
      arcPaint..color = accent.withValues(alpha: 0.55),
    );

    final pulse = 0.24 + 0.08 * math.sin(theta * 2);
    canvas.drawCircle(center, radius * pulse, Paint()..color = accent);
  }

  void _paintSearching(
    Canvas canvas,
    Offset center,
    double radius,
    double theta,
    Color secondaryColor,
  ) {
    final ringPaint = Paint()
      ..color = secondaryColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, radius * 0.07);
    canvas.drawCircle(center, radius * 0.92, ringPaint);
    canvas.drawCircle(center, radius * 0.56, ringPaint);

    final sweepPaint = Paint()
      ..color = accent.withValues(alpha: 0.38)
      ..style = PaintingStyle.fill;
    final sweepPath = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: radius * 0.92),
        theta,
        math.pi * 0.45,
        false,
      )
      ..close();
    canvas.drawPath(sweepPath, sweepPaint);

    final pingOffset = Offset(
      center.dx + radius * 0.74 * math.cos(theta + 0.22),
      center.dy + radius * 0.74 * math.sin(theta + 0.22),
    );
    canvas.drawCircle(
      pingOffset,
      math.max(2.0, radius * 0.14),
      Paint()..color = accent,
    );
  }

  void _paintSolving(
    Canvas canvas,
    Offset center,
    double radius,
    double theta,
    Color secondaryColor,
  ) {
    const sides = 6;
    final outerPts = <Offset>[];
    final innerPts = <Offset>[];
    for (var i = 0; i < sides; i++) {
      final a = theta + (i * 2 * math.pi / sides);
      outerPts.add(
        Offset(
          center.dx + radius * 0.92 * math.cos(a),
          center.dy + radius * 0.92 * math.sin(a),
        ),
      );
      innerPts.add(
        Offset(
          center.dx + radius * 0.46 * math.cos(-a),
          center.dy + radius * 0.46 * math.sin(-a),
        ),
      );
    }

    final edgePaint = Paint()
      ..color = accent.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, radius * 0.08)
      ..strokeJoin = StrokeJoin.round;

    final outerPath = Path()..addPolygon(outerPts, true);
    final innerPath = Path()..addPolygon(innerPts, true);
    canvas.drawPath(outerPath, edgePaint);
    canvas.drawPath(
      innerPath,
      edgePaint..color = secondaryColor.withValues(alpha: 0.75),
    );

    final vertexPaint = Paint()..color = accent;
    for (final pt in outerPts) {
      canvas.drawCircle(pt, math.max(1.8, radius * 0.1), vertexPaint);
    }
  }

  void _paintListening(
    Canvas canvas,
    Offset center,
    double radius,
    double progress,
  ) {
    for (var wave = 0; wave < 3; wave++) {
      final phase = (progress + wave / 3.0) % 1.0;
      final waveRadius = radius * (0.25 + phase * 0.78);
      final alpha = (1.0 - phase).clamp(0.0, 1.0) * 0.85;
      canvas.drawCircle(
        center,
        waveRadius,
        Paint()
          ..color = accent.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.5, radius * 0.1),
      );
    }
    canvas.drawCircle(center, radius * 0.24, Paint()..color = accent);
  }

  void _paintConnecting(
    Canvas canvas,
    Offset center,
    double radius,
    double theta,
    Color secondaryColor,
  ) {
    final p1 = Offset(
      center.dx + radius * 0.72 * math.cos(theta),
      center.dy + radius * 0.42 * math.sin(theta),
    );
    final p2 = Offset(
      center.dx - radius * 0.72 * math.cos(theta),
      center.dy - radius * 0.42 * math.sin(theta),
    );

    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = accent.withValues(alpha: 0.65)
        ..strokeWidth = math.max(1.6, radius * 0.09)
        ..strokeCap = StrokeCap.round,
    );

    final trackPaint = Paint()
      ..color = secondaryColor.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, radius * 0.06);
    canvas.drawCircle(center, radius * 0.86, trackPaint);

    canvas.drawCircle(
        p1, math.max(2.5, radius * 0.18), Paint()..color = accent);
    canvas.drawCircle(
      p2,
      math.max(2.5, radius * 0.18),
      Paint()..color = dark ? Colors.white : const Color(0xFF0F172A),
    );
  }

  void _paintWeaving(
    Canvas canvas,
    Offset center,
    double radius,
    double theta,
  ) {
    final ribbonPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, radius * 0.09)
      ..strokeCap = StrokeCap.round;

    for (var strand = 0; strand < 2; strand++) {
      final path = Path();
      final phase = strand * math.pi;
      const steps = 36;
      for (var i = 0; i <= steps; i++) {
        final t = (i / steps) * 2 * math.pi;
        final x = center.dx + radius * 0.84 * math.sin(t + theta + phase);
        final y = center.dy + radius * 0.62 * math.sin(2 * t + theta);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        ribbonPaint
          ..color = strand == 0 ? accent : accent.withValues(alpha: 0.48),
      );
    }
  }

  void _paintComposing(
    Canvas canvas,
    Offset center,
    double radius,
    double progress,
    Color secondaryColor,
  ) {
    final pageRect = Rect.fromCenter(
      center: center,
      width: radius * 1.18,
      height: radius * 1.46,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(pageRect, Radius.circular(radius * 0.2)),
      Paint()
        ..color = secondaryColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.4, radius * 0.08),
    );

    final linePaint = Paint()
      ..color = accent
      ..strokeWidth = math.max(1.6, radius * 0.1)
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 3; i++) {
      final y = center.dy - radius * 0.32 + i * radius * 0.32;
      final fill = ((progress * 3) - i).clamp(0.15, 1.0);
      final left = center.dx - radius * 0.36;
      final right = left + radius * 0.72 * fill;
      canvas.drawLine(Offset(left, y), Offset(right, y), linePaint);
    }
  }

  void _paintBreathing(
    Canvas canvas,
    Offset center,
    double radius,
    double theta,
    Color surfaceColor,
  ) {
    final breath = 0.58 + 0.22 * (0.5 + 0.5 * math.sin(theta));
    canvas.drawCircle(
      center,
      radius * (breath + 0.14),
      Paint()
        ..color = accent.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.6, radius * 0.09),
    );
    canvas.drawCircle(
      center,
      radius * breath,
      Paint()..color = accent.withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      center,
      radius * breath * 0.45,
      Paint()..color = surfaceColor,
    );
  }

  void _paintShaping(
    Canvas canvas,
    Offset center,
    double radius,
    double theta,
    Color surfaceColor,
  ) {
    final morph = 0.5 + 0.5 * math.sin(theta);
    final cornerRadius = radius * (0.22 + 0.68 * morph);
    final side = radius * 1.44;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(theta * 0.5);
    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: side, height: side),
      Radius.circular(cornerRadius),
    );
    canvas.drawRRect(rrect, Paint()..color = surfaceColor);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.8, radius * 0.11),
    );
    canvas.drawCircle(Offset.zero, radius * 0.2, Paint()..color = accent);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ThinkingOrbPainter oldDelegate) {
    return oldDelegate.state != state ||
        oldDelegate.progress != progress ||
        oldDelegate.dark != dark ||
        oldDelegate.accent != accent;
  }
}
