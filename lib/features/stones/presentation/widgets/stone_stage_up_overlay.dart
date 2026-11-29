import 'dart:async';

import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_gem_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 1.5s Draft -> Beta glow-up celebration with haptic tick and confirmation toast.
class StoneStageUpOverlay extends ConsumerStatefulWidget {
  const StoneStageUpOverlay({
    required this.evaluation,
    super.key,
  });

  final StoneEvaluation evaluation;

  static Future<void> show(
    BuildContext context, {
    required StoneEvaluation evaluation,
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '${evaluation.definition.name} Stage Up',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: Duration.zero,
      pageBuilder: (_, __, ___) => StoneStageUpOverlay(evaluation: evaluation),
    );
    if (context.mounted) {
      AppSnackbar.showInfo(
        context,
        '${evaluation.definition.name} reached Beta · Conditions revealed!',
      );
    }
  }

  @override
  ConsumerState<StoneStageUpOverlay> createState() =>
      _StoneStageUpOverlayState();
}

class _StoneStageUpOverlayState extends ConsumerState<StoneStageUpOverlay>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _reduceMotion = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final profile = ref.read(userProfileProvider);
    final sysReduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _reduceMotion = profile.reduceMotion || sysReduce;

    _controller = AnimationController(
      vsync: this,
      duration: _reduceMotion
          ? const Duration(milliseconds: 300)
          : const Duration(milliseconds: 1500),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          Navigator.of(context).maybePop();
        }
      });

    unawaited(_controller!.forward());
    if (profile.hapticsEnabled) {
      unawaited(AppHaptics.selectionClick());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();
    final def = widget.evaluation.definition;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).maybePop(),
      child: Center(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final t = controller.value;
            final glow = _reduceMotion
                ? 1.0
                : Curves.easeInOut.transform((t * 1.4).clamp(0.0, 1.0));
            return Opacity(
              opacity: _reduceMotion
                  ? Curves.easeOut.transform(t)
                  : (t < 0.85
                      ? 1.0
                      : (1.0 - (t - 0.85) / 0.15).clamp(0.0, 1.0)),
              child: Container(
                margin: AppSpacing.pagePadding,
                padding: const EdgeInsets.all(AppSpacing.lg24),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: AppRadii.cardRadius,
                  border: Border.all(
                    color: def.color.withValues(alpha: 0.7),
                    width: 1.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: def.color.withValues(alpha: 0.35 * glow),
                      blurRadius: 28,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StoneGemGraphic(
                      definition: def,
                      stage: StoneStage.beta,
                      size: 76,
                      glowIntensity: glow,
                    ),
                    const SizedBox(height: AppSpacing.md16),
                    Text(
                      '${def.name} · Beta',
                      textAlign: TextAlign.center,
                      style: AppTypography.headingMedium.copyWith(
                        color: AppColors.darkTextPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs4),
                    Text(
                      'Exact unlock conditions revealed',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13,
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
