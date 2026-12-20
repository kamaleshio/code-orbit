import 'package:codeorbit/core/constants/difficulties.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/constants/platforms.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/url_validator.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class ActivityListTile extends StatelessWidget {
  const ActivityListTile({
    super.key,
    required this.activity,
    required this.onTap,
    required this.onDelete,
    this.showPlatformTag = true,
    this.dashboardCompact = false,
    this.historyGrouped = false,
  });

  final ActivityEntry activity;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool showPlatformTag;
  final bool dashboardCompact;
  final bool historyGrouped;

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
    final l10n = AppLocalizations.of(context);

    if (historyGrouped) {
      return Dismissible(
        key: ValueKey(activity.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: AppSpacing.lg24),
          color: AppColors.error.withValues(alpha: 0.85),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline_rounded, color: AppColors.white),
              SizedBox(width: AppSpacing.sm8),
              Text(
                'Delete',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        onDismissed: (_) => onDelete(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: Center(
                      child: Text(
                        '${activity.completionDate.day}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 18,
                          height: 24 / 18,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.35,
                          color: AppColors.darkTextTertiary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            height: 19 / 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: difficulty.displayName,
                                style: TextStyle(
                                  color: difficulty.color,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text:
                                    ' · ${activity.topic}${showPlatformTag ? ' · ${platform.displayName}' : ''}',
                                style: const TextStyle(
                                  color: AppColors.darkTextTertiary,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            height: 15 / 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: l10n?.studyAction ?? 'Study',
                    child: Tooltip(
                      message: l10n?.studyAction ?? 'Study',
                      child: InkWell(
                        onTap: () =>
                            context.push('/study-workspace/${activity.id}'),
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 40,
                          height: 44,
                          child: Center(
                            child: SvgPicture.asset(
                              FigmaAssets.studyProblemIcon,
                              width: 17,
                              height: 17,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: l10n?.linkAction ?? 'Link',
                    child: Tooltip(
                      message: hasUrl
                          ? (l10n?.linkAction ?? 'Link')
                          : 'No problem link saved',
                      child: InkWell(
                        onTap: hasUrl ? () => _launchUrl(context) : null,
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 40,
                          height: 44,
                          child: Center(
                            child: Opacity(
                              opacity: hasUrl ? 1.0 : 0.35,
                              child: SvgPicture.asset(
                                FigmaAssets.openOriginalProblemIcon,
                                width: 17,
                                height: 17,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (dashboardCompact) {
      return Dismissible(
        key: ValueKey(activity.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: AppSpacing.lg24),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline_rounded, color: AppColors.white),
              SizedBox(width: AppSpacing.sm8),
              Text(
                'Delete',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        onDismissed: (_) => onDelete(),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.darkBorderSubtle),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              height: 19 / 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: difficulty.displayName,
                                  style: TextStyle(
                                    color: difficulty.color,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      ' · ${activity.topic}${showPlatformTag ? ' · ${platform.displayName}' : ''}',
                                  style: const TextStyle(
                                    color: AppColors.darkTextTertiary,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              height: 15 / 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Study pill (#342E19 bg, #655623 border, #FFD75F text + chevronStudy)
                    InkWell(
                      onTap: () =>
                          context.push('/study-workspace/${activity.id}'),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF342E19),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF655623)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n?.studyAction ?? 'Study',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: ['NotoSansTamil'],
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            SvgPicture.asset(
                              FigmaAssets.chevronStudy,
                              width: 11,
                              height: 11,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Link pill (#252A32 bg, #30343A border, #EEF0F2 text + chevronLink)
                    InkWell(
                      onTap: hasUrl ? () => _launchUrl(context) : null,
                      borderRadius: BorderRadius.circular(10),
                      child: Opacity(
                        opacity: hasUrl ? 1.0 : 0.45,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFF252A32),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.darkBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n?.linkAction ?? 'Link',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: ['NotoSansTamil'],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFEEF0F2),
                                ),
                              ),
                              const SizedBox(width: 4),
                              SvgPicture.asset(
                                FigmaAssets.chevronLink,
                                width: 11,
                                height: 11,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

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
                              onTap: () => context
                                  .push('/study-workspace/${activity.id}'),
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
