import 'package:codeorbit/core/constants/difficulties.dart';
import 'package:codeorbit/core/constants/platforms.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/url_validator.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ActivityListTile extends StatelessWidget {
  const ActivityListTile({
    super.key,
    required this.activity,
    required this.onTap,
    required this.onDelete,
  });

  final ActivityEntry activity;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  Future<void> _launchUrl(BuildContext context) async {
    final url = activity.problemUrl;
    if (url == null || url.trim().isEmpty) {
      return;
    }
    await UrlValidator.launchWebUrl(context, url);
  }

  @override
  Widget build(BuildContext context) {
    final platform = CodingPlatform.fromString(activity.platform);
    final difficulty = ProblemDifficulty.fromString(activity.difficulty);

    return Dismissible(
      key: ValueKey(activity.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg24),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.85),
          borderRadius: AppRadii.cardRadius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delete_outline_rounded, color: AppColors.white),
            const SizedBox(width: AppSpacing.sm8),
            Text(
              'Delete',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm8),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: AppRadii.cardRadius,
          border: Border.all(
            color: AppColors.darkBorderSubtle,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.cardRadius,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Platform Chip + Difficulty Badge + External URL
                  Row(
                    children: [
                      // Platform Tag
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: platform.color.withValues(alpha: 0.15),
                          borderRadius: AppRadii.pillRadius,
                          border: Border.all(
                            color: platform.color.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          platform.displayName,
                          style: AppTypography.codeSmall.copyWith(
                            color: platform.color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm8),
                      // Difficulty Tag
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: difficulty.color.withValues(alpha: 0.15),
                          borderRadius: AppRadii.pillRadius,
                        ),
                        child: Text(
                          difficulty.displayName,
                          style: AppTypography.codeSmall.copyWith(
                            color: difficulty.color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Optional Time Spent (Never show fake 0m)
                      if (activity.timeSpentMinutes != null &&
                          activity.timeSpentMinutes! > 0) ...[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: AppColors.darkTextTertiary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${activity.timeSpentMinutes}m',
                              style: AppTypography.codeSmall.copyWith(
                                color: AppColors.darkTextTertiary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: AppSpacing.sm8),
                      ],
                      // Study Workspace Icon
                      IconButton(
                        icon: const Icon(
                          Icons.draw_outlined,
                          size: 18,
                          color: AppColors.accent,
                        ),
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                        tooltip: 'Study Workspace',
                        onPressed: () =>
                            context.push('/study-workspace/${activity.id}'),
                      ),
                      const SizedBox(width: AppSpacing.sm8),
                      // External Link Icon
                      if (activity.problemUrl != null &&
                          activity.problemUrl!.trim().isNotEmpty)
                        IconButton(
                          icon: const Icon(
                            Icons.open_in_new_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          tooltip: 'Open in browser',
                          onPressed: () => _launchUrl(context),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm8),

                  // Problem Title
                  Text(
                    activity.title,
                    style: AppTypography.headingSmall.copyWith(
                      color: AppColors.darkTextPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Topic Tag & Notes snippet
                  const SizedBox(height: AppSpacing.sm8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurfaceHigh,
                          borderRadius: AppRadii.pillRadius,
                        ),
                        child: Text(
                          activity.topic,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ),
                      if (activity.notes != null &&
                          activity.notes!.trim().isNotEmpty) ...[
                        const SizedBox(width: AppSpacing.sm8),
                        Expanded(
                          child: Text(
                            activity.notes!,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.darkTextTertiary,
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
