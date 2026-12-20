import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:flutter/material.dart';

/// Displays the 7-day Production Trial progress after Deploy completes.
class ProductionTrialCard extends StatelessWidget {
  const ProductionTrialCard({
    required this.trial,
    super.key,
  });

  final ProductionTrialEvaluation trial;

  @override
  Widget build(BuildContext context) {
    final completed = trial.completed;
    final accent =
        completed ? const Color(0xFFA855F7) : const Color(0xFF22D3EE);

    return Semantics(
      label:
          'Production Trial, ${trial.consecutiveDays} of 7 consecutive days completed',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md12),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: AppRadii.cardRadius,
          border: Border.all(
            color: accent.withValues(alpha: completed ? 0.65 : 0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  completed ? Icons.verified_rounded : Icons.timeline_rounded,
                  size: 18,
                  color: accent,
                ),
                const SizedBox(width: AppSpacing.sm8),
                Expanded(
                  child: Text(
                    'Production Trial',
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: 14,
                      color: AppColors.darkTextPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: AppRadii.fullBorder,
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    completed
                        ? 'Complete'
                        : '${trial.consecutiveDays} / 7 days',
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 12,
                      color: AppColors.darkTextPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (idx) {
                final done = idx < trial.dayCompletedFlags.length &&
                    trial.dayCompletedFlags[idx];
                return Expanded(
                  child: Semantics(
                    label:
                        'Trial Day ${idx + 1}: ${done ? 'completed' : 'pending'}',
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done
                                ? accent.withValues(alpha: 0.25)
                                : AppColors.darkSurfaceHigh,
                            border: Border.all(
                              color: done ? accent : AppColors.darkBorderSubtle,
                              width: done ? 1.8 : 1.0,
                            ),
                          ),
                          child: Center(
                            child: done
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: accent,
                                  )
                                : Text(
                                    '${idx + 1}',
                                    style: AppTypography.labelSmall.copyWith(
                                      fontSize: 12,
                                      color: AppColors.darkTextSecondary,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'D${idx + 1}',
                          style: AppTypography.labelSmall.copyWith(
                            fontSize: 12,
                            color: done
                                ? AppColors.darkTextPrimary
                                : AppColors.darkTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.sm8),
            Text(
              completed
                  ? '7-day trial verified! Singularity Architect unlocked.'
                  : 'Complete 1 synced solve daily for 7 consecutive days after Deploy. Missing a day resets the trial to 0.',
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12,
                color: AppColors.darkTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
