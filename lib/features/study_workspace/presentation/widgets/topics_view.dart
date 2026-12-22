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
import 'package:codeorbit/features/study_workspace/presentation/controllers/study_workspace_controller.dart';
import 'package:codeorbit/features/study_workspace/presentation/widgets/code_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TopicsView extends ConsumerStatefulWidget {
  const TopicsView({
    super.key,
    this.initialTopic,
  });

  final String? initialTopic;

  @override
  ConsumerState<TopicsView> createState() => _TopicsViewState();
}

class _TopicsViewState extends ConsumerState<TopicsView> {
  final TextEditingController _topicNotesController = TextEditingController();
  Timer? _noteDebounceTimer;
  String? _selectedLanguage;

  static const List<String> _topics = [
    'Binary Search',
    'Two Pointers',
    'Dynamic Programming',
    'Graph',
    'Tree',
    'Stack',
    'Union Find',
    'String',
    'Array',
  ];

  static const List<String> _languages = [
    'All',
    'Python3',
    'C++',
    'Java',
    'JavaScript',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialTopic != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(activeTopicStateProvider.notifier).state =
            widget.initialTopic!;
      });
    }
  }

  @override
  void dispose() {
    _noteDebounceTimer?.cancel();
    _topicNotesController.dispose();
    super.dispose();
  }

  void _onNotesChanged(String topic, String notes) {
    _noteDebounceTimer?.cancel();
    _noteDebounceTimer = Timer(const Duration(milliseconds: 600), () async {
      final repo = ref.read(studyWorkspaceRepositoryProvider);
      await repo.saveTopicNote(topic, notes);
    });
  }

  Future<void> _createTemplateCopy(UserTemplateEntry template) async {
    final nameController =
        TextEditingController(text: '${template.templateName} (Custom)');
    final codeController = TextEditingController(text: template.code);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          'Create Editable Template Copy',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
                decoration: const InputDecoration(labelText: 'Template Name'),
              ),
              const SizedBox(height: AppSpacing.sm8),
              TextField(
                controller: codeController,
                maxLines: 8,
                style: AppTypography.codeNumber.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontSize: 12,
                ),
                decoration: const InputDecoration(labelText: 'Code'),
              ),
            ],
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
            text: 'Save Template',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if ((confirmed ?? false) && mounted) {
      final repo = ref.read(studyWorkspaceRepositoryProvider);
      await repo.saveTemplate(
        topic: template.topic,
        language: template.language,
        templateName: nameController.text.trim(),
        code: codeController.text,
      );
      if (mounted) {
        AppSnackbar.showSuccess(context, 'Saved custom template copy.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeTopic = ref.watch(activeTopicStateProvider);
    final noteAsync = ref.watch(topicNoteStreamProvider(activeTopic));
    final solvedAsync =
        ref.watch(topicSolvedProblemsStreamProvider(activeTopic));
    final templatesAsync = ref.watch(
      topicTemplatesStreamProvider(
        TopicTemplateQuery(
          topic: activeTopic,
          language: _selectedLanguage == 'All' ? null : _selectedLanguage,
        ),
      ),
    );

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        // Topic Selector Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _topics.map((t) {
              final isSelected = t == activeTopic;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(t),
                  selected: isSelected,
                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                  checkmarkColor: AppColors.primary,
                  labelStyle: AppTypography.labelSmall.copyWith(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.darkTextSecondary,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (val) {
                    if (val) {
                      ref.read(activeTopicStateProvider.notifier).state = t;
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.md16),

        // 1. Topic Study Notes (Topics/<topic>/README.md)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.menu_book_rounded,
                      size: 20, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.sm8),
                  Text(
                    'Topic Study Notes (README.md)',
                    style: AppTypography.headingSmall.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs4),
              Text(
                'Notes, key patterns and invariants for $activeTopic. (Synced to GitHub Topics/$activeTopic/README.md)',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextTertiary,
                ),
              ),
              const SizedBox(height: AppSpacing.md12),
              noteAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Error loading notes: $e'),
                data: (notes) {
                  if (_topicNotesController.text != notes &&
                      !_topicNotesController.selection.isValid) {
                    _topicNotesController.text = notes;
                  }
                  return TextField(
                    controller: _topicNotesController,
                    maxLines: 5,
                    minLines: 3,
                    onChanged: (text) => _onNotesChanged(activeTopic, text),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          'Write notes on $activeTopic algorithm patterns...',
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
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md16),

        // 2. Reusable Code Templates
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.code_rounded,
                      size: 20, color: AppColors.accent),
                  const SizedBox(width: AppSpacing.sm8),
                  Expanded(
                    child: Text(
                      'Algorithmic Templates',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm8),
              // Language filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _languages.map((lang) {
                    final isSel = (_selectedLanguage ?? 'All') == lang;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(lang),
                        selected: isSel,
                        onSelected: (val) {
                          if (val) {
                            setState(() => _selectedLanguage = lang);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.md12),
              templatesAsync.when(
                loading: () => const SkeletonPulseScope(
                  child: Column(
                    children: [
                      SkeletonCard(height: 132),
                      SizedBox(height: AppSpacing.sm8),
                      SkeletonCard(height: 132),
                    ],
                  ),
                ),
                error: (_, __) => const AppStateView(
                  kind: AppStateKind.databaseFailure,
                  title: 'Unable to load templates',
                  message:
                      'Saved templates for this topic could not be loaded right now.',
                  compact: true,
                ),
                data: (templates) {
                  if (templates.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(AppSpacing.md16),
                      child: Center(
                        child: Text(
                          'No templates found for this topic and language.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextTertiary,
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: templates.map((tmpl) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md12),
                        child: CodeViewer(
                          code: tmpl.code,
                          language: tmpl.language,
                          title: '${tmpl.templateName} (${tmpl.language})',
                          onEdit: tmpl.isDefault
                              ? () => _createTemplateCopy(tmpl)
                              : null,
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md16),

        // 3. Solved Problems for this Topic
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded,
                      size: 20, color: AppColors.success),
                  const SizedBox(width: AppSpacing.sm8),
                  Text(
                    'Solved Problems ($activeTopic)',
                    style: AppTypography.headingSmall.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md12),
              solvedAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Error loading solved problems: $e'),
                data: (problems) {
                  if (problems.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(AppSpacing.md12),
                      child: Text(
                        'No solved problems found tagged with $activeTopic.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextTertiary,
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: problems.map((prob) {
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${prob.problemNumber != null ? '${prob.problemNumber}. ' : ''}${prob.title}',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        subtitle: Text(
                          '${prob.platform} • ${prob.difficulty}',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextTertiary,
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
