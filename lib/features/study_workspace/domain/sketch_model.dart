import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

int _colorToArgb(Color c) {
  final a = (c.a * 255.0).round();
  final r = (c.r * 255.0).round();
  final g = (c.g * 255.0).round();
  final b = (c.b * 255.0).round();
  return (a << 24) | (r << 16) | (g << 8) | b;
}

/// Active drawing / erasing tool in the scratchpad.
enum SketchTool {
  pen,
  highlighter,
  eraser;

  static SketchTool fromName(String? raw) {
    for (final t in values) {
      if (t.name == raw) return t;
    }
    return SketchTool.pen;
  }
}

/// Coordinate space of stored stroke points:
/// - [legacyPixels]: raw v1 JSON arrays holding arbitrary test/pixel coordinates.
/// - [normalized]: resolution-independent `[0.0..1.0]` normalized canvas space.
enum SketchCoordinateSpace {
  legacyPixels,
  normalized;

  static SketchCoordinateSpace fromName(String? raw) {
    for (final s in values) {
      if (s.name == raw) return s;
    }
    return SketchCoordinateSpace.legacyPixels;
  }
}

/// A single continuous point in a drawing stroke with optional stylus pressure
/// and capture timestamp.
class SketchPoint {
  const SketchPoint({
    required this.dx,
    required this.dy,
    this.pressure,
    this.timestampMs,
  });

  factory SketchPoint.fromJson(Map<String, dynamic> json) {
    return SketchPoint(
      dx: (json['x'] as num).toDouble(),
      dy: (json['y'] as num).toDouble(),
      pressure: (json['p'] as num?)?.toDouble(),
      timestampMs: (json['t'] as num?)?.toInt(),
    );
  }

  factory SketchPoint.lerp(SketchPoint a, SketchPoint b, double t) {
    final pa = a.pressure;
    final pb = b.pressure;
    final p = (pa != null && pb != null) ? pa + (pb - pa) * t : (pa ?? pb);
    final ta = a.timestampMs;
    final tb = b.timestampMs;
    final ts =
        (ta != null && tb != null) ? (ta + (tb - ta) * t).round() : (ta ?? tb);
    return SketchPoint(
      dx: a.dx + (b.dx - a.dx) * t,
      dy: a.dy + (b.dy - a.dy) * t,
      pressure: p,
      timestampMs: ts,
    );
  }

  final double dx;
  final double dy;
  final double? pressure;
  final int? timestampMs;

  Map<String, dynamic> toJson() => {
        'x': dx,
        'y': dy,
        if (pressure != null) 'p': pressure,
        if (timestampMs != null) 't': timestampMs,
      };

  Offset toOffset() => Offset(dx, dy);

  Offset toCanvasOffset(Size? canvasSize, SketchCoordinateSpace space) {
    if (space == SketchCoordinateSpace.normalized && canvasSize != null) {
      return Offset(dx * canvasSize.width, dy * canvasSize.height);
    }
    return Offset(dx, dy);
  }
}

/// A continuous drawing stroke with color, width, tool, and timestamp.
class SketchStroke {
  const SketchStroke({
    required this.points,
    required this.color,
    this.strokeWidth = 3.0,
    this.tool = SketchTool.pen,
    this.timestampMs,
  });

