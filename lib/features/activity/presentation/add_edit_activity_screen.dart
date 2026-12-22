import 'package:codeorbit/core/constants/difficulties.dart';
import 'package:codeorbit/core/constants/platforms.dart';
import 'package:codeorbit/core/constants/topics.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/action_throttler.dart';
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/core/utils/url_validator.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/rewards/presentation/success_moment_sheet.dart';
import 'package:codeorbit/main.dart' show databaseProvider;
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class AddEditActivityScreen extends ConsumerStatefulWidget {
  const AddEditActivityScreen({
    super.key,
    this.activityId,
  });

  final String? activityId;

  @override
  ConsumerState<AddEditActivityScreen> createState() =>
      _AddEditActivityScreenState();
}

class _AddEditActivityScreenState extends ConsumerState<AddEditActivityScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _urlController;
  late final TextEditingController _notesController;
  late final TextEditingController _timeSpentController;

  CodingPlatform _platform = CodingPlatform.leetCode;
  ProblemTopic _topic = ProblemTopic.array;
  ProblemDifficulty _difficulty = ProblemDifficulty.easy;
  DateTime _completionDate = DateTime.now();

  bool _isLoading = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _urlController = TextEditingController();
    _notesController = TextEditingController();
    _timeSpentController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized && widget.activityId != null) {
      _loadExistingActivity();
      _isInitialized = true;
    }
  }

  Future<void> _loadExistingActivity() async {
    final entry =
        await ref.read(activityByIdProvider(widget.activityId!).future);
    if (entry != null && mounted) {
      setState(() {
        _titleController.text = entry.title;
        _urlController.text = entry.problemUrl ?? '';
        _notesController.text = entry.notes ?? '';
        if (entry.timeSpentMinutes != null) {
          _timeSpentController.text = entry.timeSpentMinutes.toString();
        }
        _platform = CodingPlatform.fromString(entry.platform);
        _topic = ProblemTopic.fromString(entry.topic);
        _difficulty = ProblemDifficulty.fromString(entry.difficulty);
        _completionDate = entry.completionDate;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    _notesController.dispose();
    _timeSpentController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _completionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: AppColors.black,
              surface: AppColors.darkSurface,
              onSurface: AppColors.darkTextPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _completionDate = picked;
      });
    }
  }

  Future<void> _save() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ActionThrottler.instance.runAsync('save_activity', () async {
      setState(() {
        _isLoading = true;
      });

      final id = widget.activityId ?? const Uuid().v4();
      final title = _titleController.text.trim();
      final url = _urlController.text.trim();
      final notes = _notesController.text.trim();
      final parsedTimeSpent = int.tryParse(_timeSpentController.text.trim());
      final timeSpent = (parsedTimeSpent != null && parsedTimeSpent >= 0)
          ? parsedTimeSpent
          : null;
      final canonicalSlug = CanonicalProblemIdentity.resolveSlug(
        platform: _platform.displayName,
        url: url.isNotEmpty ? url : null,
        title: title,
      );
      final canonicalKey = CanonicalProblemIdentity.computeKey(
        platform: _platform.displayName,
        slug: canonicalSlug,
        url: url.isNotEmpty ? url : null,
        title: title,
        fallbackId: id,
      );

      final repo = ref.read(activityRepositoryProvider);
      final db = ref.read(databaseProvider);
      final isEditing = widget.activityId != null;

      try {
        if (widget.activityId != null) {
          await repo.updateActivity(
            ActivitiesCompanion(
              id: drift.Value(id),
              title: drift.Value(title),
              platform: drift.Value(_platform.displayName),
              topic: drift.Value(_topic.displayName),
              difficulty: drift.Value(_difficulty.displayName),
              completionDate: drift.Value(_completionDate),
              problemUrl: drift.Value(url.isNotEmpty ? url : null),
              slug:
                  drift.Value(canonicalSlug.isNotEmpty ? canonicalSlug : null),
              canonicalKey: drift.Value(canonicalKey),
              notes: drift.Value(notes.isNotEmpty ? notes : null),
              timeSpentMinutes: drift.Value(timeSpent),
            ),
          );
        } else {
          await repo.insertActivity(
            ActivitiesCompanion.insert(
              id: id,
              title: title,
              platform: _platform.displayName,
              topic: _topic.displayName,
              difficulty: _difficulty.displayName,
              completionDate: _completionDate,
              problemUrl: drift.Value(url.isNotEmpty ? url : null),
              slug:
                  drift.Value(canonicalSlug.isNotEmpty ? canonicalSlug : null),
              canonicalKey: drift.Value(canonicalKey),
              notes: drift.Value(notes.isNotEmpty ? notes : null),
              timeSpentMinutes: drift.Value(timeSpent),
            ),
          );
          await db.foundationDao.recordPracticeEvent(
            PracticeEventsCompanion.insert(
              id: const Uuid().v4(),
              canonicalKey: canonicalKey,
              platform: CanonicalProblemIdentity.normalizePlatformId(
                  _platform.displayName),
              occurredAt: _completionDate,
              status: const drift.Value('accepted'),
              source: const drift.Value('manual'),
            ),
          );
        }

        if (mounted) {
          if (!isEditing) {
            await SuccessMomentSheet.show(
              context,
              problemTitle: title,
              difficulty: _difficulty.displayName,
              topic: _topic.displayName,
            );
          } else {
            AppSnackbar.showSuccess(context, 'Problem updated in orbit!');
          }
          if (mounted) {
            Navigator.of(context).pop();
          }
        }
      } catch (_) {
        if (mounted) {
          AppSnackbar.showError(
            context,
            'Could not save this problem right now. Please try again.',
          );
          setState(() {
            _isLoading = false;
          });
        }
      }
    });
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Delete Problem?',
          style: AppTypography.headingMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to remove this activity? You can restore it from Recently Deleted within 30 days.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.darkTextSecondary,
          ),
        ),
        actions: [
          AppButton(
            text: 'Cancel',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.darkTextSecondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          AppButton(
            text: 'Delete',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.error,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if ((confirm ?? false) && mounted) {
      final repo = ref.read(activityRepositoryProvider);
      final undoService = ref.read(undoServiceProvider);
      final activity = await repo.getActivityById(widget.activityId!);

      if (activity != null) {
        final entity = await undoService.softDeleteActivity(activity);
        if (mounted) {
          Navigator.of(context).pop();
          UndoService.showUndoSnackbar(
            context: context,
            message: 'Deleted "${activity.title}".',
            onUndo: () async {
              await undoService.restore(entity.id);
            },
          );
        }
      } else {
        await repo.deleteActivity(widget.activityId!);
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.activityId != null;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Problem' : 'Log Problem',
          style: AppTypography.headingLarge.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              tooltip: 'Delete',
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: AppSpacing.pagePadding,
              children: [
                // 1. Platform Selection
                Text(
                  'Platform',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CodingPlatform.values.map((platform) {
                    final isSelected = _platform == platform;
                    return ChoiceChip(
                      label: Text(platform.displayName),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _platform = platform);
                        }
                      },
                      selectedColor: platform.color.withValues(alpha: 0.25),
                      backgroundColor: AppColors.darkSurface,
                      side: BorderSide(
                        color: isSelected
                            ? platform.color
                            : AppColors.darkBorderSubtle,
                      ),
                      labelStyle: AppTypography.labelMedium.copyWith(
                        color: isSelected
                            ? platform.color
                            : AppColors.darkTextSecondary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.lg24),

                // 2. Problem Title
                Text(
                  'Problem Title *',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                TextFormField(
                  controller: _titleController,
                  maxLength: 120,
                  style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'e.g. Two Sum, LRU Cache, Merge Intervals',
                    counterText: '',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a problem title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg24),

                // 3. Difficulty
                Text(
                  'Difficulty',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                Row(
                  children: ProblemDifficulty.values.map((diff) {
                    final isSelected = _difficulty == diff;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          showCheckmark: false,
                          label: Center(
                            child: Text(
                              diff.displayName,
                              style: AppTypography.labelMedium.copyWith(
                                color:
                                    isSelected ? AppColors.black : diff.color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _difficulty = diff);
                            }
                          },
                          selectedColor: diff.color,
                          backgroundColor: AppColors.darkSurface,
                          side: BorderSide(
                            color: isSelected
                                ? diff.color
                                : AppColors.darkBorderSubtle,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.lg24),

                // 4. Topic Dropdown
                Text(
                  'Topic',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                DropdownButtonFormField<ProblemTopic>(
                  value: _topic,
                  dropdownColor: AppColors.darkSurfaceHigh,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md16,
                      vertical: AppSpacing.md12,
                    ),
                  ),
                  items: ProblemTopic.all.map((topic) {
                    return DropdownMenuItem<ProblemTopic>(
                      value: topic,
                      child: Text(topic.displayName),
                    );
                  }).toList(),
                  onChanged: (topic) {
                    if (topic != null) {
                      setState(() => _topic = topic);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg24),

                // 5. Completion Date & Time Spent
                Row(
                  children: [
                    // Date picker button
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Completion Date',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm8),
                          InkWell(
                            onTap: _selectDate,
                            borderRadius: AppRadii.inputRadius,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md16,
                                vertical: AppSpacing.md12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.darkSurface,
                                borderRadius: AppRadii.inputRadius,
                                border: Border.all(
                                  color: AppColors.darkBorder,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm8),
                                  Flexible(
                                    child: Text(
                                      DateFormatter.relativeDate(
                                          _completionDate),
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: AppColors.darkTextPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md16),
                    // Time spent (mins)
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Time (min)',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm8),
                          TextFormField(
                            controller: _timeSpentController,
                            keyboardType: TextInputType.number,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                            decoration: const InputDecoration(
                              hintText: '30',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.md16,
                                vertical: AppSpacing.md12,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }
                              final parsed = int.tryParse(value.trim());
                              if (parsed == null || parsed < 0) {
                                return 'Enter >= 0';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg24),

                // 6. Problem URL (optional)
                Text(
                  'Problem URL (optional)',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                TextFormField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'https://leetcode.com/problems/...',
                    prefixIcon: Icon(
                      Icons.link_rounded,
                      color: AppColors.darkTextTertiary,
                    ),
                  ),
                  validator: (value) {
                    if (value != null && value.trim().isNotEmpty) {
                      if (!UrlValidator.isValidProblemUrl(value)) {
                        return 'Enter a valid URL (http:// or https://)';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg24),

                // 7. Notes (optional)
                Text(
                  'Notes & Key Learnings (optional)',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText:
                        'Complexity, edge cases, key data structure used...',
                  ),
                ),
                const SizedBox(height: AppSpacing.xl32),

                // Save Button
                AppButton(
                  text: isEditing ? 'Update Problem' : 'Log Problem',
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: _isLoading,
                  onPressed: _save,
                ),
                const SizedBox(height: AppSpacing.xl32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
