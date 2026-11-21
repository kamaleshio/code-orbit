import 'package:codeorbit/features/study_workspace/domain/html_markdown_parser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProblemContentParser Unit Tests', () {
    test('parses empty string to fallback message', () {
      final widgets = ProblemContentParser.parse('');
      expect(widgets.length, 1);
      expect(widgets.first, isA<Text>());
    });

    test('parses preformatted code block into container', () {
      const html =
          '<p>Given an array of integers.</p><pre><code>Input: nums = [2,7,11,15], target = 9\nOutput: [0,1]</code></pre>';
      final widgets = ProblemContentParser.parse(html);

      expect(widgets.length, greaterThanOrEqualTo(2));
      final codeBlock = widgets.whereType<Container>();
      expect(codeBlock, isNotEmpty);
    });

    test('parses section headings like Constraints and Examples', () {
      const html =
          '<p>Example 1:</p><p>Constraints:</p><li>1 &lt;= nums.length &lt;= 10^4</li>';
      final widgets = ProblemContentParser.parse(html);

      expect(widgets, isNotEmpty);
      final paddingWidgets = widgets.whereType<Padding>().toList();
      expect(paddingWidgets, isNotEmpty);
    });
  });
}