  factory SketchStroke.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'] as List<dynamic>? ?? [];
    return SketchStroke(
      color: Color((json['color'] as num?)?.toInt() ?? 0xFFFFFFFF),
      strokeWidth: (json['width'] as num?)?.toDouble() ?? 3.0,
      tool: SketchTool.fromName(json['tool'] as String?),
      timestampMs: (json['timestampMs'] as num?)?.toInt(),
      points: rawPoints
          .map((p) => SketchPoint.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<SketchPoint> points;
  final Color color;
  final double strokeWidth;
  final SketchTool tool;
  final int? timestampMs;

  Map<String, dynamic> toJson() => {
        'color': _colorToArgb(color),
        'width': strokeWidth,
        if (tool != SketchTool.pen) 'tool': tool.name,
        if (timestampMs != null) 'timestampMs': timestampMs,
        'points': points.map((p) => p.toJson()).toList(),
      };

  SketchStroke copyWith({
    List<SketchPoint>? points,
    Color? color,
    double? strokeWidth,
    SketchTool? tool,
    int? timestampMs,
  }) {
    return SketchStroke(
      points: points ?? this.points,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      tool: tool ?? this.tool,
      timestampMs: timestampMs ?? this.timestampMs,
    );
  }
}

/// Command entry on the undo/redo stack storing immutable stroke snapshots.
sealed class SketchCommand {
  const SketchCommand({
    required this.beforeStrokes,
    required this.afterStrokes,
  });

  final List<SketchStroke> beforeStrokes;
  final List<SketchStroke> afterStrokes;
}

class AddStrokeCommand extends SketchCommand {
  const AddStrokeCommand({
    required super.beforeStrokes,
    required super.afterStrokes,
  });
}

class EraseCommand extends SketchCommand {
  const EraseCommand({
    required super.beforeStrokes,
    required super.afterStrokes,
  });
}

class ClearCanvasCommand extends SketchCommand {
  const ClearCanvasCommand({
    required super.beforeStrokes,
    required super.afterStrokes,
  });
}

/// Smoothing, decimation, and geometry helpers for strokes.
class SketchGeometry {
  const SketchGeometry._();

  /// Decimates closely-spaced sample points while preserving start and end points.
  static List<SketchPoint> decimate(
    List<SketchPoint> points, {
    double minDistance = 0.002,
  }) {
    if (points.length <= 2) return List<SketchPoint>.from(points);
    final result = <SketchPoint>[points.first];
    var lastKept = points.first;
    final minDistSq = minDistance * minDistance;
    for (var i = 1; i < points.length - 1; i++) {
      final p = points[i];
      final dx = p.dx - lastKept.dx;
      final dy = p.dy - lastKept.dy;
      if (dx * dx + dy * dy >= minDistSq) {
        result.add(p);
        lastKept = p;
      }
    }
    result.add(points.last);
    return result;
  }

  /// Builds a smooth [Path] using quadratic midpoint interpolation.
  static Path buildSmoothPath(
    List<SketchPoint> points, {
    Size? canvasSize,
    SketchCoordinateSpace space = SketchCoordinateSpace.legacyPixels,
  }) {
    final path = Path();
    if (points.isEmpty) return path;

    final pts = [
      for (final p in points) p.toCanvasOffset(canvasSize, space),
    ];

    path.moveTo(pts.first.dx, pts.first.dy);
    if (pts.length == 2) {
      path.lineTo(pts[1].dx, pts[1].dy);
      return path;
    }

    for (var i = 1; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);
    return path;
  }
}

/// Geometry-based partial eraser computing exact circle-segment intersections.
class SketchEraser {
  const SketchEraser._();

  /// Erases only the geometric segments intersecting a circular brush centered at
  /// [center] with radius [radius], splitting affected strokes at circle boundaries
  /// and leaving unaffected strokes untouched.
  ///
  /// When [space] is [SketchCoordinateSpace.normalized] and [canvasSize] is
  /// supplied, intersection geometry runs in pixel space and splits are mapped
  /// back into normalized `[0..1]` space so the eraser forms a true circle.
  static List<SketchStroke> eraseCircle({
    required List<SketchStroke> strokes,
    required Offset center,
    required double radius,
    Size? canvasSize,
    SketchCoordinateSpace space = SketchCoordinateSpace.legacyPixels,
  }) {
    if (radius <= 0 || strokes.isEmpty) return List<SketchStroke>.from(strokes);
    final useNorm = space == SketchCoordinateSpace.normalized &&
        canvasSize != null &&
        canvasSize.width > 0 &&
        canvasSize.height > 0;
    final geomCenter = useNorm
        ? Offset(center.dx * canvasSize.width, center.dy * canvasSize.height)
        : center;

    final out = <SketchStroke>[];
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      if (stroke.points.length == 1) {
        final p = stroke.points.first;
        final gp = useNorm ? p.toCanvasOffset(canvasSize, space) : p.toOffset();
        if ((gp - geomCenter).distance >= radius) {
          out.add(stroke);
        }
        continue;
      }

      final segments = _splitStrokeByCircle(
        stroke: stroke,
        center: geomCenter,
        radius: radius,
        canvasSize: useNorm ? canvasSize : null,
        space: space,
      );
      out.addAll(segments);
    }
    return out;
  }

  /// Sweeps a circular eraser along consecutive [centers], splitting any
  /// intersecting stroke segments along the swept corridor.
  static List<SketchStroke> eraseSweptPath({
    required List<SketchStroke> strokes,
    required List<Offset> centers,
    required double radius,
    Size? canvasSize,
    SketchCoordinateSpace space = SketchCoordinateSpace.legacyPixels,
  }) {
    if (centers.isEmpty || radius <= 0 || strokes.isEmpty) {
      return List<SketchStroke>.from(strokes);
    }

    var current = List<SketchStroke>.from(strokes);
    if (centers.length == 1) {
      return eraseCircle(
        strokes: current,
        center: centers.first,
        radius: radius,
        canvasSize: canvasSize,
        space: space,
      );
    }

    final useNorm = space == SketchCoordinateSpace.normalized &&
        canvasSize != null &&
        canvasSize.width > 0 &&
        canvasSize.height > 0;

    for (var i = 0; i < centers.length - 1; i++) {
      final a = centers[i];
      final b = centers[i + 1];
      final pa = useNorm
          ? Offset(a.dx * canvasSize.width, a.dy * canvasSize.height)
          : a;
      final pb = useNorm
          ? Offset(b.dx * canvasSize.width, b.dy * canvasSize.height)
          : b;
      final dist = (pb - pa).distance;
      final stepLen = math.max(radius * 0.35, 1e-3);
      final steps = math.max(1, (dist / stepLen).ceil());

      for (var s = 0; s <= steps; s++) {
        final t = s / steps;
        final sample = Offset.lerp(a, b, t)!;
        current = eraseCircle(
          strokes: current,
          center: sample,
          radius: radius,
          canvasSize: canvasSize,
          space: space,
        );
        if (current.isEmpty) return current;
      }
    }
    return current;
  }

  static List<SketchStroke> _splitStrokeByCircle({
    required SketchStroke stroke,
    required Offset center,
    required double radius,
    required Size? canvasSize,
    required SketchCoordinateSpace space,
  }) {
    final pts = stroke.points;
    final fragments = <List<SketchPoint>>[];
    var active = <SketchPoint>[];
    final rSq = radius * radius;
    const eps = 1e-7;

    void commitActive() {
      if (active.length >= 2) {
        // Drop microscopic boundary slivers left right at the circle edge.
        var totalLen = 0.0;
        for (var k = 0; k < active.length - 1; k++) {
          final p0 = canvasSize != null
              ? active[k].toCanvasOffset(canvasSize, space)
              : active[k].toOffset();
          final p1 = canvasSize != null
              ? active[k + 1].toCanvasOffset(canvasSize, space)
              : active[k + 1].toOffset();
          totalLen += (p1 - p0).distance;
        }
        if (totalLen > 1e-3) {
          fragments.add(active);
        }
      }
      active = <SketchPoint>[];
    }

    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final g0 = canvasSize != null
          ? p0.toCanvasOffset(canvasSize, space)
          : p0.toOffset();
      final g1 = canvasSize != null
          ? p1.toCanvasOffset(canvasSize, space)
          : p1.toOffset();

      final d = g1 - g0;
      final f = g0 - center;
      final a = d.dx * d.dx + d.dy * d.dy;

      if (a < 1e-12) {
        final distSq = f.dx * f.dx + f.dy * f.dy;
        if (distSq >= rSq) {
          if (active.isEmpty) active.add(p0);
        } else {
          commitActive();
        }
        continue;
      }

      final b = 2.0 * (f.dx * d.dx + f.dy * d.dy);
      final c = f.dx * f.dx + f.dy * f.dy - rSq;
      final disc = b * b - 4.0 * a * c;

      // Tangent (disc == 0) or miss (disc < 0): leave segment untouched!
      if (disc <= eps * a) {
        if (active.isEmpty) active.add(p0);
        active.add(p1);
        continue;
      }

      final sqrtDisc = math.sqrt(disc);
      final t1 = (-b - sqrtDisc) / (2.0 * a);
      final t2 = (-b + sqrtDisc) / (2.0 * a);

      // Completely outside [0, 1] -> keep whole segment
      if (t2 <= eps || t1 >= 1.0 - eps) {
        if (active.isEmpty) active.add(p0);
        active.add(p1);
        continue;
      }

      // Completely covered inside circle -> drop segment cleanly
      if (t1 <= eps && t2 >= 1.0 - eps) {
        commitActive();
        continue;
      }

      if (t1 > eps && t2 < 1.0 - eps) {
        // Circle cuts strictly inside segment A -> B: split into 2 fragments
        final enterPt = SketchPoint.lerp(p0, p1, t1);
        final exitPt = SketchPoint.lerp(p0, p1, t2);
        if (active.isEmpty) active.add(p0);
        active.add(enterPt);
        commitActive();
        active = <SketchPoint>[exitPt, p1];
      } else if (t1 <= eps) {
        // A is inside circle, exits at t2 before B
        commitActive();
        final exitPt = SketchPoint.lerp(p0, p1, t2);
        active = <SketchPoint>[exitPt, p1];
      } else {
        // A is outside circle, enters at t1 before B
        final enterPt = SketchPoint.lerp(p0, p1, t1);
        if (active.isEmpty) active.add(p0);
        active.add(enterPt);
        commitActive();
      }
    }
    commitActive();

    return [
      for (final frag in fragments) stroke.copyWith(points: frag),
    ];
  }
}

