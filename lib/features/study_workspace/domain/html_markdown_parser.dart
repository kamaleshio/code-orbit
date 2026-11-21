import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/features/study_workspace/domain/syntax_highlighter.dart';
import 'package:flutter/material.dart';

/// Lightweight HTML/Markdown parser that translates LeetCode and Codeforces
/// problem descriptions into styled Flutter widgets with zero external dependencies.
class ProblemContentParser {
  const ProblemContentParser._();

  /// Converts raw HTML or Markdown content into a list of Flutter widgets.
  static List<Widget> parse(String content) {
    if (content.trim().isEmpty) {
      return [
        Text(
          'No problem statement available.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.darkTextSecondary,
          ),
        ),
      ];
    }

    final widgets = <Widget>[];

    // Normalize entity decodes
    var clean = content
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('\r\n', '\n');

    // Split into pre/code blocks and regular text
    final blockRegex = RegExp(r'<pre>([\s\S]*?)<\/pre>|```([\s\S]*?)```');
    int lastEnd = 0;

    for (final match in blockRegex.allMatches(clean)) {
      if (match.start > lastEnd) {
        final textChunk = clean.substring(lastEnd, match.start);
        _parseTextBlocks(textChunk, widgets);
      }

      final rawCode = match.group(1) ?? match.group(2) ?? '';
      widgets.add(_buildCodeBlock(rawCode.trim()));
      lastEnd = match.end;
    }

    if (lastEnd < clean.length) {
      final textChunk = clean.substring(lastEnd);
      _parseTextBlocks(textChunk, widgets);
    }

    return widgets;
  }

  static void _parseTextBlocks(String chunk, List<Widget> outWidgets) {
    // Strip major HTML wrapper tags but preserve line breaks
    var text = chunk
        .replaceAll(RegExp('</?(p|div|ul|ol|section|article)[^>]*>'), '\n')
        .replaceAll(RegExp(r'<br\s*/?>'), '\n');

    final lines = text.split('\n');

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      // Section headings (e.g. "Example 1:", "Constraints:", "Follow-up:")
      if (line.startsWith('Example') ||
          line.startsWith('<strong>Example') ||
          line.startsWith('Constraints') ||
          line.startsWith('<strong>Constraints') ||
          line.startsWith('Follow up') ||
          line.startsWith('Note:')) {
        final cleanHeading = _stripHtml(line);
        outWidgets.add(
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.md16,
              bottom: AppSpacing.xs4,
            ),
            child: Text(
              cleanHeading,
              style: AppTypography.headingSmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }
      // List item
      else if (line.startsWith('<li>') ||
          line.startsWith('- ') ||
          line.startsWith('* ')) {
        final itemContent =
            _stripHtml(line.replaceFirst(RegExp(r'^(<li>|- |\* )'), ''));
        outWidgets.add(
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.md12,
              bottom: AppSpacing.xs4,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: RichText(
                    text: _parseInlineHtml(itemContent),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      // Regular paragraph
      else {
        outWidgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm8),
            child: RichText(
              text: _parseInlineHtml(line),
            ),
          ),
        );
      }
    }
  }

  static TextSpan _parseInlineHtml(String text) {
    final spans = <InlineSpan>[];
    final inlineRegex = RegExp(
        r'<strong>([\s\S]*?)<\/strong>|<b>([\s\S]*?)<\/b>|<em>([\s\S]*?)<\/em>|<i>([\s\S]*?)<\/i>|<code>([\s\S]*?)<\/code>|`([^`]+)`');

    int lastEnd = 0;

    for (final match in inlineRegex.allMatches(text)) {
      if (match.start > lastEnd) {
        final plain = _stripHtml(text.substring(lastEnd, match.start));
        if (plain.isNotEmpty) {
          spans.add(
            TextSpan(
              text: plain,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.darkTextPrimary,
                height: 1.5,
              ),
            ),
          );
        }
      }

      // Strong / Bold
      final strongText = match.group(1) ?? match.group(2);
      if (strongText != null) {
        spans.add(
          TextSpan(
            text: _stripHtml(strongText),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.bold,
              height: 1.5,
            ),
          ),
        );
      }

      // Italic / Em
      final emText = match.group(3) ?? match.group(4);
      if (emText != null) {
        spans.add(
          TextSpan(
            text: _stripHtml(emText),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.darkTextSecondary,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
        );
      }

      // Inline code
      final codeText = match.group(5) ?? match.group(6);
      if (codeText != null) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: AppColors.darkSurfaceHigh,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: Text(
                _stripHtml(codeText),
                style: AppTypography.codeNumber.copyWith(
                  color: AppColors.accent,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      }

      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      final plain = _stripHtml(text.substring(lastEnd));
      if (plain.isNotEmpty) {
        spans.add(
          TextSpan(
            text: plain,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.darkTextPrimary,
              height: 1.5,
            ),
          ),
        );
      }
    }

    return TextSpan(children: spans);
  }

  static Widget _buildCodeBlock(String code) {
    final clean = _stripHtml(code);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm8),
      padding: const EdgeInsets.all(AppSpacing.md12),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceHigh,
        borderRadius: AppRadii.mdBorder,
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: SelectableText.rich(
        SyntaxHighlighter.highlight(clean),
      ),
    );
  }

  static String _stripHtml(String input) {
    return input.replaceAll(RegExp('<[^>]*>'), '');
  }
}
