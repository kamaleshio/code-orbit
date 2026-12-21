import 'dart:math' as math;

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:flutter/material.dart';

/// Visual equip/unlock presentation state for [StoneWidget].
enum StoneVisualState {
  locked,
  unlocked,
  equipped,
}

/// Single authoritative renderer for every Stone across cards, detail sheets,
/// unlock previews, Exo-Hand sockets, and share cards.
class StoneWidget extends StatelessWidget {
  const StoneWidget({
    required this.definition,
    required this.stage,
    this.visualState,
    this.size = 54,
    this.glowIntensity = 1.0,
    this.showGlyph = true,
    super.key,
  });

  final StoneDefinition definition;
  final StoneStage stage;
  final StoneVisualState? visualState;
  final double size;
  final double glowIntensity;
  final bool showGlyph;

  StoneVisualState get effectiveVisualState {
    if (stage == StoneStage.locked) return StoneVisualState.locked;
    return visualState ?? StoneVisualState.unlocked;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveState = effectiveVisualState;
    final isLocked = effectiveState == StoneVisualState.locked;
    final isEquipped = effectiveState == StoneVisualState.equipped;
    final glyphColor = isLocked
        ? AppColors.darkTextTertiary
        : Color.lerp(Colors.white, definition.color, 0.2)!;

    return Semantics(
      label:
          '${definition.name}, stage ${stage.label}${isEquipped ? ', equipped' : ''}',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _CanonicalStonePainter(
            definition: definition,
            stage: stage,
            visualState: effectiveState,
            glowIntensity: glowIntensity,
          ),
          child: showGlyph && size >= 24
              ? Center(
                  child: Text(
                    definition.glyph,
                    style: AppTypography.codeSmall.copyWith(
                      fontSize: (size * 0.25).clamp(8.5, 22.0),
                      fontWeight: FontWeight.w800,
                      color: glyphColor,
                      height: 1.0,
                      shadows: isLocked
                          ? null
                          : [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.72),
                                blurRadius: 4,
                              ),
                            ],
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _CanonicalStonePainter extends CustomPainter {
  const _CanonicalStonePainter({
    required this.definition,
    required this.stage,
    required this.visualState,
    required this.glowIntensity,
  });

  final StoneDefinition definition;
  final StoneStage stage;
  final StoneVisualState visualState;
  final double glowIntensity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.43;
    final isLocked = visualState == StoneVisualState.locked;
    final isEquipped = visualState == StoneVisualState.equipped;

    final outerVerts = _shapeVertices(definition.shape, center, radius);
    final innerVerts = _shapeVertices(definition.shape, center, radius * 0.54);
    final outerPath = Path()..addPolygon(outerVerts, true);
    final innerPath = Path()..addPolygon(innerVerts, true);

    if (!isLocked) {
      final auraAlpha = switch (stage) {
        StoneStage.draft => 0.14,
        StoneStage.beta => 0.26,
        StoneStage.release => isEquipped ? 0.48 : 0.36,
        StoneStage.locked => 0.0,
      };
      canvas.drawCircle(
        center,
        radius * (isEquipped ? 1.16 : 1.06),
        Paint()
          ..color = definition.glowColor
              .withValues(alpha: (auraAlpha * glowIntensity).clamp(0.0, 0.72))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }

    if (isEquipped) {
      canvas.drawCircle(
        center,
        radius * 1.06,
        Paint()
          ..color = AppColors.primary.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (size.width * 0.032).clamp(1.0, 2.2),
      );
    }

    final baseAlpha = switch (stage) {
      StoneStage.locked => 0.09,
      StoneStage.draft => 0.34,
      StoneStage.beta => 0.64,
      StoneStage.release => 0.96,
    };

    final outerBounds = outerPath.getBounds();
    final bodyPaint = Paint()..style = PaintingStyle.fill;
    if (isLocked) {
      bodyPaint.color = const Color(0xFF141A24);
    } else {
      bodyPaint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: definition.gradient
            .map((c) => c.withValues(alpha: baseAlpha))
            .toList(),
      ).createShader(outerBounds);
    }
    canvas.drawPath(outerPath, bodyPaint);

    if (!isLocked) {
      final count = outerVerts.length;
      for (var i = 0; i < count; i++) {
        final next = (i + 1) % count;
        final facet = Path()
          ..moveTo(outerVerts[i].dx, outerVerts[i].dy)
          ..lineTo(outerVerts[next].dx, outerVerts[next].dy)
          ..lineTo(innerVerts[next].dx, innerVerts[next].dy)
          ..lineTo(innerVerts[i].dx, innerVerts[i].dy)
          ..close();
        final shade = (i.isEven ? Colors.white : Colors.black)
            .withValues(alpha: i == 0 || i == count - 1 ? 0.22 : 0.14);
        canvas.drawPath(facet, Paint()..color = shade);
      }

      canvas.drawPath(
        innerPath,
        Paint()
          ..color = Colors.white.withValues(
            alpha: stage == StoneStage.release ? 0.22 : 0.10,
          ),
      );
    }

    final strokeColor = isLocked
        ? AppColors.darkBorder
        : Color.lerp(
            definition.color,
            Colors.white,
            stage == StoneStage.release ? 0.45 : 0.22,
          )!;
    canvas.drawPath(
      outerPath,
      Paint()
        ..color = strokeColor.withValues(alpha: isLocked ? 0.85 : 0.96)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (stage == StoneStage.release
            ? (size.width * 0.04).clamp(1.2, 2.4)
            : (size.width * 0.03).clamp(1.0, 1.6)),
    );

    if (!isLocked) {
      canvas.drawPath(
        innerPath,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.30)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (size.width * 0.02).clamp(0.7, 1.2),
      );
    }
  }

  List<Offset> _shapeVertices(StoneShape shape, Offset center, double r) {
    return switch (shape) {
      StoneShape.hexagon => _regularPolygon(center, r, 6, -math.pi / 2),
      StoneShape.diamond => [
          Offset(center.dx, center.dy - r),
          Offset(center.dx + r * 0.84, center.dy),
          Offset(center.dx, center.dy + r),
          Offset(center.dx - r * 0.84, center.dy),
        ],
      StoneShape.octagon => _regularPolygon(center, r, 8, -math.pi / 8),
      StoneShape.prism => [
          Offset(center.dx - r * 0.56, center.dy - r * 0.88),
          Offset(center.dx + r * 0.56, center.dy - r * 0.88),
          Offset(center.dx + r * 0.96, center.dy),
          Offset(center.dx + r * 0.56, center.dy + r * 0.88),
          Offset(center.dx - r * 0.56, center.dy + r * 0.88),
          Offset(center.dx - r * 0.96, center.dy),
        ],
      StoneShape.shield => [
          Offset(center.dx - r * 0.82, center.dy - r * 0.72),
          Offset(center.dx, center.dy - r * 0.96),
          Offset(center.dx + r * 0.82, center.dy - r * 0.72),
          Offset(center.dx + r * 0.74, center.dy + r * 0.25),
          Offset(center.dx, center.dy + r * 0.98),
          Offset(center.dx - r * 0.74, center.dy + r * 0.25),
        ],
      StoneShape.core => _regularPolygon(center, r, 6, 0),
    };
  }

  List<Offset> _regularPolygon(
    Offset center,
    double r,
    int sides,
    double startAngle,
  ) {
    return List<Offset>.generate(sides, (i) {
      final angle = startAngle + (2 * math.pi / sides) * i;
      return Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
    });
  }

  @override
  bool shouldRepaint(covariant _CanonicalStonePainter oldDelegate) =>
      oldDelegate.definition.stoneId != definition.stoneId ||
      oldDelegate.stage != stage ||
      oldDelegate.visualState != visualState ||
      oldDelegate.glowIntensity != glowIntensity;
}
