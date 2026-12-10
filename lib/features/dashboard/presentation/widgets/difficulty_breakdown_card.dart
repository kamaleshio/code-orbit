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
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Difficulty breakdown',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$totalSolved total',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkTextTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Multi-segmented bar with 2px Figma gaps
          ClipRRect(
            borderRadius: AppRadii.pillRadius,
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
                        if (easyCount > 0 &&
                            (mediumCount > 0 || hardCount > 0))
                          const SizedBox(width: 2),
                        if (mediumCount > 0)
                          Expanded(
                            flex: mediumCount,
                            child: Container(
                                color: ProblemDifficulty.medium.color),
                          ),
                        if (mediumCount > 0 && hardCount > 0)
                          const SizedBox(width: 2),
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

          // 3 Stat Tiles
          Row(
            children: [
              Expanded(
                child: _buildDiffColumn(
                    'Easy', easyCount, ProblemDifficulty.easy.color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDiffColumn(
                    'Medium', mediumCount, ProblemDifficulty.medium.color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDiffColumn(
                    'Hard', hardCount, ProblemDifficulty.hard.color),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiffColumn(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF15181C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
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
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkTextSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          CountUpText(
            target: count,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
