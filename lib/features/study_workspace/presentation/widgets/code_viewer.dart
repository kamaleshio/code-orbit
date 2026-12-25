import 'dart:async';

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/features/study_workspace/domain/syntax_highlighter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CodeViewer extends StatefulWidget {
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

  @override
  State<CodeViewer> createState() => _CodeViewerState();
}

class _CodeViewerState extends State<CodeViewer> {
  bool _copied = false;
  Timer? _copiedResetTimer;

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyToClipboard(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    unawaited(HapticFeedback.lightImpact());
    _copiedResetTimer?.cancel();
    if (!mounted) return;
    setState(() => _copied = true);
    _copiedResetTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
    if (context.mounted) {
      AppSnackbar.showSuccess(context, 'Copied code to clipboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.code.split('\n');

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
                    widget.title ?? widget.language ?? 'Source Code',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.darkTextSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (widget.onEdit != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    color: AppColors.darkTextSecondary,
                    tooltip: 'Edit Template',
                    visualDensity: VisualDensity.compact,
                    onPressed: widget.onEdit,
                  ),
                IconButton(
                  icon: AnimatedSwitcher(
                    duration: MotionPolicy.resolve(context)
                        .resolveDuration(AppMotion.fast),
                    child: Icon(
                      _copied ? Icons.check_rounded : Icons.copy_rounded,
                      key: ValueKey(_copied),
                      size: 16,
                      color: _copied
                          ? AppColors.success
                          : AppColors.darkTextSecondary,
                    ),
                  ),
                  color:
                      _copied ? AppColors.success : AppColors.darkTextSecondary,
                  tooltip: _copied ? 'Copied' : 'Copy Code',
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
                  SyntaxHighlighter.highlight(
                    widget.code,
                    language: widget.language,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
