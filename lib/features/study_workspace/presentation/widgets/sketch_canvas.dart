import 'dart:ui' as ui;

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/features/study_workspace/domain/sketch_model.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class _LiveOverlayState extends ChangeNotifier {
  SketchStroke? activeStroke;
  Offset? eraserCenterNormalized;
  double eraserRadiusPx = 16.0;
  List<SketchStroke>? previewStrokes;
  Size lastCanvasSize = Size.zero;

  void updateLiveStroke(SketchStroke? stroke, Size canvasSize) {
    activeStroke = stroke;
    eraserCenterNormalized = null;
    previewStrokes = null;
    lastCanvasSize = canvasSize;
    notifyListeners();
  }

  void updateLiveErase({
    required Offset centerNormalized,
    required double radiusPx,
    required List<SketchStroke> preview,
    required Size canvasSize,
  }) {
    activeStroke = null;
    eraserCenterNormalized = centerNormalized;
    eraserRadiusPx = radiusPx;
    previewStrokes = preview;
    lastCanvasSize = canvasSize;
    notifyListeners();
  }

  void clear() {
    activeStroke = null;
    eraserCenterNormalized = null;
    previewStrokes = null;
    notifyListeners();
  }
}

class SketchCanvasWidget extends StatefulWidget {
  const SketchCanvasWidget({
    super.key,
    required this.initialModel,
    required this.onModelChanged,
  });

  final SketchCanvasModel initialModel;
  final ValueChanged<SketchCanvasModel> onModelChanged;

  @override
  State<SketchCanvasWidget> createState() => _SketchCanvasWidgetState();
}

class _PictureCache {
  int revision = -2;
  Size size = Size.zero;
  ui.Picture? picture;

  void invalidate() {
    picture?.dispose();
    picture = null;
    revision = -2;
    size = Size.zero;
  }

  void dispose() => invalidate();
}

class _SketchCanvasWidgetState extends State<SketchCanvasWidget> {
  late SketchCanvasModel _model;
  late String _lastPersistedJson;
  final _liveNotifier = _LiveOverlayState();
  final _pictureCache = _PictureCache();
  final _transformController = TransformationController();
  final GlobalKey _canvasKey = GlobalKey();

  Color _selectedColor = AppColors.primary;
  SketchTool _activeTool = SketchTool.pen;
  double _strokeWidth = 3.0;
  double _eraserRadius = 16.0;
  bool _isPanZoomMode = false;

  int? _activePointerId;
  bool _activeIsInvertedStylus = false;
  List<SketchStroke>? _eraseGestureBefore;
  List<SketchStroke>? _eraseWorkingStrokes;
  Offset? _lastEraseCenter;
  final List<SketchPoint> _rawActivePoints = [];

  static const List<Color> _palette = [
    AppColors.darkTextPrimary,
    AppColors.primary,
    AppColors.accent,
    AppColors.success,
    AppColors.error,
    Color(0xFFB388FF),
  ];

  @override
  void initState() {
    super.initState();
    _initModel(widget.initialModel);
  }

  void _initModel(SketchCanvasModel incoming) {
    _model = incoming;
    // Newly started empty canvas adopts resolution-independent normalized coordinates.
    if (_model.strokes.isEmpty) {
      _model.coordinateSpace = SketchCoordinateSpace.normalized;
    }
    _pictureCache.invalidate();
    _lastPersistedJson = _model.toJsonString();
  }

  @override
  void didUpdateWidget(covariant SketchCanvasWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incomingJson = widget.initialModel.toJsonString();
    // Ignore DB stream echoes of our own last saved model so command undo/redo
    // history remains intact across saves.
    if (incomingJson != _lastPersistedJson) {
      _initModel(widget.initialModel);
    }
  }

  @override
  void dispose() {
    _liveNotifier.dispose();
    _pictureCache.dispose();
    _transformController.dispose();
    super.dispose();
  }

