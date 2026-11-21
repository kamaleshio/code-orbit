import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/features/study_workspace/domain/syntax_highlighter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SyntaxHighlighter Unit Tests', () {
    test('highlights keywords with primary color', () {
      const code =
          'def binary_search(arr, target):\n    if target in arr:\n        return True';
      final span = SyntaxHighlighter.highlight(code, language: 'Python3');

      expect(span, isA<TextSpan>());
      final children = span.children!;
      expect(children, isNotEmpty);

      // Check that 'def' has primary color and bold
      final defSpan = children.firstWhere(
        (s) => s is TextSpan && s.text == 'def',
      ) as TextSpan;
      expect(defSpan.style?.color, AppColors.primary);
      expect(defSpan.style?.fontWeight, FontWeight.bold);
    });

    test('highlights string literals with success color', () {
      const code = 'const msg = "Hello, Orbit!";';
      final span = SyntaxHighlighter.highlight(code, language: 'JavaScript');
      final children = span.children!;

      final strSpan = children.firstWhere(
        (s) => s is TextSpan && s.text == '"Hello, Orbit!"',
      ) as TextSpan;
      expect(strSpan.style?.color, AppColors.success);
    });

    test('highlights single-line comments with italic tertiary text', () {
      const code = '// This is a C++ comment\nint x = 42;';
      final span = SyntaxHighlighter.highlight(code, language: 'C++');
      final children = span.children!;

      final commentSpan = children.firstWhere(
        (s) => s is TextSpan && (s.text?.contains('//') ?? false),
      ) as TextSpan;
      expect(commentSpan.style?.fontStyle, FontStyle.italic);
      expect(commentSpan.style?.color, AppColors.darkTextTertiary);
    });
  });
}
