import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/legal/domain/legal_documents.dart';
import 'package:codeorbit/features/legal/services/consent_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Blocking legal acceptance screen presented when an existing or returning user
/// has not yet accepted the active Terms & Conditions and Privacy Policy versions.
class LegalReacceptanceScreen extends ConsumerStatefulWidget {
  const LegalReacceptanceScreen({super.key});

  @override
  ConsumerState<LegalReacceptanceScreen> createState() =>
      _LegalReacceptanceScreenState();
}

class _LegalReacceptanceScreenState
    extends ConsumerState<LegalReacceptanceScreen> {
  bool _accepted = false;
  bool _saving = false;

  Future<void> _confirmAndContinue() async {
    if (!_accepted || _saving) return;
    setState(() => _saving = true);
    try {
      final profile = ref.read(userProfileProvider);
      await ref.read(consentServiceProvider).acceptMandatoryPolicies(
            userLabel: profile.displayName,
            acceptanceMethod: 'policy_gate_explicit_checkbox',
          );
      if (mounted) {
        context.go('/dashboard');
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'Could not record your policy acceptance cleanly. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ResponsiveContainer(
          child: Padding(
            padding: AppSpacing.pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.md16),
                const OrbitLogo(size: 42),
                const SizedBox(height: AppSpacing.md16),
                Text(
                  'Review Terms & Privacy Policy',
                  style: AppTypography.headingLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                Text(
                  'Before entering CodeOrbit, please review our updated Terms & Conditions and Privacy Policy and confirm your acceptance below.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg20),
                Expanded(
                  child: ListView(
                    children: [
                      _docTile(
                        context,
                        title: 'Terms & Conditions',
                        subtitle:
                            'Version ${LegalDocumentsRegistry.currentTermsVersion} · Effective ${LegalDocumentsRegistry.effectiveDateLabel}',
                        icon: Icons.gavel_rounded,
                        onTap: () => context.push('/legal/terms'),
                      ),
                      const SizedBox(height: AppSpacing.md12),
                      _docTile(
                        context,
                        title: 'Privacy Policy',
                        subtitle:
                            'Version ${LegalDocumentsRegistry.currentPrivacyVersion} · Local-first SQLite, Keystore credentials, no backend server',
                        icon: Icons.privacy_tip_outlined,
                        onTap: () => context.push('/legal/privacy'),
                      ),
                    ],
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.primary,
                  checkColor: AppColors.black,
                  value: _accepted,
                  onChanged: _saving
                      ? null
                      : (v) => setState(() => _accepted = v ?? false),
                  title: Text(
                    'I have reviewed and accept the CodeOrbit Terms & Conditions (v${LegalDocumentsRegistry.currentTermsVersion}) and Privacy Policy (v${LegalDocumentsRegistry.currentPrivacyVersion}).',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                AppButton(
                  text: 'Accept and Continue',
                  isLoading: _saving,
                  onPressed: _accepted && !_saving ? _confirmAndContinue : null,
                ),
                const SizedBox(height: AppSpacing.md12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _docTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.cardRadius,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md16),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: AppRadii.cardRadius,
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: AppSpacing.md12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.darkTextPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.open_in_new_rounded,
              color: AppColors.darkTextTertiary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
