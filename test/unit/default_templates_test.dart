import 'package:codeorbit/features/study_workspace/domain/default_templates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DefaultTemplatesRegistry Tests', () {
    test('contains canonical templates for core algorithmic patterns', () {
      const templates = DefaultTemplatesRegistry.templates;
      expect(templates, isNotEmpty);
      expect(templates.length, greaterThanOrEqualTo(8));

      final topics = templates.map((t) => t.topic).toSet();
      expect(topics, contains('Binary Search'));
      expect(topics, contains('Two Pointers'));
      expect(topics, contains('Graph'));
      expect(topics, contains('Tree'));
      expect(topics, contains('Dynamic Programming'));

      for (final t in templates) {
        expect(t.templateName, isNotEmpty);
        expect(t.language, isNotEmpty);
        expect(t.code.trim(), isNotEmpty);
      }
    });
  });
}
