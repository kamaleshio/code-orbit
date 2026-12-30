import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manual session paste dialog providing step-by-step instructions to connect
/// LeetCode in Authenticated mode without logging in through an embedded browser.
class LeetCodeManualCookieDialog extends ConsumerStatefulWidget {
  const LeetCodeManualCookieDialog({super.key});

  @override
  ConsumerState<LeetCodeManualCookieDialog> createState() =>
      _LeetCodeManualCookieDialogState();
}

class _LeetCodeManualCookieDialogState
    extends ConsumerState<LeetCodeManualCookieDialog> {
  final _sessionController = TextEditingController();
  final _csrfController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  bool _obscureSession = true;

  @override
  void dispose() {
    _sessionController.dispose();
    _csrfController.dispose();
    super.dispose();
  }

  Future<void> _handleVerifyAndConnect() async {
    final session = _sessionController.text.trim();
    final csrf = _csrfController.text.trim();

    if (session.isEmpty) {
      setState(
          () => _errorMessage = 'Please paste your LEETCODE_SESSION cookie.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authClient = ref.read(leetCodeAuthClientProvider);
      final validation = await authClient.validateSession(
        sessionCookie: session,
        csrfToken: csrf.isNotEmpty ? csrf : null,
      );

      if (!validation.isValid ||
          validation.username == null ||
          validation.username!.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _errorMessage = validation.message ??
              'Invalid or expired session. Please verify you copied the full LEETCODE_SESSION cookie.';
        });
        return;
      }

      final username = validation.username!;

      // Securely store credentials in SecureStore (hardware-backed enclave)
      final secureStore = ref.read(secureStoreProvider);
      await secureStore.saveLeetCodeSession(
        session: session,
        csrf: csrf,
      );

      // Persist validated connected state and clear any prior SESSION_EXPIRED error immediately.
      await ref
          .read(databaseProvider)
          .connectedAccountDao
          .markValidatedConnected(
            platform: 'leetcode',
            username: username,
            mode: 'authenticated',
            status: 'connected',
          );
      ref.invalidate(connectedAccountsStreamProvider);

      // Perform initial import via SyncEngine
      final engine = ref.read(syncEngineProvider);
      final result = await engine.connectAndInitialImport(
        platform: 'leetcode',
        username: username,
        mode: 'authenticated',
      );

      if (!mounted) return;

      if (result.success) {
        ref.invalidate(connectedAccountsStreamProvider);
        Navigator.of(context).pop(true);
        AppSnackbar.showSuccess(
          context,
          'LeetCode Authenticated! Imported ${result.importedCount} solves with code.',
        );
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = result.error ?? 'Initial import failed.';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Could not verify this LeetCode session right now. Please check your cookies and try again.';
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
        constraints: const BoxConstraints(maxWidth: 480),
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
                      'Connect LeetCode (Auth Mode)',
                      style: AppTypography.headingMedium.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close,
                        color: AppColors.darkTextSecondary),
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm8),
              Text(
                'Imports your complete submission history, raw source code, memory/runtime percentiles, and unlocks automatic GitHub synchronization.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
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
                    Text(
                      'How to get your session cookie:',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs4),
                    Text(
                      '1. Open leetcode.com in your desktop browser and log in.\n'
                      '2. Open Developer Tools (F12 or Ctrl+Shift+I).\n'
                      '3. Go to Application (or Storage) -> Cookies -> https://leetcode.com.\n'
                      '4. Copy the Value of LEETCODE_SESSION.\n'
                      '5. (Optional) Copy csrftoken value as well.',
                      style: AppTypography.codeSmall.copyWith(
                        color: AppColors.darkTextSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              TextField(
                controller: _sessionController,
                obscureText: _obscureSession,
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'LEETCODE_SESSION *',
                  labelStyle: AppTypography.labelMedium.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                  hintText: 'Paste session cookie value here...',
                  hintStyle: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextTertiary,
                  ),
                  filled: true,
                  fillColor: AppColors.darkBackground,
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.mdBorder,
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureSession ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.darkTextSecondary,
                    ),
                    onPressed: () {
                      setState(() => _obscureSession = !_obscureSession);
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              TextField(
                controller: _csrfController,
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'csrftoken (Optional)',
                  labelStyle: AppTypography.labelMedium.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                  hintText: 'Paste csrftoken cookie value here...',
                  hintStyle: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextTertiary,
                  ),
                  filled: true,
                  fillColor: AppColors.darkBackground,
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.mdBorder,
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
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
              const SizedBox(height: AppSpacing.lg24),
              if (_isLoading)
                const Center(child: OrbitLoader(size: 48))
              else
                AppButton(
                  text: 'Verify & Connect',
                  onPressed: _handleVerifyAndConnect,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
