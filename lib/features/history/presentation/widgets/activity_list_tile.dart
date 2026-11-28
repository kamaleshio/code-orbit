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
        margin: const EdgeInsets.only(bottom: 6),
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
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md12,
                vertical: AppSpacing.sm8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Platform Chip + Difficulty Badge + Actions
                  Row(
                    children: [
                      // Platform Tag
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 1,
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
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Difficulty Tag
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 1,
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
                            fontSize: 11,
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
                              size: 13,
                              color: AppColors.darkTextTertiary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${activity.timeSpentMinutes}m',
                              style: AppTypography.codeSmall.copyWith(
                                color: AppColors.darkTextTertiary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 6),
                      ],
                      // Study Workspace Icon
                      IconButton(
                        icon: const Icon(
                          Icons.draw_outlined,
                          size: 17,
                          color: AppColors.accent,
                        ),
                        style: IconButton.styleFrom(
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          minimumSize: const Size(28, 28),
                          padding: const EdgeInsets.all(2),
                        ),
                        tooltip: 'Study Workspace',
                        onPressed: () =>
                            context.push('/study-workspace/${activity.id}'),
                      ),
                      // External Link Icon
                      if (activity.problemUrl != null &&
                          activity.problemUrl!.trim().isNotEmpty) ...[
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(
                            Icons.open_in_new_rounded,
                            size: 17,
                            color: AppColors.primary,
                          ),
                          style: IconButton.styleFrom(
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            minimumSize: const Size(28, 28),
                            padding: const EdgeInsets.all(2),
                          ),
                          tooltip: 'Open in browser',
                          onPressed: () => _launchUrl(context),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),

                  // Problem Title
                  Text(
                    activity.title,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.darkTextPrimary,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Topic Tag & Notes snippet
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurfaceHigh,
                          borderRadius: AppRadii.pillRadius,
                        ),
                        child: Text(
                          activity.topic,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      if (activity.notes != null &&
                          activity.notes!.trim().isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            activity.notes!,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.darkTextTertiary,
                              fontStyle: FontStyle.italic,
                              fontSize: 11,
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
