import 'dart:math' as math;

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:flutter/material.dart';

/// Original crystalline faceted vector Stone art drawn from scratch with a code glyph.
class StoneGemGraphic extends StatelessWidget {
  const StoneGemGraphic({
    required this.definition,
    required this.stage,
    this.size = 54,
    this.glowIntensity = 1.0,
    super.key,
  });

  final StoneDefinition definition;
  final StoneStage stage;
  final double size;
  final double glowIntensity;

  @override
  Widget build(BuildContext context) {
    final isLocked = stage == StoneStage.locked;
    final glyphColor = isLocked
        ? AppColors.darkTextTertiary
        : Color.lerp(Colors.white, definition.color, 0.25)!;

    return Semantics(
      label: '${definition.name}, stage ${stage.label}',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _FacetedGemPainter(
            color: definition.color,
            stage: stage,
            glowIntensity: glowIntensity,
          ),
          child: Center(
            child: Text(
              definition.glyph,
              style: AppTypography.codeSmall.copyWith(
                fontSize: (size * 0.25).clamp(12.0, 22.0),
                fontWeight: FontWeight.w800,
                color: glyphColor,
                shadows: isLocked
                    ? null
                    : [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.7),
                          blurRadius: 4,
                        ),
                      ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FacetedGemPainter extends CustomPainter {
  const _FacetedGemPainter({
    required this.color,
    required this.stage,
    required this.glowIntensity,
  });

  final Color color;
  final StoneStage stage;
  final double glowIntensity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.44;

    final outerVerts = _hexagonVertices(center, radius);
    final innerVerts = _hexagonVertices(center, radius * 0.56);

    final outerPath = Path()..addPolygon(outerVerts, true);
    final innerPath = Path()..addPolygon(innerVerts, true);

    final baseAlpha = switch (stage) {
      StoneStage.locked => 0.08,
      StoneStage.draft => 0.28,
      StoneStage.beta => 0.58,
      StoneStage.release => 0.92,
    };

    // Ambient halo for Draft/Beta/Release
    if (stage != StoneStage.locked) {
      final auraAlpha = switch (stage) {
        StoneStage.draft => 0.12,
        StoneStage.beta => 0.24,
        StoneStage.release => 0.40,
        StoneStage.locked => 0.0,
      };
      canvas.drawCircle(
        center,
        radius * 1.08,
        Paint()
          ..color = color.withValues(
              alpha: (auraAlpha * glowIntensity).clamp(0.0, 0.7))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }

    // Outer crystalline fill
    final bodyPaint = Paint()
      ..color = stage == StoneStage.locked
          ? const Color(0xFF141A24)
          : color.withValues(alpha: baseAlpha)
      ..style = PaintingStyle.fill;
    canvas.drawPath(outerPath, bodyPaint);

    // Individual faceted crown triangles for light reflection
    if (stage != StoneStage.locked) {
      for (var i = 0; i < 6; i++) {
        final next = (i + 1) % 6;
        final facet = Path()
          ..moveTo(outerVerts[i].dx, outerVerts[i].dy)
          ..lineTo(outerVerts[next].dx, outerVerts[next].dy)
          ..lineTo(innerVerts[next].dx, innerVerts[next].dy)
          ..lineTo(innerVerts[i].dx, innerVerts[i].dy)
          ..close();

        final facetShade = (i.isEven ? Colors.white : Colors.black)
            .withValues(alpha: i == 0 || i == 5 ? 0.22 : 0.14);
        canvas.drawPath(facet, Paint()..color = facetShade);
      }

      // Specular inner table
      canvas.drawPath(
        innerPath,
        Paint()
          ..color = Colors.white.withValues(
            alpha: stage == StoneStage.release ? 0.20 : 0.08,
          ),
      );
    }

    // Crisp beveled border
    final strokeColor = stage == StoneStage.locked
        ? AppColors.darkBorder
        : Color.lerp(
            color, Colors.white, stage == StoneStage.release ? 0.45 : 0.2)!;
    canvas.drawPath(
      outerPath,
      Paint()
        ..color = strokeColor.withValues(
            alpha: stage == StoneStage.locked ? 0.8 : 0.95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stage == StoneStage.release ? 2.0 : 1.4,
    );

    if (stage != StoneStage.locked) {
      canvas.drawPath(
        innerPath,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
  }

  List<Offset> _hexagonVertices(Offset center, double r) {
    return List<Offset>.generate(6, (i) {
      final angle = (math.pi / 3) * i - (math.pi / 2);
      return Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
    });
  }

  @override
  bool shouldRepaint(covariant _FacetedGemPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.stage != stage ||
      oldDelegate.glowIntensity != glowIntensity;
}
