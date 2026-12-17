import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/features/study_workspace/domain/html_markdown_parser.dart';
import 'package:codeorbit/features/study_workspace/domain/topic_concept_glossary.dart';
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

    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) return;
    if (await canLaunchUrl(uri)) {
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

    final concepts = TopicConceptGlossary.conceptsForTags(
      tagsList,
      primaryTopic: activity.topic,
    );

    final diffColor = _getDifficultyColor(activity.difficulty);
    final rawStatement = activity.notes?.trim() ?? '';
    final hasOfficialUrl =
        activity.problemUrl != null && activity.problemUrl!.trim().isNotEmpty;

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        // 1. Legitimate problem metadata & official external link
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
                  if (hasOfficialUrl)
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

        // 2. Problem Statement (only retrieved content, never fabricated)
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
              if (rawStatement.isNotEmpty)
                ...ProblemContentParser.parse(rawStatement)
              else ...[
                Text(
                  'Statement not available offline',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.darkTextSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (hasOfficialUrl) ...[
                  const SizedBox(height: AppSpacing.sm8),
                  AppButton(
                    text: 'View Official Problem',
                    variant: AppButtonVariant.secondary,
                    isFullWidth: false,
                    icon: Icons.open_in_new_rounded,
                    onPressed: () => _launchProblemUrl(context),
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md16),

        // 3. Curated static glossary mapped from the problem's real topic tags
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Concepts for this topic',
                style: AppTypography.headingSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm8),
              for (var i = 0; i < concepts.length; i++) ...[
                if (i > 0)
                  const Divider(height: 18, color: AppColors.darkBorderSubtle),
                Text(
                  concepts[i].term,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  concepts[i].definition,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Why it matters: ${concepts[i].whyItMatters}',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12,
                    color: AppColors.darkTextSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Typical use: ${concepts[i].typicalUse}',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12,
                    color: AppColors.darkTextTertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
