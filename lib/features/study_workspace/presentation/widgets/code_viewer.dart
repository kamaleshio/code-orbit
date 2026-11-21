import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/features/study_workspace/domain/syntax_highlighter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CodeViewer extends StatelessWidget {
  const CodeViewer({
    super.key,
    required this.code,
    this.language,
    this.title,
    this.onEdit,
  });

  final String code;
  final String? language;
  final String? title;
  final VoidCallback? onEdit;

  Future<void> _copyToClipboard(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    await Haptics.selectionClick();
    if (context.mounted) {
      AppSnackbar.showSuccess(context, 'Copied code to clipboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lines = code.split('\n');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceHigh,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md12,
              vertical: AppSpacing.sm8,
            ),
            decoration: const BoxDecoration(
              color: AppColors.darkSurface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              border: Border(bottom: BorderSide(color: AppColors.darkBorder)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.code_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.xs4),
                Expanded(
                  child: Text(
                    title ?? language ?? 'Source Code',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.darkTextSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onEdit != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    color: AppColors.darkTextSecondary,
                    tooltip: 'Edit Template',
                    visualDensity: VisualDensity.compact,
                    onPressed: onEdit,
                  ),
                IconButton(
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  color: AppColors.darkTextSecondary,
                  tooltip: 'Copy Code',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _copyToClipboard(context),
                ),
              ],
            ),
          ),
          // Code Box
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(AppSpacing.md12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Line Numbers
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(
                    lines.length,
                    (i) => Text(
                      '${i + 1} ',
                      style: AppTypography.codeNumber.copyWith(
                        color: AppColors.darkTextTertiary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm8),
                // Highlighted Code
                SelectableText.rich(
                  SyntaxHighlighter.highlight(code, language: language),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
