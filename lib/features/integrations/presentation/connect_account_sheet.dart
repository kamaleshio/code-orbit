import 'dart:async';

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_loaders.dart';
import 'package:codeorbit/core/widgets/thinking_orb.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_export_import_dialog.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ConnectAccountSheet extends ConsumerStatefulWidget {
  const ConnectAccountSheet({
    super.key,
    required this.platform,
    required this.displayName,
  });

  final String platform;
  final String displayName;

  @override
  ConsumerState<ConnectAccountSheet> createState() =>
      _ConnectAccountSheetState();
}

class _ConnectAccountSheetState extends ConsumerState<ConnectAccountSheet> {
  final _controller = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  SyncProgress? _progress;
  ({int count, int ms, String? summaryText})? _completedResult;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handlePublicHandleConnect() async {
    if (_isLoading) return;
    final username = _controller.text.trim();
    if (username.isEmpty) {
      setState(() => _errorMessage = 'Please enter your handle');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _progress = null;
      _completedResult = null;
    });

    try {
      final engine = ref.read(syncEngineProvider);
      final result = await engine
          .connectAndInitialImport(
            platform: widget.platform,
            username: username,
            mode: 'public',
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          )
          .timeout(const Duration(seconds: 45));

      if (!mounted) return;

      if (result.success) {
        setState(() {
          _isLoading = false;
          _completedResult = (
            count: result.importedCount,
            ms: result.durationMs,
            summaryText: null,
          );
        });
        ref.invalidate(connectedAccountsStreamProvider);
        ref.invalidate(allActivitiesStreamProvider);
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = result.error ?? 'Failed to connect account';
        });
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Request timed out after 15 seconds. Please try again.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = LeetCodeErrorMapper.toFriendlyMessage(e);
      });
    }
  }

  Future<void> _handleLeetCodeGitHubSync(
    String owner,
    String repo,
    String branch,
  ) async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _progress = null;
      _completedResult = null;
    });

    try {
      final engine = ref.read(syncEngineProvider);
      final res = await engine.connectLeetCodeViaGitHub(
        owner: owner,
        repo: repo,
        branch: branch,
        forceFullSync: true,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );

      if (!mounted) return;
      ref.invalidate(connectedAccountsStreamProvider);
      ref.invalidate(allActivitiesStreamProvider);

      if (res.success) {
        setState(() {
          _isLoading = false;
          _completedResult = (
            count: res.importedCount,
            ms: res.durationMs,
            summaryText: res.error,
          );
        });
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage =
              res.error ?? 'Could not import LeetCode solutions from GitHub.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = LeetCodeErrorMapper.toFriendlyMessage(e);
      });
    }
  }

  Future<void> _handleLeetCodeManual() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final res =
        await ref.read(syncEngineProvider).enableManualLeetCodeTracking();
    if (!mounted) return;
    ref.invalidate(connectedAccountsStreamProvider);
    setState(() {
      _isLoading = false;
      if (res.success) {
        _completedResult = (
          count: 0,
          ms: 0,
          summaryText:
              'Manual LeetCode tracking enabled. You can log solves or import an export anytime.',
        );
      } else {
        _errorMessage = res.error ?? 'Could not enable manual tracking.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLeetCode = widget.platform.toLowerCase() == 'leetcode';
    final ghUser = ref.watch(gitHubUserFutureProvider).valueOrNull;
    final repoSettings = ref.watch(repoSettingsStreamProvider).valueOrNull;
    final hasGitHubRepo = ghUser != null &&
        repoSettings != null &&
        repoSettings.repoOwner.trim().isNotEmpty &&
        repoSettings.repoName.trim().isNotEmpty;

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.lg24,
        right: AppSpacing.lg24,
        top: AppSpacing.lg24,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl32,
      ),
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadii.card20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Connect ${widget.displayName}',
                  style: AppTypography.headingMedium.copyWith(
                    color: AppColors.darkTextPrimary,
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
            const SizedBox(height: AppSpacing.sm8),
            Text(
              isLeetCode
                  ? 'LeetCode does not offer a public OAuth API. CodeOrbit imports full solve history via your authorized GitHub repository, an offline JSON/CSV export, or manual logging.'
                  : 'Enter your public ${widget.displayName} handle to import your solved problems, streaks, and stats.',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg24),
            if (_completedResult != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md16),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: AppRadii.mdBorder,
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.success,
                      size: 36,
                    ),
                    const SizedBox(height: AppSpacing.xs4),
                    Text(
                      'Connected Successfully!',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.darkTextPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs4),
                    Text(
                      _completedResult!.summaryText ??
                          'Imported ${_completedResult!.count} solves in ${_completedResult!.ms} ms',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg24),
              AppButton(
                text: 'Done',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ] else if (_isLoading) ...[
              OrbitProgressLoader(
                message: _progress?.message ??
                    'Connecting to ${widget.displayName}...',
                processed: (_progress != null && _progress!.totalItems > 0)
                    ? _progress!.itemsProcessed
                    : null,
                total: (_progress != null && _progress!.totalItems > 0)
                    ? _progress!.totalItems
                    : null,
                orbState: (_progress?.stage == 'validating')
                    ? ThinkingOrbState.connecting
                    : ThinkingOrbState.searching,
              ),
              if (isLeetCode) ...[
                const SizedBox(height: AppSpacing.md12),
                AppButton(
                  text: 'Cancel Sync',
                  variant: AppButtonVariant.text,
                  onPressed: () =>
                      ref.read(syncEngineProvider).cancelSync('leetcode'),
                ),
              ],
            ] else if (isLeetCode) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md16),
                decoration: BoxDecoration(
                  color: AppColors.darkBackground,
                  borderRadius: AppRadii.mdBorder,
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.xs4),
                        Expanded(
                          child: Text(
                            'GitHub OAuth Solution Sync',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.darkTextPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs4),
                    Text(
                      hasGitHubRepo
                          ? 'Ready to sync LeetCode solutions from ${repoSettings.repoOwner}/${repoSettings.repoName} (@${ghUser.login}).'
                          : 'Sign in with GitHub Device Flow and select your LeetSync or solution repository to import full code, notes, and solve dates.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm8),
                Text(
                  _errorMessage!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md16),
              AppButton(
                text: hasGitHubRepo
                    ? 'Connect & Sync from GitHub'
                    : 'Authorize GitHub OAuth & Pick Repo',
                icon: Icons.sync_rounded,
                onPressed: hasGitHubRepo
                    ? () => _handleLeetCodeGitHubSync(
                          repoSettings.repoOwner,
                          repoSettings.repoName,
                          repoSettings.defaultBranch,
                        )
                    : () {
                        Navigator.of(context).pop();
                        context.push('/settings/github-repo');
                      },
              ),
              const SizedBox(height: AppSpacing.sm8),
              AppButton(
                text: 'Import JSON / CSV Export',
                variant: AppButtonVariant.outlined,
                icon: Icons.upload_file_rounded,
                onPressed: () {
                  Navigator.of(context).pop();
                  showDialog<bool>(
                    context: context,
                    builder: (_) => const LeetCodeExportImportDialog(),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm8),
              AppButton(
                text: 'Use Manual Tracking Only',
                variant: AppButtonVariant.text,
                icon: Icons.edit_note_rounded,
                onPressed: _handleLeetCodeManual,
              ),
            ] else ...[
              TextField(
                controller: _controller,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
                decoration: InputDecoration(
                  hintText: '${widget.displayName} Username / Handle',
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    color: AppColors.darkTextTertiary,
                  ),
                  filled: true,
                  fillColor: AppColors.darkBackground,
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.mdBorder,
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadii.mdBorder,
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadii.mdBorder,
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: AppColors.darkTextSecondary,
                  ),
                ),
                autofocus: true,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm8),
                Text(
                  _errorMessage!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg24),
              AppButton(
                text: _errorMessage != null ? 'Retry' : 'Connect & Import',
                isLoading: _isLoading,
                onPressed: _handlePublicHandleConnect,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
