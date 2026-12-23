import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Visual equip/unlock presentation state for [StoneWidget].
enum StoneVisualState {
  locked,
  unlocked,
  equipped,
}

/// Single authoritative renderer for every Stone across cards, detail views,
/// unlock previews, Orbit Gauntlet sockets, and share cards using the official
/// Figma beveled gemstone SVGs.
class StoneWidget extends StatelessWidget {
  const StoneWidget({
    required this.definition,
    required this.stage,
    this.visualState,
    this.size = 54,
    this.glowIntensity = 1.0,
    this.showGlyph = false,
    this.tightFit = false,
    super.key,
  });

  final StoneDefinition definition;
  final StoneStage stage;
  final StoneVisualState? visualState;
  final double size;
  final double glowIntensity;
  final bool showGlyph;
  final bool tightFit;

  StoneVisualState get effectiveVisualState {
    if (stage == StoneStage.locked) return StoneVisualState.locked;
    return visualState ?? StoneVisualState.unlocked;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveState = effectiveVisualState;
    final isLocked = effectiveState == StoneVisualState.locked;
    final isEquipped = effectiveState == StoneVisualState.equipped;

    final double auraAlpha = switch (stage) {
      StoneStage.locked => 0.16,
      StoneStage.draft => 0.24,
      StoneStage.beta => 0.36,
      StoneStage.release => isEquipped ? 0.56 : 0.44,
    };

    final double assetScale = tightFit ? (44.84 / 23.0) : (44.84 / 30.0);
    final svgWidth = size * assetScale;
    final svgHeight = size * assetScale * (48.84 / 44.84);

    final double gemOpacity = switch (stage) {
      StoneStage.locked => 0.80,
      StoneStage.draft => 0.90,
      StoneStage.beta => 0.96,
      StoneStage.release => 1.0,
    };

    final Widget gemArt = SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.64,
            height: size * 0.74,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.18),
              boxShadow: [
                BoxShadow(
                  color: definition.glowColor.withValues(
                    alpha: (auraAlpha * glowIntensity).clamp(0.0, 0.75),
                  ),
                  blurRadius:
                      (size * (isEquipped ? 0.42 : 0.32)).clamp(4.0, 26.0),
                  spreadRadius: isEquipped ? size * 0.04 : 0.0,
                ),
              ],
            ),
          ),
          if (isEquipped)
            Container(
              width: size * 0.96,
              height: size * 0.96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.75),
                  width: (size * 0.045).clamp(1.0, 2.2),
                ),
              ),
            ),
          OverflowBox(
            maxWidth: svgWidth,
            maxHeight: svgHeight,
            minWidth: svgWidth,
            minHeight: svgHeight,
            child: Opacity(
              opacity: gemOpacity,
              child: isLocked
                  ? ColorFiltered(
                      colorFilter: const ColorFilter.matrix(<double>[
                        0.72, 0.14, 0.14, 0, 0, //
                        0.14, 0.72, 0.14, 0, 0, //
                        0.14, 0.14, 0.72, 0, 0, //
                        0, 0, 0, 1, 0, //
                      ]),
                      child: SvgPicture.asset(
                        definition.gemAssetPath,
                        width: svgWidth,
                        height: svgHeight,
                        fit: BoxFit.contain,
                      ),
                    )
                  : SvgPicture.asset(
                      definition.gemAssetPath,
                      width: svgWidth,
                      height: svgHeight,
                      fit: BoxFit.contain,
                    ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      label:
          '${definition.name}, stage ${stage.label}${isEquipped ? ', equipped' : ''}',
      child: gemArt,
    );
  }
}
