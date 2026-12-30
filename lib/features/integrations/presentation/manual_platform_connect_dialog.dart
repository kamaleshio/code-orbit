import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/url_validator.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/platform_logo.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Dialog for connecting and verifying CodeChef or HackerRank handles,
/// fetching real public profile stats/recent solves when reachable, and falling back
/// honestly to `Verification pending` when offline.
class ManualPlatformConnectDialog extends ConsumerStatefulWidget {
  const ManualPlatformConnectDialog({
    super.key,
    required this.platform,
    required this.displayName,
    this.existingAccount,
  });

  final String platform;
  final String displayName;
  final ConnectedAccountEntry? existingAccount;

  static String? profileUrlFor(String platform, String username) {
    final clean = Uri.encodeComponent(username.trim());
    if (clean.isEmpty) return null;
    return switch (platform.trim().toLowerCase()) {
      'codechef' => 'https://www.codechef.com/users/$clean',
      'hackerrank' => 'https://www.hackerrank.com/profile/$clean',
      _ => null,
    };
  }

  static Future<void> show(
    BuildContext context, {
    required String platform,
    required String displayName,
    ConnectedAccountEntry? existingAccount,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => ManualPlatformConnectDialog(
        platform: platform,
        displayName: displayName,
        existingAccount: existingAccount,
      ),
    );
  }

  @override
  ConsumerState<ManualPlatformConnectDialog> createState() =>
      _ManualPlatformConnectDialogState();
}

class _ManualPlatformConnectDialogState
    extends ConsumerState<ManualPlatformConnectDialog> {
  late final TextEditingController _controller;
  bool _saving = false;
  String? _error;
  bool _allowOfflineSave = false;

  @override
  void initState() {
    super.initState();
    _controller =
        TextEditingController(text: widget.existingAccount?.username ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _verifyAndConnect() async {
    if (_saving) return;
    final cleanHandle = _controller.text.trim();
    if (!RegExp(r'^[a-zA-Z0-9_.\-]{2,40}$').hasMatch(cleanHandle)) {
      setState(() {
        _error =
            'Enter a valid handle (2–40 characters: letters, numbers, _, ., -).';
        _allowOfflineSave = false;
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
      _allowOfflineSave = false;
    });

    try {
      final res = await ref
          .read(syncEngineProvider)
          .connectAndInitialImport(
            platform: widget.platform,
            username: cleanHandle,
            mode: 'partial',
          )
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;
      if (res.success) {
        ref.invalidate(connectedAccountsStreamProvider);
        ref.invalidate(platformMetadataProvider(widget.platform));
        Navigator.of(context).pop();
        AppSnackbar.showSuccess(
          context,
          '${widget.displayName} verified (@$cleanHandle).${res.importedCount > 0 ? ' +${res.importedCount} recent solves synced.' : ''}',
        );
      } else {
        setState(() {
          _saving = false;
          _error = res.error ?? 'Could not verify profile right now.';
          _allowOfflineSave =
              !(res.error ?? '').toLowerCase().contains('not found');
        });
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Request timed out. Check your connection or save pending.';
        _allowOfflineSave = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Network error while verifying ${widget.displayName} profile.';
        _allowOfflineSave = true;
      });
    }
  }

  Future<void> _savePendingOffline() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final res = await ref.read(syncEngineProvider).connectManualProfile(
          platform: widget.platform,
          username: _controller.text,
          status: 'verification_pending',
          statusNote:
              'Handle saved offline; verify when connected to the internet.',
        );
    if (!mounted) return;
    if (res.success) {
      ref.invalidate(connectedAccountsStreamProvider);
      Navigator.of(context).pop();
      AppSnackbar.showInfo(
        context,
        '${widget.displayName} handle saved (Verification pending).',
      );
    } else {
      setState(() {
        _saving = false;
        _error = res.error;
      });
    }
  }

  Future<void> _disconnect() async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref.read(syncEngineProvider).disconnectAccount(
          platform: widget.platform,
          deleteImportedData: false,
        );
    if (!mounted) return;
    ref.invalidate(connectedAccountsStreamProvider);
    Navigator.of(context).pop();
    AppSnackbar.showInfo(context, 'Disconnected ${widget.displayName}.');
  }

  @override
  Widget build(BuildContext context) {
    final isLinked = widget.existingAccount != null;
    final currentHandle = widget.existingAccount?.username ?? '';
    final profileUrl = ManualPlatformConnectDialog.profileUrlFor(
      widget.platform,
      currentHandle,
    );
    final isCodeChef = widget.platform.toLowerCase() == 'codechef';

    return AlertDialog(
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.cardRadius,
        side: BorderSide(color: AppColors.darkBorder),
      ),
      title: Row(
        children: [
          PlatformLogo(platform: widget.platform, size: 22, boxSize: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isLinked
                  ? 'Manage ${widget.displayName}'
                  : 'Connect ${widget.displayName}',
              style: AppTypography.headingMedium.copyWith(
                color: AppColors.darkTextPrimary,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.darkBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.darkBorderSubtle),
              ),
              child: Text(
                isCodeChef
                    ? 'Verifies your public CodeChef profile, rating/stars & total solved count. Because CodeChef restricts full submission history APIs, log individual problem solves manually.'
                    : 'Verifies your public HackerRank profile, badges & recent public challenges. Full lifetime submissions and code require manual logging.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md12),
            TextField(
              controller: _controller,
              enabled: !_saving,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.darkTextPrimary,
              ),
              decoration: InputDecoration(
                labelText: '${widget.displayName} username',
                hintText: 'e.g. your_handle',
                errorText: _error,
                filled: true,
                fillColor: AppColors.darkSurfaceHigh,
                border: const OutlineInputBorder(
                  borderRadius: AppRadii.inputRadius,
                ),
              ),
              onChanged: (_) {
                if (_error != null || _allowOfflineSave) {
                  setState(() {
                    _error = null;
                    _allowOfflineSave = false;
                  });
                }
              },
            ),
            if (_allowOfflineSave) ...[
              const SizedBox(height: AppSpacing.sm8),
              AppButton(
                text: 'Save offline (Verification pending)',
                variant: AppButtonVariant.outlined,
                isLoading: _saving,
                onPressed: _saving ? null : _savePendingOffline,
              ),
            ],
            if (isLinked) ...[
              const SizedBox(height: AppSpacing.md12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (profileUrl != null)
                    AppButton(
                      text: 'Open Profile',
                      variant: AppButtonVariant.outlined,
                      isFullWidth: false,
                      icon: Icons.open_in_new_rounded,
                      onPressed: () =>
                          UrlValidator.launchWebUrl(context, profileUrl),
                    ),
                  AppButton(
                    text: 'Log Solve',
                    variant: AppButtonVariant.outlined,
                    isFullWidth: false,
                    icon: Icons.add_rounded,
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.push('/activity/add');
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (isLinked)
          AppButton(
            text: 'Disconnect',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.error,
            onPressed: _saving ? null : _disconnect,
          ),
        AppButton(
          text: 'Cancel',
          variant: AppButtonVariant.text,
          isFullWidth: false,
          foregroundColor: AppColors.darkTextSecondary,
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
        AppButton(
          text: isLinked ? 'Verify & Update' : 'Verify & Connect',
          isFullWidth: false,
          isLoading: _saving,
          onPressed: _saving ? null : _verifyAndConnect,
        ),
      ],
    );
  }
}
