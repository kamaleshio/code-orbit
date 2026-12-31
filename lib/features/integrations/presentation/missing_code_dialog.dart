import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_sync_summary.dart';
import 'package:codeorbit/features/integrations/domain/leetcode_uri_validator.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_export_import_dialog.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// Displays LeetCode problems whose metadata/solve record is saved in the DB
/// while source code is missing, offering explicit recovery actions:
/// - Add code manually (never fabricating code)
/// - Import from JSON/CSV file
/// - Sync from connected GitHub repository
class MissingCodeDialog extends ConsumerStatefulWidget {
  const MissingCodeDialog({super.key});

  @override
  ConsumerState<MissingCodeDialog> createState() => _MissingCodeDialogState();
}

class _MissingCodeDialogState extends ConsumerState<MissingCodeDialog> {
  Future<void> _openExternalProblem(String? rawUrl, String? slug) async {
    final uri = LeetCodeUriValidator.resolveSafeProblemUri(
      rawUrl,
      slug ?? '',
    );
    if (LeetCodeUriValidator.isTrustedLeetCodeUri(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _promptManualCode(ActivityEntry entry) async {
    final langCtrl = TextEditingController(text: entry.language ?? 'python3');
    final codeCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Add Code: ${entry.title}',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: langCtrl,
                decoration: const InputDecoration(labelText: 'Language'),
              ),
              const SizedBox(height: AppSpacing.sm8),
              TextField(
                controller: codeCtrl,
                minLines: 6,
                maxLines: 12,
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
                decoration: const InputDecoration(
                  labelText: 'Solution Source Code',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          AppButton(
            text: 'Cancel',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            text: 'Save Code',
            isFullWidth: false,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if ((saved ?? false) && codeCtrl.text.trim().isNotEmpty) {
      final code = codeCtrl.text;
      final lang =
          langCtrl.text.trim().isEmpty ? 'unknown' : langCtrl.text.trim();
      final db = ref.read(databaseProvider);
      await db.activityDao.updateActivity(
        ActivitiesCompanion(
          id: Value(entry.id),
          language: Value(lang),
          solutionCode: Value(code),
          githubSyncState: entry.githubSyncState == 'synced'
              ? const Value.absent()
              : const Value('pending'),
        ),
      );
      await ref.read(codeOrbitRepositoryProvider).upsertProblemAndSolve(
            platform: entry.platform,
            platformProblemId: entry.externalId ?? entry.slug ?? entry.id,
            titleSlug: entry.slug ?? entry.id,
            title: entry.title,
            difficulty: entry.difficulty,
            url: entry.problemUrl,
            solvedAt: entry.solvedAt ?? entry.completionDate,
            language: lang,
            code: code,
            notes: entry.notes,
            isManualEdit: true,
          );
      ref.invalidate(allActivitiesStreamProvider);
      await ref.read(pagedActivitiesProvider.notifier).loadFirstPage();
      if (mounted) {
        AppSnackbar.showSuccess(
          context,
          'Saved manual solution for ${entry.title}.',
        );
      }
    }

    langCtrl.dispose();
    codeCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activities =
        ref.watch(allActivitiesStreamProvider).valueOrNull ?? const [];
    final accounts =
        ref.watch(connectedAccountsStreamProvider).valueOrNull ?? const [];
    final lcAccount = accounts
        .where((a) => a.platform.toLowerCase() == 'leetcode')
        .firstOrNull;
    final summary = LeetCodeSyncSummary.fromDatabaseRows(
      activities: activities,
      account: lcAccount,
    );
    final missing = summary.missingCodeActivities;

    return Dialog(
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.cardRadius,
        side: BorderSide(color: AppColors.darkBorder),
      ),
      insetPadding: const EdgeInsets.all(AppSpacing.md16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.code_off_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.sm8),
                  Expanded(
                    child: Text(
                      'Problems Missing Source Code (${missing.length})',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.darkTextSecondary,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs4),
              Text(
                'Each problem record is already saved. Only its submission source code is missing because LeetCode does not expose code via public APIs.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md12),
              Wrap(
                spacing: AppSpacing.sm8,
                runSpacing: AppSpacing.sm8,
                children: [
                  AppButton(
                    text: 'Import from file',
                    variant: AppButtonVariant.outlined,
                    isFullWidth: false,
                    icon: Icons.upload_file_rounded,
                    onPressed: () async {
                      await showDialog<bool>(
                        context: context,
                        builder: (_) => const LeetCodeExportImportDialog(),
                      );
                    },
                  ),
                  AppButton(
                    text: 'Sync from GitHub',
                    variant: AppButtonVariant.outlined,
                    isFullWidth: false,
                    icon: Icons.sync_rounded,
                    onPressed: () async {
                      final repoSettings =
                          ref.read(repoSettingsStreamProvider).valueOrNull;
                      if (lcAccount?.mode == 'github_oauth' &&
                          repoSettings != null &&
                          repoSettings.repoOwner.isNotEmpty &&
                          repoSettings.repoName.isNotEmpty) {
                        await ref
                            .read(backgroundImportProvider.notifier)
                            .syncLeetCodeViaGitHub(
                              owner: repoSettings.repoOwner,
                              repo: repoSettings.repoName,
                              branch: repoSettings.defaultBranch,
                            );
                      } else {
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                        unawaited(context.push('/settings/github-repo'));
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md12),
              Expanded(
                child: missing.isEmpty
                    ? Center(
                        child: Text(
                          'All imported LeetCode problems have source code saved!',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: missing.length,
                        separatorBuilder: (_, __) => const Divider(
                          color: AppColors.darkBorder,
                          height: 16,
                        ),
                        itemBuilder: (context, index) {
                          final item = missing[index];
                          return Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: AppTypography.labelLarge.copyWith(
                                        color: AppColors.darkTextPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.difficulty} • Tap to open link',
                                      style: AppTypography.codeSmall.copyWith(
                                        color: AppColors.darkTextTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Open problem link',
                                icon: const Icon(
                                  Icons.open_in_new_rounded,
                                  size: 18,
                                  color: AppColors.darkTextSecondary,
                                ),
                                onPressed: () => _openExternalProblem(
                                  item.problemUrl,
                                  item.slug,
                                ),
                              ),
                              AppButton(
                                text: 'Add code',
                                variant: AppButtonVariant.text,
                                isFullWidth: false,
                                foregroundColor: AppColors.primary,
                                onPressed: () => _promptManualCode(item),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
