import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/features/study_workspace/domain/html_markdown_parser.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ProblemStatementView extends StatelessWidget {
  const ProblemStatementView({
    super.key,
    required this.activity,
  });

  final ActivityEntry activity;

  Color _getDifficultyColor(String diff) {
    switch (diff.toLowerCase()) {
      case 'easy':
        return AppColors.easy;
      case 'medium':
        return AppColors.medium;
      case 'hard':
        return AppColors.hard;
      default:
        return AppColors.accent;
    }
  }

  Future<void> _launchProblemUrl(BuildContext context) async {
    final url = activity.problemUrl;
    if (url == null || url.isEmpty) return;

    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await Haptics.selectionClick();
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagsList = (activity.tags ?? '')
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final diffColor = _getDifficultyColor(activity.difficulty);

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        // Title & Badges
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm8,
                      vertical: AppSpacing.xs4,
                    ),
                    decoration: BoxDecoration(
                      color: diffColor.withValues(alpha: 0.15),
                      borderRadius: AppRadii.pillRadius,
                      border:
                          Border.all(color: diffColor.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      activity.difficulty,
                      style: AppTypography.labelSmall.copyWith(
                        color: diffColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm8,
                      vertical: AppSpacing.xs4,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.darkSurfaceHigh,
                      borderRadius: AppRadii.pillRadius,
                    ),
                    child: Text(
                      activity.platform,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (activity.problemUrl != null &&
                      activity.problemUrl!.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      color: AppColors.primary,
                      tooltip: 'Open in ${activity.platform}',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _launchProblemUrl(context),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm8),
              Text(
                '${activity.problemNumber != null ? '${activity.problemNumber}. ' : ''}${activity.title}',
                style: AppTypography.headingMedium.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (tagsList.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: tagsList.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.darkSurfaceHigh,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.darkBorder),
                      ),
                      child: Text(
                        tag,
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.darkTextTertiary,
                          fontSize: 11,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md16),

        // Problem Description
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Problem Statement',
                style: AppTypography.headingSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md12),
              ...ProblemContentParser.parse(
                activity.notes ??
                    'No statement available. Sync or re-import the problem to fetch the full description.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
