import 'dart:math' as math;

import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_gem_painter.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Original Code Orbit Exo-Hand visual: matte-black titanium open hand with
/// glowing cyan circuit lines, translucent glass dorsal core, and six round
/// Stone sockets arranged in a hexagon over a subtle starfield.
class ExoHandShowcase extends ConsumerStatefulWidget {
  const ExoHandShowcase({
    required this.snapshot,
    required this.onSocketTap,
    this.showDeployButton = false,
    this.deployActionWidget,
    this.onShareTap,
    super.key,
  });

  final ReconciledStonesSnapshot snapshot;
  final void Function(ReconciledStoneState stone) onSocketTap;
  final bool showDeployButton;
  final Widget? deployActionWidget;
  final VoidCallback? onShareTap;

  @override
  ConsumerState<ExoHandShowcase> createState() => _ExoHandShowcaseState();
}

class _ExoHandShowcaseState extends ConsumerState<ExoHandShowcase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat();
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final reduceMotion = profile.reduceMotion ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    if (reduceMotion && _ambientController.isAnimating) {
      _ambientController.stop();
    } else if (!reduceMotion && !_ambientController.isAnimating) {
      _ambientController.repeat();
    }

    final states = StoneCatalog.all
        .map((def) => widget.snapshot.stones[def.stoneId]!)
        .toList();

    return Semantics(
      label:
          'Exo-Hand showcase with ${widget.snapshot.unlockedCount} of 6 stones slotted',
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF070A12),
          borderRadius: AppRadii.cardRadius,
          border: Border.all(
            color: widget.snapshot.unlockedCount == 6
                ? AppColors.primary.withValues(alpha: 0.6)
                : const Color(0xFF22D3EE).withValues(alpha: 0.35),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final canvasWidth = constraints.maxWidth;
            final canvasHeight = canvasWidth < 340 ? 270.0 : 300.0;

            final baseCenter = Offset(canvasWidth / 2, canvasHeight * 0.54);
            final hexRadius = math.min(canvasWidth, canvasHeight) * 0.19;
            final socketSize = canvasWidth < 340 ? 34.0 : 38.0;
            final baseSocketCenters = List<Offset>.generate(6, (i) {
              final angle = (math.pi / 3) * i - (math.pi / 2);
              return Offset(
                baseCenter.dx + hexRadius * math.cos(angle),
                baseCenter.dy + hexRadius * math.sin(angle),
              );
            });

            final staticSocketsLayer = Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < 6; i++)
                  Positioned(
                    left: baseSocketCenters[i].dx - socketSize / 2,
                    top: baseSocketCenters[i].dy - socketSize / 2,
                    width: socketSize,
                    height: socketSize,
                    child: _HexSocketButton(
                      state: states[i],
                      size: socketSize,
                      pulseFactor: 0.75,
                      onTap: () => widget.onSocketTap(states[i]),
                    ),
                  ),
              ],
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: canvasHeight,
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _ambientController,
                      child: staticSocketsLayer,
                      builder: (context, socketsChild) {
                        final phase = reduceMotion
                            ? 0.25
                            : _ambientController.value * 2 * math.pi;
                        final floatOffsetY =
                            reduceMotion ? 0.0 : math.sin(phase) * 5.0;
                        final pulseFactor =
                            reduceMotion ? 0.65 : 0.45 + 0.35 * math.sin(phase);

                        final center = baseCenter.translate(0, floatOffsetY);
                        final socketCenters = baseSocketCenters
                            .map((p) => p.translate(0, floatOffsetY))
                            .toList();

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: ExoHandPainter(
                                  handCenter: center,
                                  hexRadius: hexRadius,
                                  socketCenters: socketCenters,
                                  stoneStates: states,
                                  pulseFactor: pulseFactor,
                                  starPhase: reduceMotion
                                      ? 0.0
                                      : _ambientController.value,
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: Transform.translate(
                                offset: Offset(0, floatOffsetY),
                                child: socketsChild,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                if (widget.showDeployButton &&
                    widget.deployActionWidget != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md16,
                      0,
                      AppSpacing.md16,
                      AppSpacing.md12,
                    ),
                    child: widget.deployActionWidget,
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md16,
                    vertical: AppSpacing.sm8 + 2,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.darkSurface,
                    border: Border(
                      top: BorderSide(color: AppColors.darkBorderSubtle),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.memory_rounded,
                        size: 18,
                        color: Color(0xFF22D3EE),
                      ),
                      const SizedBox(width: AppSpacing.sm8),
                      Expanded(
                        child: Text(
                          '${widget.snapshot.unlockedCount} / 6 Stones slotted · Tap any socket',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12,
                            color: AppColors.darkTextSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (widget.onShareTap != null)
                        Semantics(
                          button: true,
                          label: 'Share Exo-Hand card',
                          child: IconButton(
                            onPressed: widget.onShareTap,
                            tooltip: 'Share Exo-Hand',
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.ios_share_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HexSocketButton extends StatelessWidget {
  const _HexSocketButton({
    required this.state,
    required this.size,
    required this.pulseFactor,
    required this.onTap,
  });

  final ReconciledStoneState state;
  final double size;
  final double pulseFactor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final eval = state.evaluation;
    final stage = state.displayStage;
    final def = eval.definition;
    final isLocked = stage == StoneStage.locked;

    final ringColor = isLocked
        ? const Color(0xFF334155).withValues(alpha: 0.45 + 0.35 * pulseFactor)
        : def.color.withValues(
            alpha: stage == StoneStage.release
                ? 0.95
                : (stage == StoneStage.beta ? 0.72 : 0.42),
          );

    return Semantics(
      button: true,
      label: '${def.name} socket, ${stage.label}',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF0A0F1A),
            border: Border.all(
              color: ringColor,
              width: stage == StoneStage.release ? 2.0 : 1.3,
            ),
            boxShadow: isLocked
                ? null
                : [
                    BoxShadow(
                      color: def.color.withValues(
                        alpha: stage == StoneStage.release ? 0.45 : 0.2,
                      ),
                      blurRadius: stage == StoneStage.release ? 12 : 6,
                    ),
                  ],
          ),
          child: Center(
            child: ExcludeSemantics(
              child: StoneGemGraphic(
                definition: def,
                stage: stage,
                size: size * 0.74,
                glowIntensity: pulseFactor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// CustomPainter rendering an original matte-black titanium open anatomical
/// hand with cyan circuit lines, glass dorsal plate, starfield, and hexagonal
/// socket power traces bleeding with slotted Stone colors.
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

    // Subtle outer cyan halo around the hand silhouette (wide translucent stroke avoids per-frame blur shader)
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
    final bodyGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: const [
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
      // Deterministic pseudo-random sky distribution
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
    // Start wrist left, go up to thumb base, sweep digits clockwise, end wrist right
    p.moveTo(c.dx - u * 0.72, c.dy + u * 2.15); // wrist left
    p.lineTo(c.dx - u * 0.86, c.dy + u * 1.15); // lower palm left

    // Thumb extending cleanly left-up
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
    p.lineTo(c.dx - u * 1.05, c.dy + u * 0.25); // thumb web

    // Index finger
    p.lineTo(c.dx - u * 1.08, c.dy - u * 1.78);
    p.quadraticBezierTo(
      c.dx - u * 1.06,
      c.dy - u * 2.05,
      c.dx - u * 0.76,
      c.dy - u * 2.02,
    );
    p.lineTo(c.dx - u * 0.58, c.dy - u * 0.92);

    // Middle finger (tallest)
    p.lineTo(c.dx - u * 0.34, c.dy - u * 2.26);
    p.quadraticBezierTo(
      c.dx - u * 0.16,
      c.dy - u * 2.48,
      c.dx + u * 0.04,
      c.dy - u * 2.24,
    );
    p.lineTo(c.dx + u * 0.08, c.dy - u * 0.96);

    // Ring finger
    p.lineTo(c.dx + u * 0.36, c.dy - u * 2.04);
    p.quadraticBezierTo(
      c.dx + u * 0.56,
      c.dy - u * 2.24,
      c.dx + u * 0.72,
      c.dy - u * 1.98,
    );
    p.lineTo(c.dx + u * 0.62, c.dy - u * 0.84);

    // Pinky finger
    p.lineTo(c.dx + u * 0.94, c.dy - u * 1.56);
    p.quadraticBezierTo(
      c.dx + u * 1.12,
      c.dy - u * 1.74,
      c.dx + u * 1.24,
      c.dy - u * 1.48,
    );
    p.lineTo(c.dx + u * 1.04, c.dy + u * 0.58);

    // Right palm edge to wrist cuff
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

    // 5 finger circuit traces + wrist conduit lines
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

    // Dual wrist titanium bus lines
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
