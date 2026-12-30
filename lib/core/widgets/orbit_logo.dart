import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';

/// Official CodeOrbit brand logo component backed by the single canonical
/// brand asset (`assets/logo/codeorbit_official_logo.jpg`).
class CodeOrbitBrandLogo extends StatelessWidget {
  const CodeOrbitBrandLogo({
    super.key,
    this.size = 48,
    this.borderRadius,
    this.showBorder = true,
    this.onTap,
  });

  static const String officialAssetPath =
      'assets/logo/codeorbit_official_logo.jpg';

  final double size;
  final BorderRadius? borderRadius;
  final bool showBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(size * 0.24);
    Widget content = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: radius,
        border: showBorder
            ? Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
                width: 1,
              )
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        officialAssetPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, __, ___) => CustomPaint(
          painter: _OrbitLogoPainter(
            bracketColor: AppColors.primary,
            ringColor: AppColors.white,
            dotColor: AppColors.white,
            progress: 1.0,
          ),
        ),
      ),
    );

    if (onTap != null) {
      content = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    return content;
  }
}

/// Backward-compatible vector orbital emblem preserved for golden share cards
/// and animated splash/loading transitions. Use [CodeOrbitBrandLogo] for the
/// official static `< >` CodeOrbit brand mark.
class OrbitLogo extends StatelessWidget {
  const OrbitLogo({
    super.key,
    this.size = 64,
    this.bracketColor = AppColors.primary,
    this.ringColor = AppColors.white,
    this.dotColor = AppColors.white,
    this.progress = 1.0,
    this.dotAngle,
    this.bracketSlide = 1.0,
    this.bracketOpacity = 1.0,
    this.dotOpacity = 1.0,
    this.useOfficialAsset = false,
    this.onTap,
  });

  final double size;
  final Color bracketColor;
  final Color ringColor;
  final Color dotColor;
  final double progress;
  final double? dotAngle;
  final double bracketSlide;
  final double bracketOpacity;
  final double dotOpacity;
  final bool useOfficialAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (useOfficialAsset &&
        progress >= 1.0 &&
        bracketSlide >= 1.0 &&
        bracketOpacity >= 1.0) {
      return CodeOrbitBrandLogo(
        size: size,
        showBorder: size >= 28,
        onTap: onTap,
      );
    }

    Widget content = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _OrbitLogoPainter(
          bracketColor: bracketColor,
          ringColor: ringColor,
          dotColor: dotColor,
          progress: progress,
          dotAngle: dotAngle,
          bracketSlide: bracketSlide,
          bracketOpacity: bracketOpacity,
          dotOpacity: dotOpacity,
        ),
      ),
    );

    if (onTap != null) {
      content = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    return content;
  }
}

class _OrbitLogoPainter extends CustomPainter {
  _OrbitLogoPainter({
    required this.bracketColor,
    required this.ringColor,
    required this.dotColor,
    required this.progress,
    this.dotAngle,
    this.bracketSlide = 1.0,
    this.bracketOpacity = 1.0,
    this.dotOpacity = 1.0,
  });

  final Color bracketColor;
  final Color ringColor;
  final Color dotColor;
  final double progress;
  final double? dotAngle;
  final double bracketSlide;
  final double bracketOpacity;
  final double dotOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radiusX = size.width * 0.44;
    final radiusY = size.height * 0.22;

    if (progress > 0.0) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-math.pi / 6);

      final orbitPaint = Paint()
        ..color = ringColor.withValues(alpha: 0.85 * progress.clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, size.width * 0.035)
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: radiusX * 2,
        height: radiusY * 2,
      );
      canvas.drawArc(rect, 0, sweepAngle, false, orbitPaint);

      if (dotOpacity > 0.0) {
        final angle = dotAngle ?? sweepAngle;
        final dotX = radiusX * math.cos(angle);
        final dotY = radiusY * math.sin(angle);

        final dotPaint = Paint()
          ..color = dotColor.withValues(alpha: dotOpacity.clamp(0.0, 1.0))
          ..style = PaintingStyle.fill;

        final glowPaint = Paint()
          ..color = dotColor.withValues(alpha: 0.5 * dotOpacity.clamp(0.0, 1.0))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

        final dotRadius = math.max(2.5, size.width * 0.05);
        canvas.drawCircle(Offset(dotX, dotY), dotRadius * 1.5, glowPaint);
        canvas.drawCircle(Offset(dotX, dotY), dotRadius, dotPaint);
      }

      canvas.restore();
    }

    if (bracketOpacity > 0.0) {
      final bracketPaint = Paint()
        ..color = bracketColor.withValues(alpha: bracketOpacity.clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, size.width * 0.065)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final bracketWidth = size.width * 0.16;
      final bracketHeight = size.height * 0.28;
      final gap = size.width * 0.08;
      final slideOffset =
          (1.0 - bracketSlide.clamp(0.0, 1.0)) * (size.width * 0.35);

      final leftCenterX = center.dx - gap - slideOffset;
      final leftPath = Path()
        ..moveTo(leftCenterX, center.dy - bracketHeight / 2)
        ..lineTo(leftCenterX - bracketWidth, center.dy)
        ..lineTo(leftCenterX, center.dy + bracketHeight / 2);
      canvas.drawPath(leftPath, bracketPaint);

      final rightCenterX = center.dx + gap + slideOffset;
      final rightPath = Path()
        ..moveTo(rightCenterX, center.dy - bracketHeight / 2)
        ..lineTo(rightCenterX + bracketWidth, center.dy)
        ..lineTo(rightCenterX, center.dy + bracketHeight / 2);
      canvas.drawPath(rightPath, bracketPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitLogoPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.dotAngle != dotAngle ||
        oldDelegate.bracketColor != bracketColor ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.bracketSlide != bracketSlide ||
        oldDelegate.bracketOpacity != bracketOpacity ||
        oldDelegate.dotOpacity != dotOpacity;
  }
}
