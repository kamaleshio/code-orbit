import 'package:flutter/material.dart';
import 'package:codeorbit/core/constants/difficulties.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/count_up_text.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DifficultyBreakdownCard extends StatelessWidget {
  const DifficultyBreakdownCard({
    super.key,
    required this.easyCount,
    required this.mediumCount,
    required this.hardCount,
    required this.totalSolved,
  });

  final int easyCount;
  final int mediumCount;
  final int hardCount;
  final int totalSolved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n?.difficultyBreakdown ?? 'Difficulty breakdown',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    color: AppColors.darkTextPrimary,
                    fontSize: 16,
                    height: 22 / 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                l10n?.solvesCount(totalSolved) ?? '$totalSolved solves',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: ['NotoSansTamil'],
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.darkTextTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Continuous Figma 8px pill bar (Easy -> Medium -> Hard)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: totalSolved == 0
                  ? Container(color: AppColors.heatmapEmpty)
                  : Row(
                      children: [
                        if (easyCount > 0)
                          Expanded(
                            flex: easyCount,
                            child:
                                Container(color: ProblemDifficulty.easy.color),
                          ),
                        if (mediumCount > 0)
                          Expanded(
                            flex: mediumCount,
                            child: Container(
                                color: ProblemDifficulty.medium.color),
                          ),
                        if (hardCount > 0)
                          Expanded(
                            flex: hardCount,
                            child:
                                Container(color: ProblemDifficulty.hard.color),
                          ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 14),

          // Clean 3-column Figma summary strip (no inner card borders)
          Row(
            children: [
              Expanded(
                child: _buildDiffColumn(
                  l10n?.difficultyEasy ?? 'Easy',
                  easyCount,
                  ProblemDifficulty.easy.color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDiffColumn(
                  l10n?.difficultyMedium ?? 'Medium',
                  mediumCount,
                  ProblemDifficulty.medium.color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDiffColumn(
                  l10n?.difficultyHard ?? 'Hard',
                  hardCount,
                  ProblemDifficulty.hard.color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiffColumn(String label, int count, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: ['NotoSansTamil'],
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.darkTextTertiary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        CountUpText(
          target: count,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            height: 24 / 20,
            fontWeight: FontWeight.w700,
            color: AppColors.darkTextPrimary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
