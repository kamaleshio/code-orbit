import 'package:flutter/material.dart';
import 'package:codeorbit/core/constants/difficulties.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/count_up_text.dart';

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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Difficulty Breakdown',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm8),
              Text(
                '$totalSolved Total Solved',
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md16),

          // Multi-segmented bar
          ClipRRect(
            borderRadius: AppRadii.pillRadius,
            child: SizedBox(
              height: 10,
              child: totalSolved == 0
                  ? Container(color: AppColors.darkSurfaceHigh)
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
          const SizedBox(height: AppSpacing.md16),

          // 3 Stat Columns
          Row(
            children: [
              _buildDiffColumn('Easy', easyCount, ProblemDifficulty.easy.color),
              _buildDiffColumn(
                  'Medium', mediumCount, ProblemDifficulty.medium.color),
              _buildDiffColumn('Hard', hardCount, ProblemDifficulty.hard.color),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiffColumn(String label, int count, Color color) {
    return Expanded(
      child: Column(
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
              Text(
                label,
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          CountUpText(
            target: count,
            style: AppTypography.headingMedium.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
