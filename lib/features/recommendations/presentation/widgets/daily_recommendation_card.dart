import 'package:codeorbit/core/constants/topics.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/features/recommendations/domain/daily_recommendation_engine.dart';
import 'package:codeorbit/features/recommendations/presentation/controllers/daily_recommendation_controller.dart';
import 'package:codeorbit/features/reminders/data/reminder_preferences_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// Dashboard card presenting today's deterministic, explained daily problem
/// recommendation backed strictly by the cached real LeetCode problem catalog
/// and verified against real practice history (no manual Mark as Solved).
class DailyRecommendationCard extends ConsumerWidget {
  const DailyRecommendationCard({super.key});

  Color _diffColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return AppColors.easy;
      case 'hard':
        return AppColors.hard;
      default:
        return AppColors.medium;
    }
  }

  Future<void> _openUrl(BuildContext context, String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null ||
        !(uri.scheme == 'https' || uri.scheme == 'http') ||
        uri.host.isEmpty) {
      if (context.mounted) {
        AppSnackbar.showError(context, 'Invalid problem link.');
      }
      return;
    }
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        AppSnackbar.showError(context, 'Could not open external browser.');
      }
    } catch (_) {
      if (context.mounted) {
        AppSnackbar.showError(context, 'Could not open external browser.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recState = ref.watch(dailyRecommendationProvider);
    final controller = ref.read(dailyRecommendationProvider.notifier);
    final reminderPrefs =
        ref.watch(reminderPreferencesStreamProvider).valueOrNull ??
            const ReminderPreferencesModel();
    final reminderText = reminderPrefs.dailyFocusEnabled
        ? reminderPrefs.formattedDailyTime
        : 'Off';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md16),
      borderColor: recState.isPickCompleted
          ? AppColors.easy.withValues(alpha: 0.45)
          : AppColors.primary.withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Daily Focus',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.tune_rounded, size: 18),
                tooltip: 'Recommendation preferences',
                color: AppColors.darkTextSecondary,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                onPressed: () => _showPreferencesSheet(
                  context,
                  recState.prefs,
                  controller.updatePreferences,
                ),
              ),
              IconButton(
                icon: recState.isSyncingCatalog
                    ? const OrbitLoader(size: 16)
                    : const Icon(Icons.sync_rounded, size: 18),
                tooltip: 'Sync problem catalog',
                color: AppColors.primary,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                onPressed:
                    recState.isSyncingCatalog ? null : controller.syncCatalog,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm8),
          if (recState.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm8),
                child: OrbitLoader(size: 28),
              ),
            )
          else if (recState.catalogCount == 0) ...[
            Text(
              recState.errorMessage ??
                  'No local problem catalog cached yet. Sync real LeetCode problems when online to unlock daily picks.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm8),
            AppButton(
              text: recState.isSyncingCatalog ? 'Syncing...' : 'Sync Catalog',
              variant: AppButtonVariant.secondary,
              isLoading: recState.isSyncingCatalog,
              isFullWidth: false,
              icon: Icons.cloud_download_outlined,
              onPressed:
                  recState.isSyncingCatalog ? null : controller.syncCatalog,
            ),
          ] else if (recState.pick == null) ...[
            Text(
              'All cached problems matching your filter are already solved.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm8),
            AppButton(
              text: 'Customize Filters',
              variant: AppButtonVariant.secondary,
              isFullWidth: false,
              onPressed: () => _showPreferencesSheet(
                context,
                recState.prefs,
                controller.updatePreferences,
              ),
            ),
          ] else ...[
            _PickBody(
              pick: recState.pick!,
              diffColor: _diffColor(recState.pick!.item.difficulty),
              isCompleted: recState.isPickCompleted,
              dailyTargetLabel: recState.dailyTargetLabel,
              reminderTimeLabel: reminderText,
              onReminderTap: () => context.push('/settings/reminders'),
              errorMessage: recState.errorMessage,
              onStart: () async {
                await controller.recordStarted();
                if (context.mounted) {
                  AppSnackbar.showSuccess(
                    context,
                    'Opening ${recState.pick!.item.title}. Status updates automatically when verified.',
                  );
                }
                if (context.mounted) {
                  await _openUrl(context, recState.pick!.item.url);
                }
              },
              onSkip: controller.skipCurrent,
              onViewProblem: () => _openUrl(context, recState.pick!.item.url),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showPreferencesSheet(
    BuildContext context,
    RecommendationPreferences initial,
    Future<void> Function(RecommendationPreferences) onSave,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RecommendationPreferencesSheet(
        initial: initial,
        onSave: onSave,
      ),
    );
  }
}

class _PickBody extends StatelessWidget {
  const _PickBody({
    required this.pick,
    required this.diffColor,
    required this.isCompleted,
    required this.dailyTargetLabel,
    required this.reminderTimeLabel,
    required this.onReminderTap,
    required this.onStart,
    required this.onSkip,
    required this.onViewProblem,
    this.errorMessage,
  });

  final DailyRecommendationPick pick;
  final Color diffColor;
  final bool isCompleted;
  final String dailyTargetLabel;
  final String reminderTimeLabel;
  final VoidCallback onReminderTap;
  final String? errorMessage;
  final Future<void> Function() onStart;
  final Future<void> Function() onSkip;
  final Future<void> Function() onViewProblem;

  @override
  Widget build(BuildContext context) {
    final prefix =
        pick.item.frontendId.isNotEmpty ? '${pick.item.frontendId}. ' : '';
    final statusColor = isCompleted ? AppColors.easy : AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '$prefix${pick.item.title}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.headingSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.16),
                borderRadius: AppRadii.pillRadius,
                border: Border.all(color: statusColor.withValues(alpha: 0.48)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isCompleted
                        ? Icons.verified_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 12,
                    color: statusColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isCompleted ? 'Completed' : 'Pending',
                    style: AppTypography.labelSmall.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: diffColor.withValues(alpha: 0.16),
                borderRadius: AppRadii.pillRadius,
                border: Border.all(color: diffColor.withValues(alpha: 0.45)),
              ),
              child: Text(
                pick.item.difficulty,
                style: AppTypography.labelSmall.copyWith(
                  color: diffColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.darkSurfaceHigh,
                borderRadius: AppRadii.pillRadius,
                border: Border.all(color: AppColors.darkBorderSubtle),
              ),
              child: Text(
                pick.item.platform,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final topic in pick.topics.take(2))
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.darkSurfaceHigh,
                  borderRadius: AppRadii.pillRadius,
                  border: Border.all(color: AppColors.darkBorderSubtle),
                ),
                child: Text(
                  topic,
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: 11,
                    color: AppColors.darkTextSecondary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.flag_outlined,
                  size: 13,
                  color: AppColors.darkTextTertiary,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Target: $dailyTargetLabel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 11.5,
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: onReminderTap,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.notifications_active_outlined,
                      size: 13,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Reminder: $reminderTimeLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 11.5,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onViewProblem,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                const Icon(
                  Icons.link_rounded,
                  size: 13,
                  color: AppColors.darkTextTertiary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    pick.item.url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.codeSmall.copyWith(
                      fontSize: 11,
                      color: AppColors.darkTextTertiary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Why: ${pick.breakdown.reason}',
          style: AppTypography.bodySmall.copyWith(
            fontSize: 12,
            color: AppColors.darkTextSecondary,
          ),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 4),
          Text(
            errorMessage!,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 11,
              color: AppColors.error,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AppButton(
              text: isCompleted ? 'Review Problem' : 'Start Practicing',
              isFullWidth: false,
              icon: isCompleted
                  ? Icons.open_in_new_rounded
                  : Icons.play_arrow_rounded,
              onPressed: onStart,
            ),
            AppButton(
              text: 'View Problem',
              variant: AppButtonVariant.secondary,
              isFullWidth: false,
              icon: Icons.open_in_new_rounded,
              onPressed: onViewProblem,
            ),
            AppButton(
              text: 'Skip',
              variant: AppButtonVariant.text,
              isFullWidth: false,
              foregroundColor: AppColors.darkTextSecondary,
              onPressed: onSkip,
            ),
          ],
        ),
      ],
    );
  }
}

class _RecommendationPreferencesSheet extends StatefulWidget {
  const _RecommendationPreferencesSheet({
    required this.initial,
    required this.onSave,
  });

  final RecommendationPreferences initial;
  final Future<void> Function(RecommendationPreferences) onSave;

  @override
  State<_RecommendationPreferencesSheet> createState() =>
      _RecommendationPreferencesSheetState();
}

class _RecommendationPreferencesSheetState
    extends State<_RecommendationPreferencesSheet> {
  late String _difficulty;
  late String _skillLevel;
  late String _goal;
  late Set<String> _topics;
  late bool _allowRevision;

  @override
  void initState() {
    super.initState();
    _difficulty = widget.initial.preferredDifficulty;
    _skillLevel = widget.initial.skillLevel;
    _goal = widget.initial.goal;
    _topics = widget.initial.preferredTopics.toSet();
    _allowRevision = widget.initial.allowRevision;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Daily Focus Preferences',
              style: AppTypography.headingSmall.copyWith(
                color: AppColors.darkTextPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md12),
            Text(
              'Difficulty',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final diff in const ['Any', 'Easy', 'Medium', 'Hard'])
                  ChoiceChip(
                    label: Text(diff),
                    selected: _difficulty == diff,
                    onSelected: (_) => setState(() => _difficulty = diff),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md12),
            Text(
              'Skill Level',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final lvl in const [
                  ('auto', 'Auto'),
                  ('beginner', 'Beginner'),
                  ('intermediate', 'Intermediate'),
                  ('advanced', 'Advanced'),
                ])
                  ChoiceChip(
                    label: Text(lvl.$2),
                    selected: _skillLevel == lvl.$1,
                    onSelected: (_) => setState(() => _skillLevel = lvl.$1),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md12),
            Text(
              'Goal',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final g in const [
                  ('interview', 'Interview'),
                  ('consistency', 'Consistency'),
                  ('speed', 'Speed'),
                ])
                  ChoiceChip(
                    label: Text(g.$2),
                    selected: _goal == g.$1,
                    onSelected: (_) => setState(() => _goal = g.$1),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md12),
            Text(
              'Preferred Topics',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final topic in ProblemTopic.values.take(10))
                  FilterChip(
                    label: Text(topic.displayName),
                    selected: _topics.contains(topic.displayName),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _topics.add(topic.displayName);
                        } else {
                          _topics.remove(topic.displayName);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Allow revision practice',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
              subtitle: Text(
                'Include already-solved problems when scoring picks',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
              value: _allowRevision,
              onChanged: (v) => setState(() => _allowRevision = v),
            ),
            const SizedBox(height: AppSpacing.md12),
            AppButton(
              text: 'Save Preferences',
              onPressed: () async {
                await widget.onSave(
                  RecommendationPreferences(
                    preferredDifficulty: _difficulty,
                    preferredTopics: _topics.toList(),
                    skillLevel: _skillLevel,
                    goal: _goal,
                    allowRevision: _allowRevision,
                  ),
                );
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
