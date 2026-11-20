import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Single, actionable sync banner without duplicated messages or redundant alerts.
class SyncStatusBanner extends StatelessWidget {
  const SyncStatusBanner({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.isError = false,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final bgColor = isError
        ? AppColors.error.withValues(alpha: 0.15)
        : AppColors.primary.withValues(alpha: 0.12);
    final borderColor = isError
        ? AppColors.error.withValues(alpha: 0.3)
        : AppColors.primary.withValues(alpha: 0.25);
    final iconColor = isError ? AppColors.error : AppColors.primary;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md16,
        vertical: AppSpacing.sm8,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md16,
        vertical: AppSpacing.sm8,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadii.mdBorder,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.sync,
            color: iconColor,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm8),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextPrimary,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm8),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm8,
                vertical: AppSpacing.xs4,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel,
              style: AppTypography.labelMedium.copyWith(
                color: iconColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
