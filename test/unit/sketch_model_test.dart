import 'dart:ui';
import 'package:codeorbit/features/study_workspace/domain/sketch_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SketchCanvasModel Unit Tests', () {
    test('addStroke updates stroke list and generates valid SVG', () {
      final model = SketchCanvasModel();
      expect(model.strokes, isEmpty);
      expect(model.canUndo, isFalse);

      final stroke = SketchStroke(
        color: const Color(0xFFFF5722),
        strokeWidth: 4.0,
        points: const [
          SketchPoint(dx: 10.0, dy: 20.0),
          SketchPoint(dx: 30.0, dy: 40.0),
        ],
      );

      model.addStroke(stroke);
      expect(model.strokes.length, 1);
      expect(model.canUndo, isTrue);

      final svg = model.toSvg(width: 800, height: 600);
      expect(svg, contains('<svg xmlns="http://www.w3.org/2000/svg"'));
      expect(svg, contains('viewBox="0 0 800 600"'));
      expect(svg, contains('<path d="M 10.0 20.0 L 30.0 40.0"'));
      expect(svg, contains('stroke-width="4.0"'));
    });

    test('undo and redo maintain history state accurately', () {
      final model = SketchCanvasModel();

      final s1 = SketchStroke(
        color: const Color(0xFFFFFFFF),
        points: const [SketchPoint(dx: 1, dy: 1), SketchPoint(dx: 2, dy: 2)],
      );
      final s2 = SketchStroke(
        color: const Color(0xFFFF0000),
        points: const [SketchPoint(dx: 3, dy: 3), SketchPoint(dx: 4, dy: 4)],
      );

      model.addStroke(s1);
      model.addStroke(s2);
      expect(model.strokes.length, 2);

      model.undo();
      expect(model.strokes.length, 1);
      expect(model.canRedo, isTrue);

      model.redo();
      expect(model.strokes.length, 2);

      model.clear();
      expect(model.strokes, isEmpty);

      model.undo();
      expect(model.strokes.length, 2);
    });

    test(
        'toJsonString and fromJsonString serialize roundtrip without data loss',
        () {
      final model = SketchCanvasModel();
      model.addStroke(
        SketchStroke(
          color: const Color(0xFF00FF00),
          strokeWidth: 5.5,
          points: const [
            SketchPoint(dx: 100.5, dy: 200.75),
            SketchPoint(dx: 300.25, dy: 400.1),
          ],
        ),
      );

      final jsonStr = model.toJsonString();
      final restored = SketchCanvasModel.fromJsonString(jsonStr);

      expect(restored.strokes.length, 1);
      final s = restored.strokes.first;
      expect(s.strokeWidth, 5.5);
      expect(s.points.length, 2);
      expect(s.points.first.dx, 100.5);
      expect(s.points.first.dy, 200.75);
    });
  });
}
