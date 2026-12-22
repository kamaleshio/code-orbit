import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/legal/domain/legal_documents.dart';
import 'package:flutter/material.dart';

/// Dedicated scrollable Privacy Policy screen aligned strictly with CodeOrbit's
/// local-first SQLite + Keystore + direct third-party integration architecture.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({
    super.key,
    this.policy = LegalDocumentsRegistry.currentPrivacy,
  });

  final LegalPolicyDefinition policy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(policy.title),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md12),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: AppRadii.cardRadius,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _metaChip('Version ${policy.version}'),
                        _metaChip('Effective ${policy.effectiveDate}'),
                        _metaChip(policy.policyRevisionId),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    Text(
                      policy.summary,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              ...policy.sections.map(
                (section) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md16),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md16),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurface,
                      borderRadius: AppRadii.cardRadius,
                      border: Border.all(color: AppColors.darkBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.heading,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm8),
                        Text(
                          section.body,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Text(
        label,
        style: AppTypography.codeSmall.copyWith(
          fontSize: 11,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
