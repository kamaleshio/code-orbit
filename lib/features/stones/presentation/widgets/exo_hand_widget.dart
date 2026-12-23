import 'dart:math' as math;

import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_widget.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Single authoritative layout mapping the six Stone sockets onto the physical
/// sockets of the Figma 3D red Orbit Gauntlet (`058a1.png`, 482 x 1024).
/// Shared identically between Collection, Preview Finale, and Share PNG export.
class HandSlotLayout {
  const HandSlotLayout._();

  static const double gauntletAspectRatio = 482.0 / 1024.0;

  /// Normalized socket coordinates and relative diameter multipliers on `058a1.png`.
  static const List<({StoneId id, double nx, double ny, double scale})> _slots =
      [
    (id: StoneId.kernelStone, nx: 0.448, ny: 0.285, scale: 1.00),
    (id: StoneId.pointerStone, nx: 0.606, ny: 0.282, scale: 1.00),
    (id: StoneId.uptimeStone, nx: 0.758, ny: 0.284, scale: 1.00),
    (id: StoneId.compilerStone, nx: 0.908, ny: 0.295, scale: 1.00),
    (id: StoneId.daemonStone, nx: 0.228, ny: 0.442, scale: 0.94),
    (id: StoneId.runtimeStone, nx: 0.674, ny: 0.436, scale: 1.42),
  ];

  static Rect handRect(Size size) {
    final handHeight = (size.height * 0.93).clamp(110.0, 260.0);
    final handWidth = handHeight * gauntletAspectRatio;
    final left = (size.width - handWidth) / 2.0;
    final top = (size.height - handHeight) * 0.34;
    return Rect.fromLTWH(left, top, handWidth, handHeight);
  }

  static Offset handCenter(Size size) => handRect(size).center;

  static double baseSocketDiameter(Size size) {
    final rect = handRect(size);
    return (rect.width * 0.148).clamp(11.0, 22.0);
  }

  static List<Offset> socketCenters(Size size) {
    final rect = handRect(size);
    return _slots
        .map(
          (slot) => Offset(
            rect.left + rect.width * slot.nx,
            rect.top + rect.height * slot.ny,
          ),
        )
        .toList(growable: false);
  }

  static List<double> socketDiameters(Size size) {
    final base = baseSocketDiameter(size);
    return _slots
        .map((slot) => (base * slot.scale).clamp(11.0, 32.0))
        .toList(growable: false);
  }

  static Map<StoneId, Offset> slotCenterMap(Size size) {
    final centers = socketCenters(size);
    return {
      for (var i = 0; i < _slots.length; i++) _slots[i].id: centers[i],
    };
  }
}

/// Canonical Orbit Gauntlet stage widget shared across Stellar Collection,
/// Preview Finale, and PNG Share Card rendering.
///
/// Rules:
/// - Renders the official Figma 3D red gauntlet + layered orbital instrument SVG stages
/// - 0 equipped stones -> empty metallic sockets with recessed bezels
/// - N equipped unlocked stones -> only those N render faceted Figma gems inside sockets
/// - Locked or unequipped stones never render gems inside sockets
class ExoHandWidget extends StatelessWidget {
  const ExoHandWidget({
    required this.equippedStones,
    required this.motionPolicy,
    this.stoneStates = const {},
    this.animationPhase = 0.25,
    this.coreFusionProgress = 0.0,
    this.isPreviewMode = false,
    this.onSocketTap,
    super.key,
  });

  final Set<StoneId> equippedStones;
  final MotionPolicy motionPolicy;
  final Map<StoneId, ReconciledStoneState> stoneStates;
  final double animationPhase;
  final double coreFusionProgress;
  final bool isPreviewMode;
  final void Function(ReconciledStoneState stone)? onSocketTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 300.0;
        final height =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 210.0;
        final size = Size(width, height);
        final rect = HandSlotLayout.handRect(size);
        final centers = HandSlotLayout.socketCenters(size);
        final diameters = HandSlotLayout.socketDiameters(size);

        final effectivePhase = motionPolicy.reduced ? 0.25 : animationPhase;
        final pulseFactor = motionPolicy.reduced
            ? 0.80
            : 0.72 + 0.28 * math.sin(effectivePhase * 2 * math.pi);

