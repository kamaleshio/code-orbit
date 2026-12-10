import 'dart:math' as math;

import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

export 'exo_hand_painter.dart';

/// Figma-exact `Orbit Gauntlet` (`46:813`) layered metallic red showcase with
/// rotating orbital rings, crimson backlight, reflected floor light, energy rings,
/// drifting sparks, interactive stone sockets, and `Full Stack` preview toggle.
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
  bool _fullStackPreview = true;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = ref.read(userProfileProvider).reduceMotion ||
        MediaQuery.disableAnimationsOf(context);
    if (reduceMotion && _ambientController.isAnimating) {
      _ambientController.stop();
    } else if (!reduceMotion && !_ambientController.isAnimating) {
      _ambientController.repeat();
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  static String gemAssetFor(StoneId id) {
    return switch (id) {
      StoneId.kernelStone => FigmaAssets.gemSpace,
      StoneId.pointerStone => FigmaAssets.gemMind,
      StoneId.uptimeStone => FigmaAssets.gemReality,
      StoneId.compilerStone => FigmaAssets.gemPower,
      StoneId.daemonStone => FigmaAssets.gemTime,
      StoneId.runtimeStone => FigmaAssets.gemSoul,
    };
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
    final isFullActive = _fullStackPreview || widget.snapshot.unlockedCount == 6;

    return Semantics(
      label:
          'Exo-Hand showcase with ${widget.snapshot.unlockedCount} of 6 stones slotted',
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF18191D),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isFullActive
                ? const Color(0xFF5F4A45)
                : AppColors.darkBorderSubtle,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Gauntlet Header
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Orbit Gauntlet',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 17,
                        height: 22 / 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: isFullActive
                              ? const Color(0xFF453921)
                              : const Color(0xFF22262E),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          isFullActive ? 'FULL STACK PREVIEW' : 'STANDBY MODE',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 9,
                            height: 12 / 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.25,
                            color: isFullActive
                                ? AppColors.primary
                                : AppColors.darkTextTertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Gauntlet Layered Stage (182px)
            SizedBox(
              height: 182,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final scale = (w / 350).clamp(0.82, 1.15);
                  // Socket offsets arranged around Gauntlet knuckles/dorsal hub
                  const socketRelOffsets = [
                    Offset(0.50, 0.42), // Center Dorsal Core
                    Offset(0.38, 0.24), // Index
                    Offset(0.46, 0.19), // Middle
                    Offset(0.55, 0.20), // Ring
                    Offset(0.62, 0.26), // Pinky
                    Offset(0.35, 0.43), // Thumb
                  ];

                  return AnimatedBuilder(
                    animation: _ambientController,
                    builder: (context, _) {
                      final phase = reduceMotion
                          ? 0.25
                          : _ambientController.value * 2 * math.pi;
                      final floatY = reduceMotion ? 0.0 : math.sin(phase) * 3.0;
                      final pulse = reduceMotion
                          ? 0.85
                          : 0.65 + 0.35 * math.sin(phase);

                      return Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          // 1. Orbital Instrument Rings
                          Center(
                            child: Transform.rotate(
                              angle: reduceMotion
                                  ? 0.0
                                  : _ambientController.value * 0.25,
                              child: Opacity(
                                opacity: isFullActive ? 0.9 : 0.45,
                                child: SvgPicture.asset(
                                  FigmaAssets.orbitalInstrumentRings,
                                  width: 242 * scale,
                                  height: 140 * scale,
                                ),
                              ),
                            ),
                          ),
                          // 2. Crimson Backlight
                          Center(
                            child: Opacity(
                              opacity: isFullActive ? (0.75 * pulse) : 0.22,
                              child: SvgPicture.asset(
                                FigmaAssets.crimsonBacklight,
                                width: 193 * scale,
                                height: 166 * scale,
                              ),
                            ),
                          ),
                          // 3. Reflected Floor Light
                          Positioned(
                            bottom: 3,
                            child: Opacity(
                              opacity: isFullActive ? (0.8 * pulse) : 0.3,
                              child: SvgPicture.asset(
                                FigmaAssets.reflectedLightOnStage,
                                width: 124 * scale,
                                height: 21 * scale,
                              ),
                            ),
                          ),
                          // 4. Activation Glow
                          if (isFullActive)
                            Center(
                              child: Opacity(
                                opacity: 0.75 * pulse,
                                child: SvgPicture.asset(
                                  FigmaAssets.activationGlow,
                                  width: 242 * scale,
                                  height: 140 * scale,
                                ),
                              ),
                            ),
                          // 5. Full Stack Energy Rings
                          if (isFullActive)
                            Center(
                              child: Opacity(
                                opacity: 0.43 * pulse,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Transform.rotate(
                                      angle: reduceMotion
                                          ? 0.0
                                          : phase * 0.15,
                                      child: SvgPicture.asset(
                                        FigmaAssets.gauntletRingGroup0,
                                        width: 202 * scale,
                                        height: 148 * scale,
                                      ),
                                    ),
                                    Transform.rotate(
                                      angle: reduceMotion
                                          ? 0.0
                                          : -phase * 0.2,
                                      child: SvgPicture.asset(
                                        FigmaAssets.gauntletRingGroup1,
                                        width: 152 * scale,
                                        height: 112 * scale,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          // 6. Metallic Red Orbit Gauntlet Artwork
                          Center(
                            child: Transform.translate(
                              offset: Offset(0, floatY),
                              child: Container(
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    if (isFullActive)
                                      BoxShadow(
                                        color: const Color(0xFFD64038)
                                            .withValues(alpha: 0.28 * pulse),
                                        blurRadius: 16,
                                      ),
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.7),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  FigmaAssets.redGauntletPhoto,
                                  height: 170,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          // 7. Drifting Sparks
                          if (isFullActive)
                            Center(
                              child: Transform.translate(
                                offset: Offset(0, -floatY * 0.8),
                                child: Opacity(
                                  opacity: 0.55 * pulse,
                                  child: SvgPicture.asset(
                                    FigmaAssets.gauntletSparks,
                                    width: 222 * scale,
                                    height: 154 * scale,
                                  ),
                                ),
                              ),
                            ),
                          // 8. Interactive Stone Sockets for Detail Sheet
                          for (var i = 0; i < states.length; i++)
                            Positioned(
                              left: w * socketRelOffsets[i].dx - 15,
                              top: 182 * socketRelOffsets[i].dy - 15 + floatY,
                              width: 30,
                              height: 30,
                              child: _GauntletSocketTarget(
                                state: states[i],
                                illuminated: isFullActive,
                                onTap: () => widget.onSocketTap(states[i]),
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            if (widget.showDeployButton && widget.deployActionWidget != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md16,
                  4,
                  AppSpacing.md16,
                  AppSpacing.md12,
                ),
                child: widget.deployActionWidget,
              ),

            // Bottom Full Stack Controls Bar (#1B2228)
            Container(
              color: const Color(0xFF1B2228),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.snapshot.unlockedCount} / 6 slotted',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            height: 19 / 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Collection progress',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            height: 14 / 11,
                            color: AppColors.darkTextTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (widget.onShareTap != null) ...[
                    Semantics(
                      button: true,
                      label: 'Share Exo-Hand card',
                      child: IconButton(
                        onPressed: widget.onShareTap,
                        tooltip: 'Share Exo-Hand',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.ios_share_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: InkWell(
                      onTap: () => setState(
                          () => _fullStackPreview = !_fullStackPreview),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 9),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE9D590),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                FigmaAssets.previewEyeIcon,
                                width: 14,
                                height: 14,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _fullStackPreview
                                    ? 'Back to standby'
                                    : 'Preview full stack',
                                maxLines: 1,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  height: 18 / 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1B190E),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GauntletSocketTarget extends StatelessWidget {
  const _GauntletSocketTarget({
    required this.state,
    required this.illuminated,
    required this.onTap,
  });

  final ReconciledStoneState state;
  final bool illuminated;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final eval = state.evaluation;
    final def = eval.definition;
    final stage = state.displayStage;
    final showGem = eval.unlocked || illuminated;

    return Semantics(
      button: true,
      label: '${def.name} socket, ${stage.label}',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: showGem
                ? def.color.withValues(alpha: eval.unlocked ? 0.25 : 0.08)
                : Colors.transparent,
            boxShadow: eval.unlocked
                ? [
                    BoxShadow(
                      color: def.color.withValues(alpha: 0.5),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: eval.unlocked
              ? Center(
                  child: SvgPicture.asset(
                    _ExoHandShowcaseState.gemAssetFor(def.stoneId),
                    width: 16,
                    height: 16,
                  ),
                )
              : const SizedBox.expand(),
        ),
      ),
    );
  }
}
