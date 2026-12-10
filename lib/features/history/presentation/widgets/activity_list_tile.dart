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
    this.showPlatformTag = true,
  });

  final ActivityEntry activity;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool showPlatformTag;

  Future<void> _launchUrl(BuildContext context) async {
    final url = activity.problemUrl;
    if (url == null || url.trim().isEmpty) {
      return;
    }
    await UrlValidator.launchWebUrl(context, url);
  }

  Widget _buildActionPill({
    required IconData icon,
    required String label,
    required String tooltip,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.pillRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: onTap != null
                ? color.withValues(alpha: 0.12)
                : AppColors.darkSurfaceHigh.withValues(alpha: 0.5),
            borderRadius: AppRadii.pillRadius,
            border: Border.all(
              color: onTap != null
                  ? color.withValues(alpha: 0.35)
                  : AppColors.darkBorderSubtle.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTypography.codeSmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final platform = CodingPlatform.fromString(activity.platform);
    final difficulty = ProblemDifficulty.fromString(activity.difficulty);
    final hasUrl =
        activity.problemUrl != null && activity.problemUrl!.trim().isNotEmpty;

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
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: Border.all(
            color: const Color(0xFF2D3238),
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
                  // Top Row: Platform Chip (when multi-platform) + Difficulty Badge + Time
                  Row(
                    children: [
                      if (showPlatformTag) ...[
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
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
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
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Optional Time Spent (Never show fake 0m)
                      if (activity.timeSpentMinutes != null &&
                          activity.timeSpentMinutes! > 0)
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
                              ),
                            ),
                          ],
                        ),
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

                  // Topic Tag & Consistent Palette Action Row
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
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
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ] else
                        const Spacer(),
                      const SizedBox(width: 6),
                      Flexible(
                        flex: 0,
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          alignment: WrapAlignment.end,
                          children: [
                            if (activity.githubSyncState == 'pending_push' ||
                                activity.githubSyncState == 'pending')
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.warning.withValues(alpha: 0.14),
                                  borderRadius: AppRadii.smBorder,
                                ),
                                child: Text(
                                  'Pending push',
                                  style: AppTypography.codeSmall.copyWith(
                                    color: AppColors.warning,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            if (activity.githubCommitUrl != null &&
                                activity.githubCommitUrl!.trim().isNotEmpty)
                              _buildActionPill(
                                icon: Icons.code_rounded,
                                label: 'View on GitHub',
                                tooltip: 'View on GitHub',
                                color: AppColors.success,
                                onTap: () => UrlValidator.launchWebUrl(
                                  context,
                                  activity.githubCommitUrl!,
                                ),
                              ),
                            _buildActionPill(
                              icon: Icons.edit_note_rounded,
                              label: 'Study',
                              tooltip: 'Open Study Workspace',
                              color: AppColors.primary,
                              onTap: () =>
                                  context.push('/study-workspace/${activity.id}'),
                            ),
                            _buildActionPill(
                              icon: Icons.open_in_new_rounded,
                              label: 'Link',
                              tooltip: hasUrl
                                  ? 'Open problem link'
                                  : 'No problem link saved',
                              color: hasUrl
                                  ? AppColors.darkTextPrimary
                                  : AppColors.darkTextTertiary,
                              onTap: hasUrl ? () => _launchUrl(context) : null,
                            ),
                          ],
                        ),
                      ),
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