        // Enforce strict invariant: locked stones are NEVER displayed as equipped.
        final normalizedStates = <ReconciledStoneState>[
          for (final slot in HandSlotLayout._slots)
            _normalizedStateFor(StoneCatalog.byId(slot.id)),
        ];
        final equippedCount =
            normalizedStates.where((state) => state.isEquipped).length;
        final energyRatio = isPreviewMode
            ? math.max(0.55, equippedCount / 6.0)
            : (equippedCount / 6.0);

        final ringScale = (width / 350.0).clamp(0.68, 1.15);
        final ringW = 241.62 * ringScale;
        final ringH = 139.45 * ringScale;
        final backlightW = 193.30 * ringScale;
        final backlightH = 166.37 * ringScale;
        final reflectionW = 124.26 * ringScale;
        final reflectionH = 20.71 * ringScale;
        final energyW = 201.93 * ringScale;
        final energyH = 148.62 * ringScale;
        final sparksW = 222.29 * ringScale;
        final sparksH = 154.64 * ringScale;

        final ringAngle = motionPolicy.reduced
            ? 0.0
            : (effectivePhase - 0.5) * math.pi * 0.08;

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // 1. Orbital instrument crosshair rings (Figma 46:867)
              Opacity(
                opacity: 0.55 + energyRatio * 0.25,
                child: SvgPicture.asset(
                  FigmaAssets.orbitalInstrumentRings,
                  width: ringW,
                  height: ringH,
                  fit: BoxFit.contain,
                ),
              ),

              // 2. Crimson ambient backlight behind gauntlet (Figma 46:881)
              Opacity(
                opacity:
                    (0.32 + energyRatio * 0.36 + (pulseFactor - 0.7) * 0.12)
                        .clamp(0.25, 0.85),
                child: SvgPicture.asset(
                  FigmaAssets.crimsonBacklight,
                  width: backlightW,
                  height: backlightH,
                  fit: BoxFit.contain,
                ),
              ),

