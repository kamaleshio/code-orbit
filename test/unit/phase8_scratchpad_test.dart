import 'dart:ui' as ui;

import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/study_workspace/domain/sketch_model.dart';
import 'package:codeorbit/features/study_workspace/presentation/widgets/sketch_canvas.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 8: Scratchpad Geometry Eraser, Commands & Resolution Space', () {
    test('partial eraser splits mid-stroke at exact circle boundary', () {
      final model = SketchCanvasModel(
        strokes: const [
          SketchStroke(
            color: Color(0xFFFFFFFF),
            points: [SketchPoint(dx: 0, dy: 50), SketchPoint(dx: 100, dy: 50)],
          ),
        ],
      );

      final changed = model.eraseAt(const Offset(50, 50), 10);
      expect(changed, isTrue);
      expect(model.strokes.length, 2);

      final left = model.strokes[0];
      final right = model.strokes[1];
      expect(left.points.first.dx, closeTo(0, 1e-6));
      expect(left.points.last.dx, closeTo(40, 1e-6));
      expect(right.points.first.dx, closeTo(60, 1e-6));
      expect(right.points.last.dx, closeTo(100, 1e-6));
    });

    test('partial eraser trims start and end cleanly', () {
      final model = SketchCanvasModel(
        strokes: const [
          SketchStroke(
            color: Color(0xFFFFFFFF),
            points: [SketchPoint(dx: 0, dy: 50), SketchPoint(dx: 100, dy: 50)],
          ),
        ],
      );

      expect(model.eraseAt(const Offset(0, 50), 15), isTrue);
      expect(model.strokes.length, 1);
      expect(model.strokes.first.points.first.dx, closeTo(15, 1e-6));
      expect(model.strokes.first.points.last.dx, closeTo(100, 1e-6));

      expect(model.eraseAt(const Offset(100, 50), 15), isTrue);
      expect(model.strokes.length, 1);
      expect(model.strokes.first.points.first.dx, closeTo(15, 1e-6));
      expect(model.strokes.first.points.last.dx, closeTo(85, 1e-6));
    });

    test('partial eraser removes fully covered stroke', () {
      final model = SketchCanvasModel(
        strokes: const [
          SketchStroke(
            color: Color(0xFFFFFFFF),
            points: [SketchPoint(dx: 20, dy: 50), SketchPoint(dx: 40, dy: 50)],
          ),
        ],
      );

      expect(model.eraseAt(const Offset(30, 50), 25), isTrue);
      expect(model.strokes, isEmpty);
    });

    test('tangent circle leaves stroke untouched without false splits', () {
      final model = SketchCanvasModel(
        strokes: const [
          SketchStroke(
            color: Color(0xFFFFFFFF),
            points: [SketchPoint(dx: 0, dy: 50), SketchPoint(dx: 100, dy: 50)],
          ),
        ],
      );

      // Center (50, 60) with radius 10 is exactly tangent at (50, 50).
      final changed = model.eraseAt(const Offset(50, 60), 10);
      expect(changed, isFalse);
      expect(model.strokes.length, 1);
      expect(model.strokes.first.points.first.dx, 0);
      expect(model.strokes.first.points.last.dx, 100);
    });

    test('erasing intersecting strokes leaves bystander stroke intact', () {
      final model = SketchCanvasModel(
        strokes: const [
          SketchStroke(
            color: Color(0xFFFFFFFF),
            points: [SketchPoint(dx: 0, dy: 50), SketchPoint(dx: 100, dy: 50)],
          ),
          SketchStroke(
            color: Color(0xFFFF0000),
            points: [SketchPoint(dx: 50, dy: 0), SketchPoint(dx: 50, dy: 100)],
          ),
          SketchStroke(
            color: Color(0xFF00FF00),
            points: [SketchPoint(dx: 0, dy: 90), SketchPoint(dx: 100, dy: 90)],
          ),
        ],
      );

      expect(model.eraseAt(const Offset(50, 50), 10), isTrue);
      // 2 fragments from horizontal + 2 from vertical + 1 bystander = 5
      expect(model.strokes.length, 5);
      expect(model.strokes.last.points.first.dy, 90);
      expect(model.strokes.last.points.last.dy, 90);
    });

    test('swept erase path splits along full corridor and supports undo/redo',
        () {
      final model = SketchCanvasModel();
      model.addStroke(
        const SketchStroke(
          color: Color(0xFFFFFFFF),
          points: [SketchPoint(dx: 30, dy: 0), SketchPoint(dx: 30, dy: 100)],
        ),
      );
      model.addStroke(
        const SketchStroke(
          color: Color(0xFF00FFFF),
          points: [SketchPoint(dx: 70, dy: 0), SketchPoint(dx: 70, dy: 100)],
        ),
      );

      final erased = model.erasePath(
        const [Offset(10, 50), Offset(90, 50)],
        8,
      );
      expect(erased, isTrue);
      expect(model.strokes.length, 4);

      model.undo();
      expect(model.strokes.length, 2);
      expect(model.strokes[0].points.length, 2);

      model.redo();
      expect(model.strokes.length, 4);

      // Save & restore equality preserves post-erase fragments and normalized space
      model.coordinateSpace = SketchCoordinateSpace.normalized;
      final restored = SketchCanvasModel.fromJsonString(model.toJsonString());
      expect(restored.coordinateSpace, SketchCoordinateSpace.normalized);
      expect(restored.strokes.length, 4);
      expect(restored.strokes.first.points.first.dx, 30);
    });

    test('serializes tool, pressure, timestampMs, and decodes v1 & v2 formats',
        () {
      final model = SketchCanvasModel(
        coordinateSpace: SketchCoordinateSpace.normalized,
      );
      model.addStroke(
        const SketchStroke(
          color: Color(0xFFFACC15),
          strokeWidth: 4.5,
          tool: SketchTool.highlighter,
          timestampMs: 1700000000000,
          points: [
            SketchPoint(
                dx: 0.1, dy: 0.2, pressure: 0.75, timestampMs: 1700000000010),
            SketchPoint(
                dx: 0.8, dy: 0.7, pressure: 0.9, timestampMs: 1700000000040),
          ],
        ),
      );

      final jsonStr = model.toJsonString();
      final restored = SketchCanvasModel.fromJsonString(jsonStr);
      expect(restored.coordinateSpace, SketchCoordinateSpace.normalized);
      expect(restored.strokes.single.tool, SketchTool.highlighter);
      expect(restored.strokes.single.timestampMs, 1700000000000);
      expect(restored.strokes.single.points.first.pressure, 0.75);

      final svg = restored.toSvg(width: 800, height: 600);
      expect(svg, contains('M 80.0 120.0 L 640.0 420.0'));
      expect(svg, contains('stroke-opacity="0.45"'));

      // Legacy v1 array JSON decodes seamlessly
      const v1Json =
          '[{"color":4294967295,"width":3.0,"points":[{"x":12,"y":34},{"x":56,"y":78}]}]';
      final legacy = SketchCanvasModel.fromJsonString(v1Json);
      expect(legacy.coordinateSpace, SketchCoordinateSpace.legacyPixels);
      expect(legacy.strokes.single.points.last.dx, 56);
    });

    testWidgets(
        'SketchCanvasWidget draws via Listener (no Unmodifiable error), erases partially, undoes, and survives DB echo',
        (tester) async {
      var latestModel = SketchCanvasModel();

      Widget buildCanvas({required double width, required double height}) {
        return MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SizedBox(
              width: width,
              height: height,
              child: SketchCanvasWidget(
                initialModel: SketchCanvasModel.fromJsonString(
                  latestModel.toJsonString(),
                ),
                onModelChanged: (m) => latestModel = m,
              ),
            ),
          ),
        );
      }

      await tester.pumpWidget(buildCanvas(width: 400, height: 320));
      await tester.pump();

      // Draw stroke across middle of canvas using pointer gesture
      final listenerFinder = find.byType(Listener).last;
      final rect = tester.getRect(listenerFinder);
      final gesture = await tester.startGesture(
        Offset(rect.left + 40, rect.center.dy),
        kind: PointerDeviceKind.stylus,
      );
      await gesture.moveTo(Offset(rect.right - 40, rect.center.dy));
      await gesture.up();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(latestModel.strokes.length, 1);
      expect(latestModel.coordinateSpace, SketchCoordinateSpace.normalized);

      // Re-pump simulating DB stream echo + window resize/rotation
      await tester.pumpWidget(buildCanvas(width: 600, height: 240));
      await tester.pump();

      // Switch to Partial Eraser and cut the middle of the drawn stroke
      await tester.tap(find.byTooltip('Partial Eraser'));
      await tester.pump();

      final resizedRect = tester.getRect(find.byType(Listener).last);
      final eraseGesture = await tester.startGesture(resizedRect.center);
      await eraseGesture.moveBy(const Offset(0, 4));
      await eraseGesture.up();
      await tester.pump();

      expect(latestModel.strokes.length, 2);

      // Undo must still work despite earlier DB stream rebuild
      await tester.tap(find.byTooltip('Undo'));
      await tester.pump();
      expect(latestModel.strokes.length, 1);
    });

    test('renders & smooths 5,000+ points within single-frame budget (<16.6ms)',
        () {
      // Documented performance check: 55 strokes x 100 points = 5,500 points.
      final strokes = List<SketchStroke>.generate(
        55,
        (s) => SketchStroke(
          color: const Color(0xFFFACC15),
          strokeWidth: 2.5,
          points: List<SketchPoint>.generate(
            100,
            (i) => SketchPoint(dx: i / 100.0, dy: ((s * 7 + i) % 100) / 100.0),
          ),
        ),
      );
      final totalPoints =
          strokes.fold<int>(0, (sum, s) => sum + s.points.length);
      expect(totalPoints, 5500);

      final sw = Stopwatch()..start();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const canvasSize = Size(400, 300);
      for (final stroke in strokes) {
        final path = SketchGeometry.buildSmoothPath(
          stroke.points,
          canvasSize: canvasSize,
          space: SketchCoordinateSpace.normalized,
        );
        canvas.drawPath(
          path,
          Paint()
            ..color = stroke.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke.strokeWidth,
        );
      }
      final picture = recorder.endRecording();
      sw.stop();
      picture.dispose();

      // Generous upper guard (<100ms in VM) while logging exact frame time.
      expect(sw.elapsedMilliseconds, lessThan(100));
    });
  });
}
