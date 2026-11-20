import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:codeorbit/core/constants/difficulties.dart';
import 'package:codeorbit/core/constants/platforms.dart';
import 'package:codeorbit/core/constants/topics.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';

class HistoryFilterSheet extends ConsumerStatefulWidget {
  const HistoryFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const HistoryFilterSheet(),
    );
  }

  @override
  ConsumerState<HistoryFilterSheet> createState() => _HistoryFilterSheetState();
}

class _HistoryFilterSheetState extends ConsumerState<HistoryFilterSheet> {
  String? _selectedPlatform;
  String? _selectedDifficulty;
  String? _selectedTopic;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    final current = ref.read(activityFilterProvider);
    _selectedPlatform = current.platform;
    _selectedDifficulty = current.difficulty;
    _selectedTopic = current.topic;
    if (current.startDate != null && current.endDate != null) {
      _selectedDateRange = DateTimeRange(
        start: current.startDate!,
        end: current.endDate!,
      );
    }
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedDateRange,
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

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  void _apply() {
    final notifier = ref.read(activityFilterProvider.notifier);
    notifier.setPlatform(_selectedPlatform);
    notifier.setDifficulty(_selectedDifficulty);
    notifier.setTopic(_selectedTopic);
    notifier.setDateRange(
      _selectedDateRange?.start,
      _selectedDateRange?.end,
    );
    Navigator.of(context).pop();
  }

  void _reset() {
    ref.read(activityFilterProvider.notifier).resetFilters();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: AppSpacing.md16,
        left: AppSpacing.lg24,
        right: AppSpacing.lg24,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.darkBorder,
                borderRadius: AppRadii.pillRadius,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Problems',
                style: AppTypography.headingLarge.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
              TextButton(
                onPressed: _reset,
                child: Text(
                  'Reset',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md16),

          // Platform Filter
          Text(
            'Platform',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildChip(
                  label: 'All',
                  isSelected:
                      _selectedPlatform == null || _selectedPlatform == 'All',
                  onSelected: () => setState(() => _selectedPlatform = null),
                ),
                ...CodingPlatform.values.map((p) => _buildChip(
                      label: p.displayName,
                      isSelected: _selectedPlatform == p.displayName,
                      onSelected: () =>
                          setState(() => _selectedPlatform = p.displayName),
                    )),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md16),

          // Difficulty Filter
          Text(
            'Difficulty',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm8),
          Row(
            children: [
              _buildChip(
                label: 'All',
                isSelected:
                    _selectedDifficulty == null || _selectedDifficulty == 'All',
                onSelected: () => setState(() => _selectedDifficulty = null),
              ),
              ...ProblemDifficulty.values.map((d) => _buildChip(
                    label: d.displayName,
                    isSelected: _selectedDifficulty == d.displayName,
                    onSelected: () =>
                        setState(() => _selectedDifficulty = d.displayName),
                  )),
            ],
          ),
          const SizedBox(height: AppSpacing.md16),

          // Topic Dropdown
          Text(
            'Topic',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm8),
          DropdownButtonFormField<String>(
            value: _selectedTopic ?? 'All',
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
            items: [
              const DropdownMenuItem(value: 'All', child: Text('All Topics')),
              ...ProblemTopic.all.map((ProblemTopic t) => DropdownMenuItem(
                    value: t.displayName,
                    child: Text(t.displayName),
                  )),
            ],
            onChanged: (val) {
              setState(() {
                _selectedTopic = val == 'All' ? null : val;
              });
            },
          ),
          const SizedBox(height: AppSpacing.md16),

          // Date Range
          Text(
            'Date Range',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm8),
          InkWell(
            onTap: _pickDateRange,
            borderRadius: AppRadii.inputRadius,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md16,
                vertical: AppSpacing.md12,
              ),
              decoration: BoxDecoration(
                color: AppColors.darkSurfaceHigh,
                borderRadius: AppRadii.inputRadius,
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.date_range_rounded,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.sm8),
                  Text(
                    _selectedDateRange != null
                        ? '${DateFormatter.formatShort(_selectedDateRange!.start)} - ${DateFormatter.formatShort(_selectedDateRange!.end)}'
                        : 'Any Date',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  const Spacer(),
                  if (_selectedDateRange != null)
                    GestureDetector(
                      onTap: () => setState(() => _selectedDateRange = null),
                      child: const Icon(Icons.close_rounded,
                          size: 16, color: AppColors.darkTextSecondary),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg24),

          // Apply button
          AppButton(
            text: 'Apply Filters',
            onPressed: _apply,
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelected(),
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.darkSurfaceHigh,
        labelStyle: AppTypography.labelMedium.copyWith(
          color: isSelected ? AppColors.black : AppColors.darkTextSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