              // 3. Stage floor reflection (Figma 46:883)
              Positioned(
                bottom:
                    math.max(0.0, height - rect.bottom - reflectionH * 0.25),
                child: Opacity(
                  opacity: (0.28 + energyRatio * 0.30).clamp(0.2, 0.75),
                  child: SvgPicture.asset(
                    FigmaAssets.reflectedLightOnStage,
                    width: reflectionW,
                    height: reflectionH,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // 4. Activation glow (Figma 46:885)
              if (equippedCount > 0 || isPreviewMode || coreFusionProgress > 0)
                Opacity(
                  opacity: (0.18 + energyRatio * 0.44 * pulseFactor)
                      .clamp(0.0, 0.75),
                  child: SvgPicture.asset(
                    FigmaAssets.activationGlow,
                    width: ringW,
                    height: ringH,
                    fit: BoxFit.contain,
                  ),
                ),

              // 5. Golden orbital rings (Figma 46:887)
              Transform.rotate(
                angle: ringAngle,
                child: Opacity(
                  opacity: (0.26 + energyRatio * 0.34).clamp(0.2, 0.65),
                  child: SizedBox(
                    width: energyW,
                    height: energyH,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SvgPicture.asset(
                          FigmaAssets.gauntletRingGroup0,
                          width: energyW,
                          height: energyH * 0.92,
                          fit: BoxFit.contain,
                        ),
                        SvgPicture.asset(
                          FigmaAssets.gauntletRingGroup1,
                          width: energyW * 0.76,
                          height: energyH * 0.74,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 6. Official 3D Figma Red Gauntlet photo (Figma 46:897)
              Positioned.fromRect(
                rect: rect,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD64038)
                            .withValues(alpha: 0.16 + energyRatio * 0.16),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.65),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    FigmaAssets.redGauntletPhoto,
                    width: rect.width,
                    height: rect.height,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),

              // 7. Drifting energy sparks (Figma 46:913)
              Opacity(
                opacity: (0.20 + energyRatio * 0.42).clamp(0.16, 0.72),
                child: SvgPicture.asset(
                  FigmaAssets.gauntletSparks,
                  width: sparksW,
                  height: sparksH,
                  fit: BoxFit.contain,
                ),
              ),

              // 8. Six interactive Stone Sockets aligned to 058a1.png seats
              for (var i = 0; i < HandSlotLayout._slots.length; i++)
                _buildSocket(
                  def: StoneCatalog.byId(HandSlotLayout._slots[i].id),
                  state: normalizedStates[i],
                  center: centers[i],
                  socketSize: diameters[i],
                  pulseFactor: pulseFactor,
                ),
            ],
          ),
        );
      },
    );
  }

  ReconciledStoneState _normalizedStateFor(StoneDefinition def) {
    final existing = stoneStates[def.stoneId];
    if (existing != null) {
      final isUnlocked = existing.evaluation.unlocked;
      final isEq = isUnlocked && equippedStones.contains(def.stoneId);
      return ReconciledStoneState(
        evaluation: existing.evaluation,
        displayStage: existing.displayStage,
        unlockAnimationPlayed: existing.unlockAnimationPlayed,
        unlockedAt: existing.unlockedAt,
        equipped: isEq,
      );
    }
    final isEq = equippedStones.contains(def.stoneId);
    return ReconciledStoneState(
      evaluation: StoneEvaluation(
        definition: def,
        progress: isEq ? 1.0 : 0.0,
        currentValue: isEq ? 1 : 0,
        targetValue: 1,
        progressLabel: isEq ? 'Unlocked' : 'Locked',
        stage: isEq ? StoneStage.release : StoneStage.locked,
        unlocked: isEq,
      ),
      displayStage: isEq ? StoneStage.release : StoneStage.locked,
      unlockAnimationPlayed: isEq,
      equipped: isEq,
    );
  }

  Widget _buildSocket({
    required StoneDefinition def,
    required ReconciledStoneState state,
    required Offset center,
    required double socketSize,
    required double pulseFactor,
  }) {
    final isEq = state.isEquipped;
    final isUnlocked = state.evaluation.unlocked;

    final socketVisual = AnimatedContainer(
      duration: motionPolicy.reduced
          ? Duration.zero
          : const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      width: socketSize,
      height: socketSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isEq
            ? def.color.withValues(alpha: 0.22)
            : (isUnlocked ? const Color(0xFF1A202C) : const Color(0xFF101319)),
        border: Border.all(
          color: isEq
              ? def.color.withValues(alpha: 0.90)
              : (isUnlocked
                  ? AppColors.primary.withValues(alpha: 0.55)
                  : const Color(0xFF3A404B).withValues(alpha: 0.72)),
          width: isEq ? 1.3 : 0.9,
        ),
        boxShadow: isEq
            ? [
                BoxShadow(
                  color: def.glowColor.withValues(
                    alpha: (0.48 * pulseFactor).clamp(0.25, 0.8),
                  ),
                  blurRadius: 10,
                  spreadRadius: 1.5,
                ),
              ]
            : null,
      ),
      child: isEq
          ? AnimatedScale(
              scale: motionPolicy.reduced ? 1.0 : (0.96 + 0.06 * pulseFactor),
              duration: motionPolicy.reduced
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              child: StoneWidget(
                definition: def,
                stage: StoneStage.release,
                visualState: StoneVisualState.equipped,
                size: socketSize * 0.86,
                tightFit: true,
              ),
            )
          : Container(
              width: socketSize * 0.36,
              height: socketSize * 0.36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isUnlocked
                    ? AppColors.primary.withValues(alpha: 0.18)
                    : const Color(0xFF1B212C),
                border: Border.all(
                  color: isUnlocked
                      ? AppColors.primary.withValues(alpha: 0.65)
                      : Colors.white.withValues(alpha: 0.14),
                  width: 0.7,
                ),
              ),
            ),
    );

    final tapTarget = onSocketTap != null
        ? InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onSocketTap!(state);
            },
            customBorder: const CircleBorder(),
            splashColor: def.color.withValues(alpha: 0.28),
            child: Center(child: socketVisual),
          )
        : Center(child: socketVisual);

    final hitSize = math.max(socketSize, 15.0);

    return Positioned(
      left: center.dx - hitSize / 2,
      top: center.dy - hitSize / 2,
      width: hitSize,
      height: hitSize,
      child: Semantics(
        container: true,
        excludeSemantics: true,
        button: onSocketTap != null,
        label:
            '${def.name} socket, ${isEq ? 'equipped' : (isUnlocked ? 'unlocked, unequipped' : state.displayStage.label)}',
        child: tapTarget,
      ),
    );
  }
}
