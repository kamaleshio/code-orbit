import 'dart:math' as math;

import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Bespoke vector emblem for each tier of the Rarity Badge ladder.
class RarityBadgeEmblem extends StatefulWidget {
  const RarityBadgeEmblem({
    required this.badgeId,
    required this.earned,
    required this.reduceMotion,
    this.size = 24,
    super.key,
  });

  final RarityBadgeId badgeId;
  final bool earned;
  final bool reduceMotion;
  final double size;

  static Color colorFor(RarityBadgeId badgeId) => switch (badgeId) {
        RarityBadgeId.singleStone => const Color(0xFFCD7F32),
        RarityBadgeId.tripleStack => const Color(0xFFCBD5E1),
        RarityBadgeId.fullStack => AppColors.primary,
        RarityBadgeId.singularityArchitect => const Color(0xFFA855F7),
      };

  @override
  State<RarityBadgeEmblem> createState() => _RarityBadgeEmblemState();
}

class _RarityBadgeEmblemState extends State<RarityBadgeEmblem>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  bool get _shouldAnimate =>
      widget.earned &&
      !widget.reduceMotion &&
      (widget.badgeId == RarityBadgeId.fullStack ||
          widget.badgeId == RarityBadgeId.singularityArchitect);

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(RarityBadgeEmblem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.earned != widget.earned ||
        oldWidget.reduceMotion != widget.reduceMotion ||
        oldWidget.badgeId != widget.badgeId) {
      _syncController();
    }
  }

  void _syncController() {
    if (_shouldAnimate) {
      _controller ??= AnimationController(
        vsync: this,
        duration: widget.badgeId == RarityBadgeId.singularityArchitect
            ? const Duration(milliseconds: 3200)
            : const Duration(milliseconds: 6000),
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
    if (!widget.earned) {
      return SvgPicture.asset(
        FigmaAssets.singleStoneMark,
        width: widget.size,
        height: widget.size,
      );
    }
    final controller = _controller;
    if (controller == null || !_shouldAnimate) {
      return CustomPaint(
        size: Size.square(widget.size),
        painter: _RarityBadgePainter(
          badgeId: widget.badgeId,
          earned: widget.earned,
          phase: 0.0,
        ),
      );
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => CustomPaint(
        size: Size.square(widget.size),
        painter: _RarityBadgePainter(
          badgeId: widget.badgeId,
          earned: widget.earned,
          phase: controller.value,
        ),
      ),
    );
  }
}

class _RarityBadgePainter extends CustomPainter {
  const _RarityBadgePainter({
    required this.badgeId,
    required this.earned,
    required this.phase,
  });

  final RarityBadgeId badgeId;
  final bool earned;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.44;
    final color = earned
        ? RarityBadgeEmblem.colorFor(badgeId)
        : AppColors.darkTextSecondary.withValues(alpha: 0.45);

    // Outer metallic/orbital ring.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: earned ? 0.2 : 0.08)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = earned ? 2.0 : 1.2,
    );

    if (!earned) {
      // Subtle dormant inner hex.
      _drawHex(canvas, center, radius * 0.48, 0.0, color, filled: false);
      return;
    }

    switch (badgeId) {
      case RarityBadgeId.singleStone:
        _drawHex(canvas, center, radius * 0.52, -math.pi / 2, color,
            filled: true);
      case RarityBadgeId.tripleStack:
        for (var i = -1; i <= 1; i++) {
          final dy = i * radius * 0.28;
          final w = radius * (0.58 - i.abs() * 0.1);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(center.dx, center.dy + dy),
                width: w * 2,
                height: radius * 0.22,
              ),
              const Radius.circular(2),
            ),
            Paint()..color = color,
          );
        }
      case RarityBadgeId.fullStack:
        final angle = phase * 2 * math.pi;
        _drawHex(canvas, center, radius * 0.56, angle, color, filled: true);
        canvas.drawCircle(
          center,
          radius * 0.18,
          Paint()..color = Colors.white,
        );
      case RarityBadgeId.singularityArchitect:
        // Gravitational black-hole core + orbiting accretion speck.
        canvas.drawCircle(
          center,
          radius * 0.42,
          Paint()..color = Colors.black,
        );
        canvas.drawCircle(
          center,
          radius * 0.46,
          Paint()
            ..color = const Color(0xFF22D3EE).withValues(alpha: 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        final orbitAngle = phase * 2 * math.pi;
        final orbPos = Offset(
          center.dx + radius * 0.72 * math.cos(orbitAngle),
          center.dy + radius * 0.72 * math.sin(orbitAngle),
        );
        canvas.drawCircle(
          orbPos,
          radius * 0.16,
          Paint()..color = AppColors.primary,
        );
    }
  }

  void _drawHex(
    Canvas canvas,
    Offset center,
    double r,
    double startAngle,
    Color color, {
    required bool filled,
  }) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final a = startAngle + i * math.pi / 3;
      final pt =
          Offset(center.dx + r * math.cos(a), center.dy + r * math.sin(a));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    if (filled) {
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.85));
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }
  }

  @override
  bool shouldRepaint(_RarityBadgePainter oldDelegate) =>
      oldDelegate.badgeId != badgeId ||
      oldDelegate.earned != earned ||
      oldDelegate.phase != phase;
}