  Size _resolveCanvasSize() {
    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize && !box.size.isEmpty) {
      return box.size;
    }
    return const Size(360, 280);
  }

  Offset _toCanvasPoint(Offset localPos, Size canvasSize) {
    // Map through inverse InteractiveViewer transform so drawing works cleanly
    // regardless of zoom/pan/scroll state.
    final inverse = Matrix4.inverted(_transformController.value);
    final scenePos = MatrixUtils.transformPoint(inverse, localPos);
    if (_model.coordinateSpace == SketchCoordinateSpace.normalized) {
      return Offset(
        (scenePos.dx / canvasSize.width).clamp(0.0, 1.0),
        (scenePos.dy / canvasSize.height).clamp(0.0, 1.0),
      );
    }
    return scenePos;
  }

  bool get _currentlyErasing =>
      _activeTool == SketchTool.eraser || _activeIsInvertedStylus;

  void _onPointerDown(PointerDownEvent event) {
    if (_isPanZoomMode || _activePointerId != null) return;
    final size = _resolveCanvasSize();
    final pt = _toCanvasPoint(event.localPosition, size);

    _activePointerId = event.pointer;
    _activeIsInvertedStylus = event.kind == PointerDeviceKind.invertedStylus;

    if (_currentlyErasing) {
      _eraseGestureBefore = List<SketchStroke>.from(_model.strokes);
      _eraseWorkingStrokes = List<SketchStroke>.from(_model.strokes);
      _lastEraseCenter = pt;
      _eraseWorkingStrokes = SketchEraser.eraseCircle(
        strokes: _eraseWorkingStrokes!,
        center: pt,
        radius: _eraserRadius,
        canvasSize: size,
        space: _model.coordinateSpace,
      );
      _liveNotifier.updateLiveErase(
        centerNormalized: pt,
        radiusPx: _eraserRadius,
        preview: _eraseWorkingStrokes!,
        canvasSize: size,
      );
      return;
    }

    final pressure = (event.kind == PointerDeviceKind.stylus &&
            event.pressureMax > event.pressureMin)
        ? event.pressure.clamp(0.35, 1.5)
        : null;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    _rawActivePoints
      ..clear()
      ..add(
        SketchPoint(
          dx: pt.dx,
          dy: pt.dy,
          pressure: pressure,
          timestampMs: nowMs,
        ),
      );

    final effectiveWidth = _activeTool == SketchTool.highlighter
        ? (_strokeWidth * 3.0).clamp(6.0, 24.0)
        : _strokeWidth;
    final effectiveColor = _activeTool == SketchTool.highlighter
        ? _selectedColor.withValues(alpha: 0.42)
        : _selectedColor;

    _liveNotifier.updateLiveStroke(
      SketchStroke(
        color: effectiveColor,
        strokeWidth: effectiveWidth,
        tool: _activeTool,
        timestampMs: nowMs,
        points: List<SketchPoint>.from(_rawActivePoints),
      ),
      size,
    );
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (_isPanZoomMode || _activePointerId != event.pointer) return;
    final size = _resolveCanvasSize();
    final pt = _toCanvasPoint(event.localPosition, size);

    if (_currentlyErasing) {
      final prev = _lastEraseCenter ?? pt;
      _lastEraseCenter = pt;
      _eraseWorkingStrokes = SketchEraser.eraseSweptPath(
        strokes: _eraseWorkingStrokes ?? _model.strokes,
        centers: [prev, pt],
        radius: _eraserRadius,
        canvasSize: size,
        space: _model.coordinateSpace,
      );
      _liveNotifier.updateLiveErase(
        centerNormalized: pt,
        radiusPx: _eraserRadius,
        preview: _eraseWorkingStrokes!,
        canvasSize: size,
      );
      return;
    }

    final pressure = (event.kind == PointerDeviceKind.stylus &&
            event.pressureMax > event.pressureMin)
        ? event.pressure.clamp(0.35, 1.5)
        : null;
    _rawActivePoints.add(
      SketchPoint(
        dx: pt.dx,
        dy: pt.dy,
        pressure: pressure,
        timestampMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    final current = _liveNotifier.activeStroke;
    if (current != null) {
      _liveNotifier.updateLiveStroke(
        current.copyWith(points: List<SketchPoint>.from(_rawActivePoints)),
        size,
      );
    }
  }

  void _onPointerUpOrCancel(PointerEvent event) {
    if (_activePointerId != event.pointer) return;
    _activePointerId = null;

    if (_currentlyErasing) {
      final before = _eraseGestureBefore;
      final after = _eraseWorkingStrokes;
      _eraseGestureBefore = null;
      _eraseWorkingStrokes = null;
      _lastEraseCenter = null;
      _activeIsInvertedStylus = false;
      _liveNotifier.clear();
      if (before != null && after != null) {
        final changed = _model.commitEraseSnapshot(
          beforeStrokes: before,
          afterStrokes: after,
        );
        if (changed) {
          setState(() {});
          _notifyPersisted();
        }
      }
      return;
    }

    final active = _liveNotifier.activeStroke;
    _rawActivePoints.clear();
    _activeIsInvertedStylus = false;
    _liveNotifier.clear();

    if (active != null && active.points.isNotEmpty) {
      final minDist = _model.coordinateSpace == SketchCoordinateSpace.normalized
          ? 0.0025
          : 1.5;
      final decimated = SketchGeometry.decimate(
        active.points,
        minDistance: minDist,
      );
      setState(() {
        _model.addStroke(active.copyWith(points: decimated));
      });
      _notifyPersisted();
    }
  }

  void _notifyPersisted() {
    _lastPersistedJson = _model.toJsonString();
    widget.onModelChanged(_model);
  }

  void _undo() {
    if (!_model.canUndo) return;
    setState(() => _model.undo());
    _notifyPersisted();
  }

  void _redo() {
    if (!_model.canRedo) return;
    setState(() => _model.redo());
    _notifyPersisted();
  }

  void _clear() {
    if (_model.strokes.isEmpty) return;
    setState(() => _model.clear());
    _notifyPersisted();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm8,
            vertical: AppSpacing.xs4,
          ),
          decoration: const BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            border: Border(bottom: BorderSide(color: AppColors.darkBorder)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.undo_rounded, size: 20),
                  color: _model.canUndo
                      ? AppColors.darkTextPrimary
                      : AppColors.darkTextTertiary,
                  tooltip: 'Undo',
                  onPressed: _model.canUndo ? _undo : null,
                ),
                IconButton(
                  icon: const Icon(Icons.redo_rounded, size: 20),
                  color: _model.canRedo
                      ? AppColors.darkTextPrimary
                      : AppColors.darkTextTertiary,
                  tooltip: 'Redo',
                  onPressed: _model.canRedo ? _redo : null,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  color: _model.strokes.isNotEmpty
                      ? AppColors.error
                      : AppColors.darkTextTertiary,
                  tooltip: 'Clear Canvas',
                  onPressed: _model.strokes.isNotEmpty ? _clear : null,
                ),
                const SizedBox(width: 4),
                _ToolButton(
                  icon: Icons.edit_rounded,
                  tooltip: 'Pen',
                  selected: !_isPanZoomMode && _activeTool == SketchTool.pen,
                  onTap: () => setState(() {
                    _isPanZoomMode = false;
                    _activeTool = SketchTool.pen;
                  }),
                ),
                _ToolButton(
                  icon: Icons.border_color_rounded,
                  tooltip: 'Highlighter',
                  selected:
                      !_isPanZoomMode && _activeTool == SketchTool.highlighter,
                  onTap: () => setState(() {
                    _isPanZoomMode = false;
                    _activeTool = SketchTool.highlighter;
                  }),
                ),
                _ToolButton(
                  icon: Icons.cleaning_services_rounded,
                  tooltip: 'Partial Eraser',
                  selected: !_isPanZoomMode && _activeTool == SketchTool.eraser,
                  onTap: () => setState(() {
                    _isPanZoomMode = false;
                    _activeTool = SketchTool.eraser;
                  }),
                ),
                _ToolButton(
                  icon: Icons.pan_tool_alt_rounded,
                  tooltip: 'Pan & Zoom',
                  selected: _isPanZoomMode,
                  onTap: () => setState(() => _isPanZoomMode = !_isPanZoomMode),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 96,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 2.5,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      value: _activeTool == SketchTool.eraser
                          ? _eraserRadius
                          : _strokeWidth,
                      min: _activeTool == SketchTool.eraser ? 8.0 : 1.5,
                      max: _activeTool == SketchTool.eraser ? 40.0 : 12.0,
                      activeColor: AppColors.primary,
                      onChanged: (v) {
                        setState(() {
                          if (_activeTool == SketchTool.eraser) {
                            _eraserRadius = v;
                          } else {
                            _strokeWidth = v;
                          }
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                for (final color in _palette)
                  GestureDetector(
                    onTap: () => setState(() {
                      _selectedColor = color;
                      if (_activeTool == SketchTool.eraser) {
                        _activeTool = SketchTool.pen;
                      }
                      _isPanZoomMode = false;
                    }),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _selectedColor == color &&
                                  _activeTool != SketchTool.eraser
                              ? AppColors.darkTextPrimary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(12)),
            child: ColoredBox(
              color: const Color(0xFF121214),
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _onPointerDown,
                onPointerMove: _onPointerMove,
                onPointerUp: _onPointerUpOrCancel,
                onPointerCancel: _onPointerUpOrCancel,
                child: InteractiveViewer(
                  transformationController: _transformController,
                  panEnabled: _isPanZoomMode,
                  scaleEnabled: _isPanZoomMode,
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: SizedBox.expand(
                    key: _canvasKey,
                    child: AnimatedBuilder(
                      animation: _liveNotifier,
                      builder: (context, _) {
                        final visibleCommitted =
                            _liveNotifier.previewStrokes ?? _model.strokes;
                        final committedRevision =
                            _liveNotifier.previewStrokes != null
                                ? -1
                                : _model.revision;
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            RepaintBoundary(
                              child: CustomPaint(
                                painter: _CommittedSketchPainter(
                                  strokes: visibleCommitted,
                                  revision: committedRevision,
                                  space: _model.coordinateSpace,
                                  cache: _pictureCache,
                                ),
                                size: Size.infinite,
                              ),
                            ),
                            CustomPaint(
                              painter: _LiveSketchPainter(
                                live: _liveNotifier,
                                space: _model.coordinateSpace,
                              ),
                              size: Size.infinite,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 19),
      tooltip: tooltip,
      color: selected ? AppColors.primary : AppColors.darkTextSecondary,
      style: selected
          ? IconButton.styleFrom(
              backgroundColor: AppColors.primary.withValues(alpha: 0.14),
            )
          : null,
      onPressed: onTap,
    );
  }
}

void _paintSingleStroke(
  Canvas canvas,
  Size size,
  SketchStroke stroke,
  SketchCoordinateSpace space,
) {
  if (stroke.points.isEmpty) return;

  final avgPressure = stroke.points
          .map((p) => p.pressure ?? 1.0)
          .fold<double>(0.0, (a, b) => a + b) /
      stroke.points.length;

  final paint = Paint()
    ..color = stroke.color
    ..strokeWidth = stroke.strokeWidth * avgPressure.clamp(0.4, 1.5)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;

  if (stroke.points.length == 1) {
    canvas.drawCircle(
      stroke.points.first.toCanvasOffset(size, space),
      paint.strokeWidth / 2,
      paint..style = PaintingStyle.fill,
    );
    return;
  }

  final path = SketchGeometry.buildSmoothPath(
    stroke.points,
    canvasSize: size,
    space: space,
  );
  canvas.drawPath(path, paint);
}

class _CommittedSketchPainter extends CustomPainter {
  const _CommittedSketchPainter({
    required this.strokes,
    required this.revision,
    required this.space,
    required this.cache,
  });

  final List<SketchStroke> strokes;
  final int revision;
  final SketchCoordinateSpace space;
  final _PictureCache cache;

  @override
  void paint(Canvas canvas, Size size) {
    if (revision >= 0 &&
        cache.picture != null &&
        cache.revision == revision &&
        cache.size == size) {
      canvas.drawPicture(cache.picture!);
      return;
    }

    if (revision >= 0) {
      final recorder = ui.PictureRecorder();
      final recCanvas = Canvas(recorder);
      for (final stroke in strokes) {
        _paintSingleStroke(recCanvas, size, stroke, space);
      }
      cache.picture?.dispose();
      cache.picture = recorder.endRecording();
      cache.revision = revision;
      cache.size = size;
      canvas.drawPicture(cache.picture!);
      return;
    }

    for (final stroke in strokes) {
      _paintSingleStroke(canvas, size, stroke, space);
    }
  }

  @override
  bool shouldRepaint(covariant _CommittedSketchPainter oldDelegate) =>
      oldDelegate.revision != revision ||
      oldDelegate.strokes != strokes ||
      oldDelegate.space != space ||
      oldDelegate.cache != cache;
}

class _LiveSketchPainter extends CustomPainter {
  _LiveSketchPainter({
    required this.live,
    required this.space,
  }) : super(repaint: live);

  final _LiveOverlayState live;
  final SketchCoordinateSpace space;

  @override
  void paint(Canvas canvas, Size size) {
    final active = live.activeStroke;
    if (active != null) {
      _paintSingleStroke(canvas, size, active, space);
    }

    final eraserCenter = live.eraserCenterNormalized;
    if (eraserCenter != null) {
      final px = space == SketchCoordinateSpace.normalized
          ? Offset(eraserCenter.dx * size.width, eraserCenter.dy * size.height)
          : eraserCenter;
      canvas.drawCircle(
        px,
        live.eraserRadiusPx,
        Paint()
          ..color = AppColors.darkTextPrimary.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(
        px,
        live.eraserRadiusPx,
        Paint()
          ..color = AppColors.error.withValues(alpha: 0.14)
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LiveSketchPainter oldDelegate) => true;
}
