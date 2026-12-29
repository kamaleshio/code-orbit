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

/// Dialog for linking or managing platforms without public submission sync APIs
/// (CodeChef, HackerRank) transparently with manual solve logging.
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

  Future<void> _saveHandle() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final res = await ref.read(syncEngineProvider).connectManualProfile(
          platform: widget.platform,
          username: _controller.text,
        );
    if (!mounted) return;
    if (res.success) {
      ref.invalidate(connectedAccountsStreamProvider);
      Navigator.of(context).pop();
      AppSnackbar.showSuccess(
        context,
        '${widget.displayName} profile linked (@${_controller.text.trim()}).',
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
        widget.platform, currentHandle);

    return AlertDialog(
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.cardRadius,
        side: BorderSide(color: AppColors.darkBorder),
      ),
      title: Row(
        children: [
          PlatformLogo(platform: widget.platform, size: 18, boxSize: 32),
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
                '${widget.displayName} does not provide a free public submission sync API. Linking your handle saves your profile link for quick access and keeps manual solve tracking organized.',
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
                if (_error != null) setState(() => _error = null);
              },
            ),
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
          text: isLinked ? 'Save' : 'Link Profile',
          isFullWidth: false,
          isLoading: _saving,
          onPressed: _saving ? null : _saveHandle,
        ),
      ],
    );
  }
}