/// Manages multi-stroke sketch data, command-based undo/redo history, partial
/// geometry erasing, serialization, and SVG conversion.
class SketchCanvasModel {
  SketchCanvasModel({
    List<SketchStroke>? strokes,
    this.coordinateSpace = SketchCoordinateSpace.legacyPixels,
  }) : _strokes = List.from(strokes ?? const []);

  /// Deserializes strokes from JSON stored in SQLite (v1 list or v2 envelope).
  factory SketchCanvasModel.fromJsonString(String? jsonString) {
    if (jsonString == null || jsonString.trim().isEmpty) {
      return SketchCanvasModel();
    }
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is List<dynamic>) {
        final strokes = decoded
            .map((item) => SketchStroke.fromJson(item as Map<String, dynamic>))
            .toList();
        return SketchCanvasModel(
          strokes: strokes,
          coordinateSpace: SketchCoordinateSpace.legacyPixels,
        );
      }
      if (decoded is Map<String, dynamic>) {
        final space =
            SketchCoordinateSpace.fromName(decoded['space'] as String?);
        final rawStrokes = decoded['strokes'] as List<dynamic>? ?? const [];
        final strokes = rawStrokes
            .map((item) => SketchStroke.fromJson(item as Map<String, dynamic>))
            .toList();
        return SketchCanvasModel(
          strokes: strokes,
          coordinateSpace: space,
        );
      }
      return SketchCanvasModel();
    } catch (_) {
      return SketchCanvasModel();
    }
  }

  SketchCoordinateSpace coordinateSpace;
  final List<SketchStroke> _strokes;
  final List<SketchCommand> _undoStack = [];
  final List<SketchCommand> _redoStack = [];
  int _revision = 0;

  List<SketchStroke> get strokes => List.unmodifiable(_strokes);
  int get revision => _revision;

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  void addStroke(SketchStroke stroke) {
    final before = List<SketchStroke>.from(_strokes);
    _strokes.add(stroke);
    final after = List<SketchStroke>.from(_strokes);
    _pushCommand(
      AddStrokeCommand(beforeStrokes: before, afterStrokes: after),
    );
  }

  /// Partially erases strokes intersecting [center] with [radius] as a single
  /// undoable [EraseCommand]. Returns true if any stroke changed.
  bool eraseAt(
    Offset center,
    double radius, {
    Size? canvasSize,
  }) {
    return erasePath([center], radius, canvasSize: canvasSize);
  }

  /// Partially erases strokes intersecting the swept [centers] path with
  /// [radius] as a single atomic [EraseCommand].
  bool erasePath(
    List<Offset> centers,
    double radius, {
    Size? canvasSize,
  }) {
    final before = List<SketchStroke>.from(_strokes);
    final after = SketchEraser.eraseSweptPath(
      strokes: before,
      centers: centers,
      radius: radius,
      canvasSize: canvasSize,
      space: coordinateSpace,
    );
    if (_strokesEqual(before, after)) return false;
    _strokes
      ..clear()
      ..addAll(after);
    _pushCommand(EraseCommand(beforeStrokes: before, afterStrokes: after));
    return true;
  }

  /// Commits a pre-computed before/after partial erase gesture as one command.
  bool commitEraseSnapshot({
    required List<SketchStroke> beforeStrokes,
    required List<SketchStroke> afterStrokes,
  }) {
    if (_strokesEqual(beforeStrokes, afterStrokes)) return false;
    _strokes
      ..clear()
      ..addAll(afterStrokes);
    _pushCommand(
      EraseCommand(
        beforeStrokes: List<SketchStroke>.from(beforeStrokes),
        afterStrokes: List<SketchStroke>.from(afterStrokes),
      ),
    );
    return true;
  }

  void undo() {
    if (!canUndo) return;
    final cmd = _undoStack.removeLast();
    _redoStack.add(cmd);
    _strokes
      ..clear()
      ..addAll(cmd.beforeStrokes);
    _revision++;
  }

  void redo() {
    if (!canRedo) return;
    final cmd = _redoStack.removeLast();
    _undoStack.add(cmd);
    _strokes
      ..clear()
      ..addAll(cmd.afterStrokes);
    _revision++;
  }

  void clear() {
    if (_strokes.isEmpty) return;
    final before = List<SketchStroke>.from(_strokes);
    _strokes.clear();
    _pushCommand(
      ClearCanvasCommand(beforeStrokes: before, afterStrokes: const []),
    );
  }

  void _pushCommand(SketchCommand command) {
    _undoStack.add(command);
    if (_undoStack.length > 60) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
    _revision++;
  }

  bool _strokesEqual(List<SketchStroke> a, List<SketchStroke> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].points.length != b[i].points.length ||
          a[i].color != b[i].color ||
          a[i].strokeWidth != b[i].strokeWidth ||
          a[i].tool != b[i].tool) {
        return false;
      }
      for (var j = 0; j < a[i].points.length; j++) {
        if (a[i].points[j].dx != b[i].points[j].dx ||
            a[i].points[j].dy != b[i].points[j].dy) {
          return false;
        }
      }
    }
    return true;
  }

  /// Serializes strokes to JSON for SQLite storage.
  /// Keeps bare v1 JSON array format for [SketchCoordinateSpace.legacyPixels]
  /// and versioned v2 envelope for [SketchCoordinateSpace.normalized].
  String toJsonString() {
    final encodedStrokes = _strokes.map((s) => s.toJson()).toList();
    if (coordinateSpace == SketchCoordinateSpace.legacyPixels) {
      return jsonEncode(encodedStrokes);
    }
    return jsonEncode({
      'version': 2,
      'space': coordinateSpace.name,
      'strokes': encodedStrokes,
    });
  }

  /// Generates a valid standard SVG string representation of the sketch.
  String toSvg({double width = 800, double height = 600}) {
    final buffer = StringBuffer();
    buffer.writeln(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${width.toInt()} ${height.toInt()}" width="${width.toInt()}" height="${height.toInt()}">');
    buffer
        .writeln('  <rect width="100%" height="100%" fill="#121214" rx="8" />');

    for (final stroke in _strokes) {
      if (stroke.points.isEmpty) continue;

      final hex = (_colorToArgb(stroke.color) & 0xFFFFFF)
          .toRadixString(16)
          .padLeft(6, '0');
      final opacityAttr =
          stroke.tool == SketchTool.highlighter ? ' stroke-opacity="0.45"' : '';
      final pathData = StringBuffer();
      final first = stroke.points.first;
      final fx = coordinateSpace == SketchCoordinateSpace.normalized
          ? first.dx * width
          : first.dx;
      final fy = coordinateSpace == SketchCoordinateSpace.normalized
          ? first.dy * height
          : first.dy;
      pathData.write('M ${fx.toStringAsFixed(1)} ${fy.toStringAsFixed(1)}');

      for (int i = 1; i < stroke.points.length; i++) {
        final pt = stroke.points[i];
        final px = coordinateSpace == SketchCoordinateSpace.normalized
            ? pt.dx * width
            : pt.dx;
        final py = coordinateSpace == SketchCoordinateSpace.normalized
            ? pt.dy * height
            : pt.dy;
        pathData.write(' L ${px.toStringAsFixed(1)} ${py.toStringAsFixed(1)}');
      }

      buffer.writeln(
        '  <path d="$pathData" fill="none" stroke="#$hex"$opacityAttr stroke-width="${stroke.strokeWidth.toStringAsFixed(1)}" stroke-linecap="round" stroke-linejoin="round" />',
      );
    }

    buffer.writeln('</svg>');
    return buffer.toString();
  }
}
