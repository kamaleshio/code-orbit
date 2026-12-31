import 'dart:io';

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_export_importer.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Offline import dialog allowing users to import a LeetCode JSON/CSV export
/// via pasted content or local device file path without sharing session credentials.
class LeetCodeExportImportDialog extends ConsumerStatefulWidget {
  const LeetCodeExportImportDialog({super.key});

  @override
  ConsumerState<LeetCodeExportImportDialog> createState() =>
      _LeetCodeExportImportDialogState();
}

class _LeetCodeExportImportDialogState
    extends ConsumerState<LeetCodeExportImportDialog> {
  final _contentController = TextEditingController();
  final _pathController = TextEditingController();
  bool _isImporting = false;
  String? _error;

  @override
  void dispose() {
    _contentController.dispose();
    _pathController.dispose();
    super.dispose();
  }

  Future<void> _runImport() async {
    if (_isImporting) return;
    final path = _pathController.text.trim();
    final content = _contentController.text.trim();
    if (path.isEmpty && content.isEmpty) {
      setState(() {
        _error = 'Paste LeetCode JSON/CSV export text or provide a file path.';
      });
      return;
    }

    setState(() {
      _isImporting = true;
      _error = null;
    });

    try {
      final db = ref.read(databaseProvider);
      final importer = LeetCodeExportImporter(db: db);
      final res = path.isNotEmpty
          ? await importer.importFromFile(
              File(path),
              updateConnectedAccount: true,
            )
          : await importer.importFromRawContent(
              content,
              updateConnectedAccount: true,
            );

      if (!mounted) return;
      if (!res.success) {
        setState(() {
          _isImporting = false;
          _error = res.error ?? 'Could not import export.';
        });
        return;
      }

      final lc = await db.connectedAccountDao.getAccountByPlatform('leetcode');
      if (lc != null) {
        await ref
            .read(leetCodeImportPreferencesProvider.notifier)
            .markFullImportUsed(
              username: lc.username,
              method: 'leetcode_export',
            );
      }
      ref.invalidate(allActivitiesStreamProvider);
      ref.invalidate(connectedAccountsStreamProvider);
      ref.invalidate(rewardsProvider);
      ref.invalidate(stonesSnapshotProvider);
      await ref.read(pagedActivitiesProvider.notifier).loadFirstPage();

      if (!mounted) return;
      Navigator.of(context).pop(true);
      AppSnackbar.showSuccess(
        context,
        'Imported ${res.importedCount} new, updated ${res.updatedCount} (${res.withCodeCount} with code).',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isImporting = false;
        _error = 'Failed to parse export content cleanly.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.cardRadius,
        side: BorderSide(color: AppColors.darkBorder),
      ),
      insetPadding: const EdgeInsets.all(AppSpacing.md16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Import LeetCode Export (JSON / CSV)',
                      style: AppTypography.headingMedium.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.darkTextSecondary,
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs4),
              Text(
                'Imports accepted submissions, timestamps, languages, and code offline. Existing manual notes and edits are never overwritten.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              TextField(
                controller: _pathController,
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Local file path (.json or .csv, optional)',
                  hintText: '/storage/emulated/0/Download/leetcode_export.json',
                  filled: true,
                  fillColor: AppColors.darkBackground,
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.mdBorder,
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md12),
              TextField(
                controller: _contentController,
                minLines: 4,
                maxLines: 8,
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Or paste JSON / CSV export content',
                  alignLabelWithHint: true,
                  hintText:
                      '[{"titleSlug":"two-sum","lang":"python3","code":"..."}]',
                  filled: true,
                  fillColor: AppColors.darkBackground,
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.mdBorder,
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm8),
                Text(
                  _error!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg24),
              if (_isImporting)
                const Center(child: OrbitLoader(size: 40))
              else
                AppButton(
                  text: 'Import Accepted Solves',
                  icon: Icons.upload_file_rounded,
                  onPressed: _runImport,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
