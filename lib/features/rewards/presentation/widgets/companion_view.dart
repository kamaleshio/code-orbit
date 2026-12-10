import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';

enum CompanionAnimState { idle, celebrate, sleep }

/// Figma-exact SVG Layered Mascot Renderer (`Ursa Majoris`, `Fennec V`, `Athena IV`, `Bahamut`).
class CompanionView extends StatefulWidget {
  const CompanionView({
    required this.companionId,
    this.animState = CompanionAnimState.idle,
    this.size = 122,
    this.showHabitatRings = true,
    super.key,
  });

  final String companionId;
  final CompanionAnimState animState;
  final double size;
  final bool showHabitatRings;

  @override
  State<CompanionView> createState() => _CompanionViewState();
}

class _CompanionViewState extends State<CompanionView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final s = widget.size;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = reduceMotion ? 0.0 : _controller.value;
        final bobY = switch (widget.animState) {
          CompanionAnimState.idle => math.sin(t * math.pi) * -3.5,
          CompanionAnimState.celebrate =>
            math.sin(t * math.pi * 2) * -6.0,
          CompanionAnimState.sleep => math.sin(t * math.pi) * 1.5,
        };
        final scale = switch (widget.animState) {
          CompanionAnimState.celebrate =>
            1.0 + math.sin(t * math.pi * 2).abs() * 0.05,
          CompanionAnimState.sleep => 0.96,
          CompanionAnimState.idle => 1.0,
        };

        return SizedBox(
          width: s,
          height: s,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.showHabitatRings && widget.companionId == 'companion_bear')
                Transform.rotate(
                  angle: reduceMotion ? 0.0 : t * 0.12,
                  child: SvgPicture.asset(
                    FigmaAssets.companionHabitatRings,
                    width: s,
                    height: s,
                  ),
                ),
              Transform.translate(
                offset: Offset(0, bobY),
                child: Transform.scale(
                  scale: scale,
                  child: _buildLayeredPortrait(s),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLayeredPortrait(double s) {
    switch (widget.companionId) {
      case 'companion_bear':
        return SizedBox(
          width: s,
          height: s,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _rel(s, 0.2286, 0.6475, 0.5428, 0.2705,
                  FigmaAssets.companionTorso),
              _rel(s, 0.1055, 0.674, 0.1978, 0.203,
                  FigmaAssets.companionLeftShoulder),
              _rel(s, 0.6967, 0.674, 0.1978, 0.203,
                  FigmaAssets.companionRightShoulder),
              _rel(s, 0.123, 0.082, 0.2622, 0.2623,
                  FigmaAssets.companionLeftEar),
              _rel(s, 0.6148, 0.082, 0.2622, 0.2623,
                  FigmaAssets.companionRightEar),
              _rel(s, 0.1636, 0.1803, 0.6728, 0.5820,
                  FigmaAssets.companionHeadShell),
              _rel(
                s,
                0.2373,
                0.2869,
                0.5254,
                0.4098,
                FigmaAssets.companionFaceVisor,
                opacity: widget.animState == CompanionAnimState.sleep
                    ? 0.55
                    : 1.0,
              ),
              _rel(s, 0.45, 0.5164, 0.10, 0.0951,
                  FigmaAssets.companionMuzzleStar),
            ],
          ),
        );
      case 'companion_owl':
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            color: const Color(0xFF232E3C),
            borderRadius: BorderRadius.circular(s * 0.2),
          ),
          child: Opacity(
            opacity: widget.animState == CompanionAnimState.sleep ? 0.72 : 0.92,
            child: Stack(
              children: [
                _rel(s, 0.1405, 0.1278, 0.719, 0.7555,
                    FigmaAssets.companionOwlCasing),
                _rel(s, 0.175, 0.3333, 0.3333, 0.3334,
                    FigmaAssets.companionOwlLeftLens),
                _rel(s, 0.4917, 0.3333, 0.3333, 0.3334,
                    FigmaAssets.companionOwlRightLens),
                _rel(s, 0.4458, 0.5833, 0.1084, 0.1134,
                    FigmaAssets.companionOwlBeak),
              ],
            ),
          ),
        );
      case 'companion_dragon':
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            color: const Color(0xFF2C2540),
            borderRadius: BorderRadius.circular(s * 0.2),
          ),
          child: Opacity(
            opacity: widget.animState == CompanionAnimState.sleep ? 0.72 : 0.92,
            child: Stack(
              children: [
                _rel(s, 0.0833, 0.10, 0.8334, 0.3333,
                    FigmaAssets.companionDragonHorns),
                _rel(s, 0.1667, 0.2167, 0.6666, 0.6833,
                    FigmaAssets.companionDragonHelmet),
              ],
            ),
          ),
        );
      case 'companion_fox':
      default:
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            color: const Color(0xFF312720),
            borderRadius: BorderRadius.circular(s * 0.2),
          ),
          child: Opacity(
            opacity: widget.animState == CompanionAnimState.sleep ? 0.78 : 0.92,
            child: Stack(
              children: [
                _rel(s, 0.1134, 0.0483, 0.7732, 0.5017,
                    FigmaAssets.companionNovaAntennaEars),
                _rel(s, 0.1101, 0.3833, 0.7798, 0.5375,
                    FigmaAssets.companionNovaHeadCasing),
                _rel(s, 0.2493, 0.5083, 0.5014, 0.2232,
                    FigmaAssets.companionNovaSleepingVisor),
                _rel(s, 0.4167, 0.7167, 0.1666, 0.1333,
                    FigmaAssets.companionNovaMuzzle),
              ],
            ),
          ),
        );
    }
  }

  Widget _rel(
    double size,
    double leftPct,
    double topPct,
    double widthPct,
    double heightPct,
    String asset, {
    double opacity = 1.0,
  }) {
    final svg = SvgPicture.asset(
      asset,
      fit: BoxFit.contain,
    );
    return Positioned(
      left: size * leftPct,
      top: size * topPct,
      width: size * widthPct,
      height: size * heightPct,
      child: opacity < 1.0 ? Opacity(opacity: opacity, child: svg) : svg,
    );
  }
}
