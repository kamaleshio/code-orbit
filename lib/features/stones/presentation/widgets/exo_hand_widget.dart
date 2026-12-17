import 'dart:math' as math;

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_painter.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_widget.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';

/// Single authoritative layout mapping the six Stone sockets onto the Exo-Hand
/// dorsal hub. Shared identically between Collection and Share PNG export.
class HandSlotLayout {
  const HandSlotLayout._();

  static Offset handCenter(Size size) =>
      Offset(size.width / 2, size.height * 0.56);

  static double hexRadius(Size size) =>
      math.min(size.width, size.height) * 0.278;

  static double socketDiameter(Size size) =>
      (hexRadius(size) * 0.48).clamp(22.0, 34.0);

  static List<Offset> socketCenters(Size size) {
    final center = handCenter(size);
    final radius = hexRadius(size);
    return List<Offset>.generate(StoneCatalog.all.length, (i) {
      final angle = -math.pi / 2 + i * (math.pi / 3);
      return Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
    });
  }

  static Map<StoneId, Offset> slotCenterMap(Size size) {
    final centers = socketCenters(size);
    return {
      for (var i = 0; i < StoneCatalog.all.length; i++)
        StoneCatalog.all[i].stoneId: centers[i],
    };
  }
}

/// Canonical Exo-Hand widget shared across Collection and Share card rendering.
///
/// Rules:
/// - 0 equipped stones -> empty sockets
/// - N equipped stones -> only those N in their canonical [HandSlotLayout] slots
/// - Locked or unequipped stones never render gems inside sockets
class ExoHandWidget extends StatelessWidget {
  const ExoHandWidget({
    required this.equippedStones,
    required this.motionPolicy,
    this.stoneStates = const {},
    this.animationPhase = 0.25,
    this.coreFusionProgress = 0.0,
    this.onSocketTap,
    super.key,
  });

  /// Canonical list or set of equipped (must also be unlocked) stone IDs.
  final Set<StoneId> equippedStones;
  final MotionPolicy motionPolicy;

  /// Optional full map of reconciled states (provides stage & semantics label).
  final Map<StoneId, ReconciledStoneState> stoneStates;

  /// Deterministic normalized phase in [0..1]. Fixed when [MotionPolicy.reduced] is true.
  final double animationPhase;
  final double coreFusionProgress;
  final void Function(ReconciledStoneState stone)? onSocketTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 300.0;
        final height =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 230.0;
        final size = Size(width, height);
        final handCenter = HandSlotLayout.handCenter(size);
        final hexRadius = HandSlotLayout.hexRadius(size);
        final centers = HandSlotLayout.socketCenters(size);
        final socketSize = HandSlotLayout.socketDiameter(size);

        final effectivePhase = motionPolicy.reduced ? 0.25 : animationPhase;
        final pulseFactor = motionPolicy.reduced
            ? 0.80
            : 0.65 + 0.35 * math.sin(effectivePhase * 2 * math.pi);

        // Enforce strict invariant: locked stones are NEVER displayed as equipped.
        final normalizedStates = <ReconciledStoneState>[
          for (final def in StoneCatalog.all) _normalizedStateFor(def),
        ];

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: size,
                painter: ExoHandPainter(
                  handCenter: handCenter,
                  hexRadius: hexRadius,
                  socketCenters: centers,
                  stoneStates: normalizedStates,
                  pulseFactor: pulseFactor,
                  starPhase: effectivePhase,
                  coreFusionProgress: coreFusionProgress,
                ),
              ),
              for (var i = 0; i < StoneCatalog.all.length; i++)
                _buildSocket(
                  def: StoneCatalog.all[i],
                  state: normalizedStates[i],
                  center: centers[i],
                  socketSize: socketSize,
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
  }) {
    final isEq = state.isEquipped;
    final widgetBody = Container(
      width: socketSize,
      height: socketSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color:
            isEq ? def.color.withValues(alpha: 0.14) : const Color(0xFF0E1420),
        border: Border.all(
          color: isEq
              ? def.color.withValues(alpha: 0.65)
              : AppColors.darkBorderSubtle.withValues(alpha: 0.9),
          width: isEq ? 1.4 : 1.0,
        ),
        boxShadow: isEq
            ? [
                BoxShadow(
                  color: def.glowColor.withValues(alpha: 0.45),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: isEq
          ? StoneWidget(
              definition: def,
              stage: StoneStage.release,
              visualState: StoneVisualState.equipped,
              size: socketSize * 0.86,
              showGlyph: socketSize >= 26,
            )
          : Container(
              width: socketSize * 0.34,
              height: socketSize * 0.34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1A2232),
                border: Border.all(
                  color: const Color(0xFF22D3EE).withValues(alpha: 0.25),
                  width: 0.8,
                ),
              ),
            ),
    );

    final tapTarget = onSocketTap != null
        ? InkWell(
            onTap: () => onSocketTap!(state),
            customBorder: const CircleBorder(),
            child: widgetBody,
          )
        : widgetBody;

    return Positioned(
      left: center.dx - socketSize / 2,
      top: center.dy - socketSize / 2,
      width: socketSize,
      height: socketSize,
      child: Semantics(
        button: onSocketTap != null,
        label: '${def.name} socket, ${state.displayStage.label}',
        child: tapTarget,
      ),
    );
  }
}
