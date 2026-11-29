import 'dart:math' as math;

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Wraps the user's profile avatar with a glowing Singularity Architect
/// black-hole accretion ring once the 7-day Production Trial is verified.
class SingularityAvatarFrame extends StatefulWidget {
  const SingularityAvatarFrame({
    required this.active,
    required this.reduceMotion,
    required this.child,
    super.key,
  });

  final bool active;
  final bool reduceMotion;
  final Widget child;

  @override
  State<SingularityAvatarFrame> createState() => _SingularityAvatarFrameState();
}

class _SingularityAvatarFrameState extends State<SingularityAvatarFrame>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(SingularityAvatarFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _syncController();
    }
  }

  void _syncController() {
    if (widget.active && !widget.reduceMotion) {
      _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 3600),
      );
      if (!_controller!.isAnimating) {
        _controller!.repeat();
      }
    } else {
      _controller?.stop();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;

    final controller = _controller;
    return Semantics(
      label: 'Singularity Architect frame active',
      child: SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (controller != null && !widget.reduceMotion)
              AnimatedBuilder(
                animation: controller,
                builder: (context, _) => CustomPaint(
                  size: const Size(40, 40),
                  painter: _SingularityRingPainter(phase: controller.value),
                ),
              )
            else
              const CustomPaint(
                size: Size(40, 40),
                painter: _SingularityRingPainter(phase: 0.0),
              ),
            widget.child,
          ],
        ),
      ),
    );
  }
}

class _SingularityRingPainter extends CustomPainter {
  const _SingularityRingPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.shortestSide / 2 - 1.5;

    // Subtle event horizon backing halo.
    canvas.drawCircle(
      center,
      outerR,
      Paint()
        ..color = const Color(0xFFA855F7).withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    // Sweeping cyan-to-gold arc.
    final angle = phase * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerR),
      angle,
      math.pi * 1.15,
      false,
      Paint()
        ..shader = const SweepGradient(
          colors: [
            Color(0xFFA855F7),
            Color(0xFF22D3EE),
            AppColors.primary,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: outerR))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Orbiting singularity mote.
    final mote = Offset(
      center.dx + outerR * math.cos(angle + math.pi * 1.15),
      center.dy + outerR * math.sin(angle + math.pi * 1.15),
    );
    canvas.drawCircle(mote, 2.2, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(_SingularityRingPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
