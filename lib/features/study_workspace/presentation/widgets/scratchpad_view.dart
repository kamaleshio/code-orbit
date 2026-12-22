import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/app_state_view.dart';
import 'package:codeorbit/core/widgets/skeleton_system.dart';
import 'package:codeorbit/features/integrations/data/github/path_builder.dart';
import 'package:codeorbit/features/study_workspace/domain/sketch_model.dart';
import 'package:codeorbit/features/study_workspace/presentation/controllers/study_workspace_controller.dart';
import 'package:codeorbit/features/study_workspace/presentation/widgets/sketch_canvas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScratchpadView extends ConsumerStatefulWidget {
  const ScratchpadView({
    super.key,
    required this.activity,
  });

  final ActivityEntry activity;

  @override
  ConsumerState<ScratchpadView> createState() => _ScratchpadViewState();
}

class _ScratchpadViewState extends ConsumerState<ScratchpadView> {
  final TextEditingController _notesController = TextEditingController();
  Timer? _debounceTimer;
  int _selectedSketchIndex = 0;
  bool _isNotesCollapsed = false;

  String get _slug => widget.activity.slug ?? widget.activity.title;

  @override
  void initState() {
    super.initState();
    // Load existing note
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final repo = ref.read(studyWorkspaceRepositoryProvider);
      final note = await repo.getProblemNote(widget.activity.id);
      if (mounted) {
        _notesController.text = note;
      }
      // Ensure at least one default sketch exists
      final sketches = await repo.getSketches(_slug);
      if (sketches.isEmpty && mounted) {
        await repo.createSketch(
          problemSlug: _slug,
          name: 'sketch.svg',
        );
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _notesController.dispose();
    super.dispose();
  }

  void _onNotesChanged(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 600), () async {
      final repo = ref.read(studyWorkspaceRepositoryProvider);
      await repo.saveProblemNote(
        problemId: widget.activity.id,
        platform: widget.activity.platform,
        slug: _slug,
        notes: text,
      );
    });
  }

  Future<void> _addNewSketch(int currentCount) async {
    final repo = ref.read(studyWorkspaceRepositoryProvider);
    await repo.createSketch(
      problemSlug: _slug,
      name: currentCount == 0 ? 'sketch.svg' : 'sketch-${currentCount + 1}.svg',
    );
    setState(() {
      _selectedSketchIndex = currentCount;
    });
  }

  Future<void> _renameSketch(SketchEntry sketch) async {
    final textController = TextEditingController(text: sketch.name);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          'Rename Sketch',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: TextField(
          controller: textController,
          autofocus: true,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
          decoration: const InputDecoration(
            labelText: 'File Name',
            hintText: 'e.g. diagram.svg',
          ),
        ),
        actions: [
          AppButton(
            text: 'Cancel',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.darkTextSecondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            text: 'Save',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if ((confirmed ?? false) && mounted) {
      final newName = textController.text.trim();
      if (newName.isNotEmpty) {
        final error = GitHubPathBuilder.validateSketchFilename(newName);
        if (error != null) {
          AppSnackbar.showError(context, error);
        } else {
          final repo = ref.read(studyWorkspaceRepositoryProvider);
          await repo.renameSketch(sketch.id, newName);
        }
      }
    }
    textController.dispose();
  }

  Future<void> _deleteSketch(SketchEntry sketch) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          'Delete Sketch?',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to delete ${sketch.name}?',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.darkTextSecondary,
          ),
        ),
        actions: [
          AppButton(
            text: 'Cancel',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.darkTextSecondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            text: 'Delete',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.error,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if ((confirmed ?? false) && mounted) {
      final repo = ref.read(studyWorkspaceRepositoryProvider);
      await repo.deleteSketch(sketch.id);
      setState(() {
        if (_selectedSketchIndex > 0) _selectedSketchIndex--;
      });
      if (mounted) {
        AppSnackbar.showSuccess(context, 'Deleted sketch');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sketchesAsync = ref.watch(sketchesStreamProvider(_slug));

    return Column(
      children: [
        // 1. Problem Notes Card (memo.txt)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md16,
            AppSpacing.md12,
            AppSpacing.md16,
            AppSpacing.xs4,
          ),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.md12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.note_alt_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm8),
                    Text(
                      'Problem Notes (memo.txt)',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.darkTextPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        _isNotesCollapsed
                            ? Icons.expand_more_rounded
                            : Icons.expand_less_rounded,
                        size: 20,
                        color: AppColors.darkTextSecondary,
                      ),
                      tooltip: _isNotesCollapsed ? 'Expand' : 'Collapse',
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        setState(() => _isNotesCollapsed = !_isNotesCollapsed);
                      },
                    ),
                  ],
                ),
                if (!_isNotesCollapsed) ...[
                  const SizedBox(height: AppSpacing.xs4),
                  TextField(
                    controller: _notesController,
                    maxLines: 4,
                    minLines: 2,
                    onChanged: _onNotesChanged,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          'Key insights, edge cases, space/time complexity notes...\n(Automatically saved to memo.txt & pushed to GitHub)',
                      hintStyle: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextTertiary,
                      ),
                      filled: true,
                      fillColor: AppColors.darkSurfaceHigh,
                      border: OutlineInputBorder(
                        borderRadius: AppRadii.smBorder,
                        borderSide:
                            const BorderSide(color: AppColors.darkBorder),
                      ),
                      contentPadding: const EdgeInsets.all(AppSpacing.sm8),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // 2. Multi-Sketch Tabs & Canvas
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md16,
              AppSpacing.xs4,
              AppSpacing.md16,
              AppSpacing.md12,
            ),
            child: sketchesAsync.when(
              loading: () => const SkeletonPulseScope(
                child: Column(
                  children: [
                    SkeletonCard(height: 160),
                    SizedBox(height: AppSpacing.sm8),
                    SkeletonText(width: 140, height: 10),
                  ],
                ),
              ),
              error: (_, __) => const AppStateView(
                kind: AppStateKind.databaseFailure,
                title: 'Unable to load sketches',
                message:
                    'Your saved sketch data could not be loaded right now.',
                compact: true,
              ),
              data: (sketches) {
                if (sketches.isEmpty) {
                  return Center(
                    child: AppButton(
                      text: 'Add Sketch Canvas',
                      variant: AppButtonVariant.outlined,
                      isFullWidth: false,
                      icon: Icons.add,
                      onPressed: () => _addNewSketch(0),
                    ),
                  );
                }

                if (_selectedSketchIndex >= sketches.length) {
                  _selectedSketchIndex = sketches.length - 1;
                }
                final activeSketch = sketches[_selectedSketchIndex];
                final canvasModel = SketchCanvasModel.fromJsonString(
                    activeSketch.strokeDataJson);

                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: AppRadii.cardRadius,
                    border: Border.all(color: AppColors.darkBorder),
                  ),
                  child: Column(
                    children: [
                      // Sketch Tabs Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm8,
                          vertical: 2,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.darkSurfaceHigh,
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(12)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children:
                                      sketches.asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final sketch = entry.value;
                                    final isSelected =
                                        idx == _selectedSketchIndex;

                                    return Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: ChoiceChip(
                                        label: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(sketch.name),
                                            if (isSelected) ...[
                                              const SizedBox(width: 4),
                                              GestureDetector(
                                                onTap: () =>
                                                    _renameSketch(sketch),
                                                child: const Icon(
                                                  Icons.edit_outlined,
                                                  size: 14,
                                                ),
                                              ),
                                              if (sketches.length > 1) ...[
                                                const SizedBox(width: 4),
                                                GestureDetector(
                                                  onTap: () =>
                                                      _deleteSketch(sketch),
                                                  child: const Icon(
                                                    Icons.close_rounded,
                                                    size: 14,
                                                    color: AppColors.error,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ],
                                        ),
                                        selected: isSelected,
                                        onSelected: (val) {
                                          if (val) {
                                            setState(() =>
                                                _selectedSketchIndex = idx);
                                          }
                                        },
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline_rounded,
                                  size: 20),
                              color: AppColors.primary,
                              tooltip: 'New Sketch Tab',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _addNewSketch(sketches.length),
                            ),
                          ],
                        ),
                      ),
                      // Sketch Canvas
                      Expanded(
                        child: SketchCanvasWidget(
                          key: ValueKey(activeSketch.id),
                          initialModel: canvasModel,
                          onModelChanged: (newModel) async {
                            final repo =
                                ref.read(studyWorkspaceRepositoryProvider);
                            await repo.saveSketch(
                              id: activeSketch.id,
                              problemSlug: activeSketch.problemSlug,
                              name: activeSketch.name,
                              sortOrder: activeSketch.sortOrder,
                              canvasModel: newModel,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
