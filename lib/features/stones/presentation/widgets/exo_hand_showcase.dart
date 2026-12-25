import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_widget.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

export 'exo_hand_painter.dart';
export 'exo_hand_widget.dart';

/// Collection > Stones Orbit Gauntlet hero card matching Figma `46:860` (`Gauntlet showcase`),
/// wrapping [ExoHandWidget], interactive socket taps, slot telemetry footer, preview CTA,
/// deploy CTA slot, and PNG share action.
class ExoHandShowcase extends StatefulWidget {
  const ExoHandShowcase({
    required this.snapshot,
    required this.onSocketTap,
    this.showDeployButton = false,
    this.deployActionWidget,
    this.onPreviewTap,
    this.onShareTap,
    this.reduceMotion = false,
    super.key,
  });

  final ReconciledStonesSnapshot snapshot;
  final void Function(ReconciledStoneState stone) onSocketTap;
  final bool showDeployButton;
  final Widget? deployActionWidget;
  final VoidCallback? onPreviewTap;
  final VoidCallback? onShareTap;
  final bool reduceMotion;

  @override
  State<ExoHandShowcase> createState() => _ExoHandShowcaseState();
}

class _ExoHandShowcaseState extends State<ExoHandShowcase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  MotionPolicy _motionPolicy = const MotionPolicy(reduced: false);

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationState();
  }

  void _syncAnimationState() {
    final scoped = MotionPolicy.resolve(context);
    _motionPolicy =
        MotionPolicy(reduced: scoped.reduced || widget.reduceMotion);
    if (_motionPolicy.allowContinuousAnimation) {
      if (!_ambientController.isAnimating) {
        _ambientController.repeat();
      }
    } else if (_ambientController.isAnimating) {
      _ambientController.stop();
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _syncAnimationState();
    final equippedIds = <StoneId>{
      for (final entry in widget.snapshot.stones.entries)
        if (entry.value.isEquipped) entry.key,
    };
    final isFullActive =
        equippedIds.length == 6 && widget.snapshot.deployCompletedAt != null;

    return Semantics(
      label:
          'Orbit Gauntlet showcase with ${equippedIds.length} of 6 stones equipped',
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF18191D),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (isFullActive || equippedIds.isNotEmpty)
                ? const Color(0xFF5F4A45)
                : AppColors.darkBorderSubtle,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 4),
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
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isFullActive
                            ? const Color(0xFF453921)
                            : const Color(0xFF22262E),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        isFullActive
                            ? 'FULL STACK'
                            : '${equippedIds.length} / 6 EQUIPPED',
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
                ],
              ),
            ),
            SizedBox(
              height: 204,
              child: AnimatedBuilder(
                animation: _ambientController,
                builder: (context, _) {
                  return ExoHandWidget(
                    equippedStones: equippedIds,
                    stoneStates: widget.snapshot.stones,
                    motionPolicy: _motionPolicy,
                    animationPhase: _ambientController.value,
                    coreFusionProgress:
                        widget.snapshot.deployCompletedAt != null ? 0.85 : 0.0,
                    onSocketTap: widget.onSocketTap,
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
                          '${equippedIds.length} / 6 slotted',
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
                        Text(
                          '${widget.snapshot.unlockedCount} of 6 unlocked',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            height: 14 / 11,
                            color: AppColors.darkTextTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onShareTap != null || widget.onPreviewTap != null)
                    Flexible(
                      flex: 0,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.onShareTap != null)
                              Semantics(
                                button: true,
                                label: 'Share Exo-Hand card',
                                child: IconButton(
                                  onPressed: widget.onShareTap,
                                  tooltip: 'Share Exo-Hand',
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(
                                    Icons.ios_share_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            if (widget.onPreviewTap != null) ...[
                              const SizedBox(width: 6),
                              Semantics(
                                button: true,
                                label: 'Preview Finale',
                                child: InkWell(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    widget.onPreviewTap!();
                                  },
                                  borderRadius: BorderRadius.circular(10),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    child: Center(
                                      widthFactor: 1,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE9D590),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SvgPicture.asset(
                                              FigmaAssets.previewEyeIcon,
                                              width: 14,
                                              height: 14,
                                            ),
                                            const SizedBox(width: 5),
                                            const Text(
                                              'Preview',
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 12,
                                                height: 16 / 12,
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
                              ),
                            ],
                          ],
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
