import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_widget.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';

/// Shows a Stone's art, lore, stage, progress bar, Beta-gated conditions,
/// Exo-Hand equip toggle, and "Replay animation" button once unlocked.
class StoneDetailSheet extends StatefulWidget {
  const StoneDetailSheet({
    required this.state,
    this.onReplayAnimation,
    this.onToggleEquip,
    super.key,
  });

  final ReconciledStoneState state;
  final VoidCallback? onReplayAnimation;
  final Future<void> Function({required bool equip})? onToggleEquip;

  static Future<void> show(
    BuildContext context, {
    required ReconciledStoneState state,
    VoidCallback? onReplayAnimation,
    Future<void> Function({required bool equip})? onToggleEquip,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StoneDetailSheet(
        state: state,
        onReplayAnimation: onReplayAnimation,
        onToggleEquip: onToggleEquip,
      ),
    );
  }

  @override
  State<StoneDetailSheet> createState() => _StoneDetailSheetState();
}

class _StoneDetailSheetState extends State<StoneDetailSheet> {
  late bool _equipped;
  bool _toggling = false;

  @override
  void initState() {
    super.initState();
    _equipped = widget.state.isEquipped;
  }

  @override
  Widget build(BuildContext context) {
    final eval = widget.state.evaluation;
    final def = eval.definition;
    final stage = widget.state.displayStage;
    final conditionsRevealed = stage.order >= StoneStage.beta.order;
    final accent =
        stage == StoneStage.locked ? AppColors.darkTextSecondary : def.color;
    final visualState = stage == StoneStage.locked
        ? StoneVisualState.locked
        : (_equipped ? StoneVisualState.equipped : StoneVisualState.unlocked);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.darkBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg24,
            AppSpacing.md12,
            AppSpacing.lg24,
            MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.darkBorder,
                    borderRadius: AppRadii.fullBorder,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg24),
              Row(
                children: [
                  StoneWidget(
                    definition: def,
                    stage: stage,
                    visualState: visualState,
                    size: 72,
                  ),
                  const SizedBox(width: AppSpacing.md16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          def.name,
                          style: AppTypography.headingMedium.copyWith(
                            color: AppColors.darkTextPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm8 + 2,
                            vertical: AppSpacing.xs4,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: AppRadii.fullBorder,
                            border: Border.all(
                              color: accent.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Text(
                            'Stage: ${stage.label}',
                            style: AppTypography.labelSmall.copyWith(
                              fontSize: 12,
                              color: AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md16),
              Text(
                '"${def.lore}"',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.darkTextSecondary,
                  fontStyle: FontStyle.italic,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progress',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${(eval.progress * 100).round()}%',
                          style: AppTypography.labelLarge.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    ClipRRect(
                      borderRadius: AppRadii.fullBorder,
                      child: LinearProgressIndicator(
                        value: eval.progress,
                        minHeight: 8,
                        backgroundColor: AppColors.darkSurfaceHigh,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    Text(
                      eval.progressLabel,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12,
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                    if (eval.secondaryLabel != null) ...[
                      const SizedBox(height: AppSpacing.xs4),
                      Text(
                        eval.secondaryLabel!,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12,
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          conditionsRevealed
                              ? Icons.visibility_rounded
                              : Icons.lock_outline_rounded,
                          size: 18,
                          color: conditionsRevealed
                              ? accent
                              : AppColors.darkTextSecondary,
                        ),
                        const SizedBox(width: AppSpacing.sm8),
                        Expanded(
                          child: Text(
                            'Unlock Conditions',
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    Text(
                      conditionsRevealed
                          ? def.requirementSummary
                          : 'Classified until Beta stage (60% progress). Keep logging verified synced solves.',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13,
                        color: conditionsRevealed
                            ? AppColors.darkTextPrimary
                            : AppColors.darkTextSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              if (eval.unlocked) ...[
                if (widget.onToggleEquip != null) ...[
                  const SizedBox(height: AppSpacing.md16),
                  AppButton(
                    text: _equipped
                        ? 'Unequip from Exo-Hand'
                        : 'Equip to Exo-Hand',
                    variant: AppButtonVariant.secondary,
                    icon: _equipped
                        ? Icons.remove_circle_outline_rounded
                        : Icons.add_circle_outline_rounded,
                    isLoading: _toggling,
                    onPressed: _toggling
                        ? null
                        : () async {
                            final next = !_equipped;
                            setState(() => _toggling = true);
                            try {
                              await widget.onToggleEquip!(equip: next);
                              if (mounted) {
                                setState(() => _equipped = next);
                              }
                            } finally {
                              if (mounted) {
                                setState(() => _toggling = false);
                              }
                            }
                          },
                  ),
                ],
                const SizedBox(height: AppSpacing.sm8),
                AppButton(
                  text: 'Replay animation',
                  variant: AppButtonVariant.secondary,
                  icon: Icons.play_circle_outline_rounded,
                  onPressed: widget.onReplayAnimation ??
                      () {
                        Navigator.of(context).pop();
                      },
                ),
              ],
              const SizedBox(height: AppSpacing.sm8),
              AppButton(
                text: 'Close',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
