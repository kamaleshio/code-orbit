import 'dart:async';

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_login_webview.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_manual_cookie_dialog.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  ({int count, int ms})? _completedResult;
  String _selectedMode = 'public'; // 'public' or 'authenticated'

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleConnect() async {
    if (_isLoading) return;
    final username = _controller.text.trim();
    if (username.isEmpty) {
      setState(() => _errorMessage = 'Please enter your username');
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
            mode: _selectedMode,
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
          );
        });
        ref.invalidate(connectedAccountsStreamProvider);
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
        _errorMessage =
            'Request timed out after 15 seconds. Please try again.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = LeetCodeErrorMapper.toFriendlyMessage(e);
      });
    }
  }

  void _openLeetCodeWebView() {
    Navigator.of(context).pop();
    Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => const LeetCodeLoginWebView(),
      ),
    );
  }

  void _openLeetCodeManualDialog() {
    Navigator.of(context).pop();
    showDialog<bool>(
      context: context,
      builder: (context) => const LeetCodeManualCookieDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLeetCode = widget.platform.toLowerCase() == 'leetcode';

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
                  icon: const Icon(Icons.close,
                      color: AppColors.darkTextSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm8),
            Text(
              isLeetCode
                  ? 'Choose connection mode to import your solved problems, stats, and code.'
                  : 'Enter your public ${widget.displayName} handle to import your solved problems, streaks, and stats.',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            if (isLeetCode) ...[
              const SizedBox(height: AppSpacing.md16),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.darkBackground,
                  borderRadius: AppRadii.mdBorder,
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedMode = 'public'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm8,
                          ),
                          decoration: BoxDecoration(
                            color: _selectedMode == 'public'
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: AppRadii.mdBorder,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Public Profile',
                            style: AppTypography.labelMedium.copyWith(
                              color: _selectedMode == 'public'
                                  ? Colors.white
                                  : AppColors.darkTextSecondary,
                              fontWeight: _selectedMode == 'public'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedMode = 'authenticated'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm8,
                          ),
                          decoration: BoxDecoration(
                            color: _selectedMode == 'authenticated'
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: AppRadii.mdBorder,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Session Token',
                            style: AppTypography.labelMedium.copyWith(
                              color: _selectedMode == 'authenticated'
                                  ? Colors.white
                                  : AppColors.darkTextSecondary,
                              fontWeight: _selectedMode == 'authenticated'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
                      'Imported ${_completedResult!.count} solves in ${_completedResult!.ms} ms',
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
              Center(
                child: Column(
                  children: [
                    const OrbitLoader(size: 64),
                    const SizedBox(height: AppSpacing.md16),
                    Text(
                      _progress?.message ??
                          'Connecting to ${widget.displayName}...',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_progress != null && _progress!.totalItems > 0) ...[
                      const SizedBox(height: AppSpacing.xs4),
                      Text(
                        '${_progress!.itemsProcessed} / ${_progress!.totalItems}',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ] else if (isLeetCode && _selectedMode == 'authenticated') ...[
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
                        const Icon(Icons.verified,
                            color: AppColors.accent, size: 20),
                        const SizedBox(width: AppSpacing.xs4),
                        Text(
                          'Full History & Code Sync',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.darkTextPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs4),
                    Text(
                      'Unlocks full submission history, raw source code, percentiles, and automatic GitHub pushes. Session tokens stay securely on-device.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              AppButton(
                text: 'Sign In via In-App Browser',
                onPressed: _openLeetCodeWebView,
              ),
              const SizedBox(height: AppSpacing.sm8),
              AppButton(
                text: 'Enter Session Cookie Manually',
                variant: AppButtonVariant.outlined,
                onPressed: _openLeetCodeManualDialog,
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
                onPressed: _handleConnect,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
