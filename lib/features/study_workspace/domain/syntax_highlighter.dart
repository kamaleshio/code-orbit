import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Lightweight, zero-dependency regex tokenizer and syntax highlighter
/// supporting C++, Java, JavaScript/TypeScript, Python, Lua, and Ruby.
class SyntaxHighlighter {
  const SyntaxHighlighter._();

  static const _keywords = {
    // Common
    'if', 'else', 'for', 'while', 'do', 'break', 'continue', 'return',
    'true', 'false', 'null', 'void', 'int', 'bool', 'class', 'struct',
    // Python
    'def', 'elif', 'in', 'is', 'not', 'and', 'or', 'None', 'True', 'False',
    'import', 'from', 'as', 'lambda', 'yield', 'with', 'pass', 'raise',
    'try', 'except', 'finally', 'self',
    // C++ / Java
    'public', 'private', 'protected', 'static', 'final', 'const', 'virtual',
    'auto', 'template', 'typename', 'vector', 'string', 'namespace', 'using',
    'override', 'new', 'delete', 'this', 'float', 'double', 'long', 'char',
    // JavaScript / TypeScript
    'function', 'let', 'var', 'async', 'await', 'export', 'default',
    'switch', 'case', 'typeof', 'instanceof', 'undefined',
    // Lua
    'local', 'then', 'end', 'repeat', 'until', 'nil',
    // Ruby
    'module', 'require', 'puts', 'elsif', 'unless',
  };

  /// Highlight source code and return a styled TextSpan.
  static TextSpan highlight(
    String code, {
    String? language,
    TextStyle? baseStyle,
  }) {
    final style = baseStyle ??
        AppTypography.codeNumber.copyWith(
          color: AppColors.darkTextPrimary,
          fontSize: 13,
          height: 1.5,
        );

    final spans = <TextSpan>[];
    final lines = code.split('\n');

    for (int lineIdx = 0; lineIdx < lines.length; lineIdx++) {
      final line = lines[lineIdx];
      spans.addAll(_tokenizeLine(line, style));

      if (lineIdx < lines.length - 1) {
        spans.add(const TextSpan(text: '\n'));
      }
    }

    return TextSpan(children: spans);
  }

  static List<TextSpan> _tokenizeLine(String line, TextStyle baseStyle) {
    final spans = <TextSpan>[];

    // Single-line comment checks
    final trimmed = line.trimLeft();
    if (trimmed.startsWith('//') ||
        trimmed.startsWith('#') ||
        trimmed.startsWith('--')) {
      final indent = line.substring(0, line.indexOf(trimmed));
      if (indent.isNotEmpty) {
        spans.add(TextSpan(text: indent, style: baseStyle));
      }
      spans.add(
        TextSpan(
          text: trimmed,
          style: baseStyle.copyWith(
            color: AppColors.darkTextTertiary,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
      return spans;
    }

    // Tokenize strings, numbers, words, symbols
    final tokenRegex = RegExp(
      r'("(?:\\.|[^"\\])*"|'
      r"'(?:\\.|[^'\\])*'|"
      r'`(?:\\.|[^`\\])*`|'
      r'\b\d+(?:\.\d+)?\b|'
      r'\b[a-zA-Z_]\w*\b|'
      r'[^\s\w]+|\s+)',
    );

    final matches = tokenRegex.allMatches(line);

    for (final match in matches) {
      final text = match.group(0)!;

      // 1. Strings
      if ((text.startsWith('"') && text.endsWith('"')) ||
          (text.startsWith("'") && text.endsWith("'")) ||
          (text.startsWith('`') && text.endsWith('`'))) {
        spans.add(
          TextSpan(
            text: text,
            style: baseStyle.copyWith(
              color: AppColors.success,
            ),
          ),
        );
      }
      // 2. Numbers
      else if (RegExp(r'^\d+(\.\d+)?$').hasMatch(text)) {
        spans.add(
          TextSpan(
            text: text,
            style: baseStyle.copyWith(
              color: AppColors.accent,
            ),
          ),
        );
      }
      // 3. Keywords
      else if (_keywords.contains(text)) {
        spans.add(
          TextSpan(
            text: text,
            style: baseStyle.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
      // 4. Default / symbols / whitespace
      else {
        spans.add(
          TextSpan(
            text: text,
            style: baseStyle,
          ),
        );
      }
    }

    if (spans.isEmpty && line.isNotEmpty) {
      spans.add(TextSpan(text: line, style: baseStyle));
    }

    return spans;
  }
}
