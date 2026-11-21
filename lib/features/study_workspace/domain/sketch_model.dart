import 'dart:convert';
import 'dart:ui';

int _colorToArgb(Color c) {
  final a = (c.a * 255.0).round();
  final r = (c.r * 255.0).round();
  final g = (c.g * 255.0).round();
  final b = (c.b * 255.0).round();
  return (a << 24) | (r << 16) | (g << 8) | b;
}

/// A single continuous point in a drawing stroke.
class SketchPoint {
  const SketchPoint({required this.dx, required this.dy});

  factory SketchPoint.fromJson(Map<String, dynamic> json) {
    return SketchPoint(
      dx: (json['x'] as num).toDouble(),
      dy: (json['y'] as num).toDouble(),
    );
  }

  final double dx;
  final double dy;

  Map<String, dynamic> toJson() => {'x': dx, 'y': dy};

  Offset toOffset() => Offset(dx, dy);
}

/// A continuous drawing stroke with color and width.
class SketchStroke {
  const SketchStroke({
    required this.points,
    required this.color,
    this.strokeWidth = 3.0,
  });

  factory SketchStroke.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'] as List<dynamic>? ?? [];
    return SketchStroke(
      color: Color((json['color'] as num?)?.toInt() ?? 0xFFFFFFFF),
      strokeWidth: (json['width'] as num?)?.toDouble() ?? 3.0,
      points: rawPoints
          .map((p) => SketchPoint.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<SketchPoint> points;
  final Color color;
  final double strokeWidth;

  Map<String, dynamic> toJson() => {
        'color': _colorToArgb(color),
        'width': strokeWidth,
        'points': points.map((p) => p.toJson()).toList(),
      };

  SketchStroke copyWith({
    List<SketchPoint>? points,
    Color? color,
    double? strokeWidth,
  }) {
    return SketchStroke(
      points: points ?? this.points,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
    );
  }
}

/// Manages multi-stroke sketch data, undo/redo history, and SVG conversion.
class SketchCanvasModel {
  SketchCanvasModel({
    List<SketchStroke>? strokes,
  }) : _strokes = List.from(strokes ?? const []);

  /// Deserializes strokes from JSON stored in SQLite.
  factory SketchCanvasModel.fromJsonString(String? jsonString) {
    if (jsonString == null || jsonString.trim().isEmpty) {
      return SketchCanvasModel();
    }
    try {
      final list = jsonDecode(jsonString) as List<dynamic>;
      final strokes = list
          .map((item) => SketchStroke.fromJson(item as Map<String, dynamic>))
          .toList();
      return SketchCanvasModel(strokes: strokes);
    } catch (_) {
      return SketchCanvasModel();
    }
  }

  final List<SketchStroke> _strokes;
  final List<List<SketchStroke>> _undoStack = [];
  final List<List<SketchStroke>> _redoStack = [];

  List<SketchStroke> get strokes => List.unmodifiable(_strokes);

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  void addStroke(SketchStroke stroke) {
    _recordStateForUndo();
    _strokes.add(stroke);
    _redoStack.clear();
  }

  void undo() {
    if (!canUndo) return;
    _redoStack.add(List.from(_strokes));
    if (_undoStack.isNotEmpty) {
      _strokes
        ..clear()
        ..addAll(_undoStack.removeLast());
    } else {
      _strokes.clear();
    }
  }

  void redo() {
    if (!canRedo) return;
    _undoStack.add(List.from(_strokes));
    final nextState = _redoStack.removeLast();
    _strokes
      ..clear()
      ..addAll(nextState);
  }

  void clear() {
    if (_strokes.isEmpty) return;
    _recordStateForUndo();
    _strokes.clear();
    _redoStack.clear();
  }

  void _recordStateForUndo() {
    _undoStack.add(List.from(_strokes));
    if (_undoStack.length > 50) {
      _undoStack.removeAt(0); // Bound memory
    }
  }

  /// Serializes strokes to JSON for SQLite storage.
  String toJsonString() {
    return jsonEncode(_strokes.map((s) => s.toJson()).toList());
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
      final pathData = StringBuffer();
      final first = stroke.points.first;
      pathData.write(
          'M ${first.dx.toStringAsFixed(1)} ${first.dy.toStringAsFixed(1)}');

      for (int i = 1; i < stroke.points.length; i++) {
        final pt = stroke.points[i];
        pathData.write(
            ' L ${pt.dx.toStringAsFixed(1)} ${pt.dy.toStringAsFixed(1)}');
      }

      buffer.writeln(
        '  <path d="$pathData" fill="none" stroke="#$hex" stroke-width="${stroke.strokeWidth.toStringAsFixed(1)}" stroke-linecap="round" stroke-linejoin="round" />',
      );
    }

    buffer.writeln('</svg>');
    return buffer.toString();
  }
}
