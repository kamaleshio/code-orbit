import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/features/study_workspace/domain/sketch_model.dart';
import 'package:flutter/material.dart';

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

class _SketchCanvasWidgetState extends State<SketchCanvasWidget> {
  late SketchCanvasModel _model;
  Color _selectedColor = AppColors.primary;
  final double _strokeWidth = 3.0;
  bool _isPanZoomMode = false;

  final TransformationController _transformController =
      TransformationController();

  static const List<Color> _palette = [
    AppColors.darkTextPrimary, // White
    AppColors.primary, // Amber
    AppColors.accent, // Cyan
    AppColors.success, // Mint
    AppColors.error, // Coral / Red
    Color(0xFFB388FF), // Violet
  ];

  @override
  void initState() {
    super.initState();
    _model = widget.initialModel;
  }

  @override
  void didUpdateWidget(covariant SketchCanvasWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialModel != widget.initialModel) {
      _model = widget.initialModel;
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    if (_isPanZoomMode) return;
    Haptics.selectionClick();
    final localPos = details.localPosition;
    final newStroke = SketchStroke(
      color: _selectedColor,
      strokeWidth: _strokeWidth,
      points: [SketchPoint(dx: localPos.dx, dy: localPos.dy)],
    );
    setState(() {
      _model.addStroke(newStroke);
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isPanZoomMode || _model.strokes.isEmpty) return;
    final localPos = details.localPosition;
    final last = _model.strokes.last;
    final updatedPoints = List<SketchPoint>.from(last.points)
      ..add(SketchPoint(dx: localPos.dx, dy: localPos.dy));

    setState(() {
      final updatedStroke = last.copyWith(points: updatedPoints);
      _model.strokes.removeLast();
      _model.strokes.add(updatedStroke);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isPanZoomMode) return;
    widget.onModelChanged(_model);
  }

  void _undo() {
    if (!_model.canUndo) return;
    Haptics.selectionClick();
    setState(() {
      _model.undo();
    });
    widget.onModelChanged(_model);
  }

  void _redo() {
    if (!_model.canRedo) return;
    Haptics.selectionClick();
    setState(() {
      _model.redo();
    });
    widget.onModelChanged(_model);
  }

  void _clear() {
    Haptics.selectionClick();
    setState(() {
      _model.clear();
    });
    widget.onModelChanged(_model);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top Toolbar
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
                // Undo / Redo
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
                  color: AppColors.error,
                  tooltip: 'Clear Canvas',
                  onPressed: _model.strokes.isNotEmpty ? _clear : null,
                ),
                const SizedBox(width: AppSpacing.sm8),
                const VerticalDivider(width: 1, indent: 8, endIndent: 8),
                const SizedBox(width: AppSpacing.sm8),
                // Colors
                ..._palette.map((color) {
                  final isSelected = _selectedColor == color;
                  return GestureDetector(
                    onTap: () {
                      Haptics.selectionClick();
                      setState(() => _selectedColor = color);
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.darkTextPrimary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(width: AppSpacing.sm8),
                const VerticalDivider(width: 1, indent: 8, endIndent: 8),
                const SizedBox(width: AppSpacing.sm8),
                // Pan/Zoom Mode Toggle
                FilterChip(
                  label: Text(
                    _isPanZoomMode ? 'Pan/Zoom Active' : 'Draw Mode',
                    style: AppTypography.labelSmall.copyWith(
                      color: _isPanZoomMode
                          ? AppColors.accent
                          : AppColors.darkTextPrimary,
                    ),
                  ),
                  selected: _isPanZoomMode,
                  onSelected: (val) {
                    Haptics.selectionClick();
                    setState(() => _isPanZoomMode = val);
                  },
                ),
              ],
            ),
          ),
        ),
        // Canvas Container
        Expanded(
          child: ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(12)),
            child: ColoredBox(
              color: const Color(0xFF121214),
              child: _isPanZoomMode
                  ? InteractiveViewer(
                      transformationController: _transformController,
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: CustomPaint(
                        painter: _SketchPainter(strokes: _model.strokes),
                        size: Size.infinite,
                      ),
                    )
                  : GestureDetector(
                      onPanStart: _onPanStart,
                      onPanUpdate: _onPanUpdate,
                      onPanEnd: _onPanEnd,
                      child: CustomPaint(
                        painter: _SketchPainter(strokes: _model.strokes),
                        size: Size.infinite,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SketchPainter extends CustomPainter {
  const _SketchPainter({required this.strokes});

  final List<SketchStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;

      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        canvas.drawCircle(
            stroke.points.first.toOffset(), stroke.strokeWidth / 2, paint);
      } else {
        final path = Path();
        path.moveTo(stroke.points.first.dx, stroke.points.first.dy);
        for (int i = 1; i < stroke.points.length; i++) {
          path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
        }
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SketchPainter oldDelegate) => true;
}
