import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Displays the entry-point chooser when the user taps `+` or `Log a Problem`.
Future<void> showAddProblemOptionsSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.darkSurface,
    shape: const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(AppRadii.card20)),
      side: BorderSide(color: AppColors.darkBorder),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Add Solved Problem',
              style: AppTypography.headingMedium.copyWith(
                color: AppColors.darkTextPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs4),
            Text(
              'Solve directly on LeetCode to auto-push to GitHub, or log any solve offline.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md16),
            _AddOptionTile(
              icon: Icons.terminal_rounded,
              iconColor: AppColors.primary,
              title: 'Solve on LeetCode',
              subtitle:
                  'Open problem in app, detect Accepted submit, and auto-push to GitHub',
              onTap: () {
                Navigator.of(ctx).pop();
                context.push('/activity/solve-leetcode');
              },
            ),
            const SizedBox(height: AppSpacing.sm8),
            _AddOptionTile(
              icon: Icons.edit_calendar_rounded,
              iconColor: AppColors.success,
              title: 'Log Manually',
              subtitle:
                  'Record any problem from LeetCode, Codeforces, or offline practice',
              onTap: () {
                Navigator.of(ctx).pop();
                context.push('/activity/add');
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _AddOptionTile extends StatelessWidget {
  const _AddOptionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.mdBorder,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md12),
        decoration: BoxDecoration(
          color: AppColors.darkSurfaceHigh,
          borderRadius: AppRadii.mdBorder,
          border: Border.all(color: AppColors.darkBorderSubtle),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: AppRadii.smBorder,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: AppSpacing.md12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.darkTextSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
