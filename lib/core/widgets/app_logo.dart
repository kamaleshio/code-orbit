import 'package:flutter/material.dart';

/// Shared Code Orbit application brand logo widget.
///
/// Renders the official transparent gold `< >` artwork cleanly using
/// [BoxFit.contain] with transparent surroundings, preserved aspect ratio,
/// centered alignment, and zero clipping or enclosing black box.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 44,
    this.width,
    this.height,
    this.semanticLabel = 'Code Orbit logo',
    this.animate = false,
    this.tint,
    this.onTap,
  });

  /// Canonical transparent PNG brand mark asset.
  static const String officialAssetPath =
      'assets/logo/codeorbit_official_logo.png';

  final double size;
  final double? width;
  final double? height;
  final String semanticLabel;
  final bool animate;
  final Color? tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = width ?? size;
    final effectiveHeight = height ?? size;

    Widget artwork = SizedBox(
      width: effectiveWidth,
      height: effectiveHeight,
      child: Center(
        child: Image.asset(
          officialAssetPath,
          width: effectiveWidth,
          height: effectiveHeight,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          filterQuality: FilterQuality.high,
          color: tint,
          colorBlendMode: tint != null ? BlendMode.srcIn : null,
          errorBuilder: (_, __, ___) => CustomPaint(
            size: Size(effectiveWidth, effectiveHeight),
            painter: _FallbackBracketsPainter(
              color: tint ?? const Color(0xFFFED908),
            ),
          ),
        ),
      ),
    );

    if (animate) {
      artwork = TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.94, end: 1.0),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, scale, child) => Transform.scale(
          scale: scale,
          child: child,
        ),
        child: artwork,
      );
    }

    Widget result = Semantics(
      image: true,
      label: semanticLabel,
      child: artwork,
    );

    if (onTap != null) {
      result = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: result,
      );
    }

    return result;
  }
}

class _FallbackBracketsPainter extends CustomPainter {
  const _FallbackBracketsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = (s * 0.14).clamp(2.0, 12.0);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final left = Path()
      ..moveTo(size.width * 0.38, size.height * 0.24)
      ..lineTo(size.width * 0.16, size.height * 0.50)
      ..lineTo(size.width * 0.38, size.height * 0.76);

    final right = Path()
      ..moveTo(size.width * 0.62, size.height * 0.24)
      ..lineTo(size.width * 0.84, size.height * 0.50)
      ..lineTo(size.width * 0.62, size.height * 0.76);

    canvas.drawPath(left, paint);
    canvas.drawPath(right, paint);
  }

  @override
  bool shouldRepaint(covariant _FallbackBracketsPainter oldDelegate) =>
      oldDelegate.color != color;
}
