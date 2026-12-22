import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/legal/domain/legal_documents.dart';
import 'package:flutter/material.dart';

/// Full scrollable Terms & Conditions viewer with optional explicit acceptance
/// controls (unchecked by default, never preselected).
class TermsAndConditionsScreen extends StatefulWidget {
  const TermsAndConditionsScreen({
    super.key,
    this.policy = LegalDocumentsRegistry.currentTerms,
    this.requireExplicitAcceptance = false,
  });

  final LegalPolicyDefinition policy;
  final bool requireExplicitAcceptance;

  @override
  State<TermsAndConditionsScreen> createState() =>
      _TermsAndConditionsScreenState();
}

class _TermsAndConditionsScreenState extends State<TermsAndConditionsScreen> {
  bool _checked = false;

  @override
  Widget build(BuildContext context) {
    final policy = widget.policy;
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(policy.title),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            children: [
              Expanded(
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
              if (widget.requireExplicitAcceptance)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md16),
                  decoration: const BoxDecoration(
                    color: AppColors.darkSurface,
                    border:
                        Border(top: BorderSide(color: AppColors.darkBorder)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppColors.primary,
                        checkColor: AppColors.black,
                        value: _checked,
                        onChanged: (val) =>
                            setState(() => _checked = val ?? false),
                        title: Text(
                          'I have read and accept CodeOrbit Terms & Conditions (v${policy.version}).',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm8),
                      AppButton(
                        text: 'Accept and Continue',
                        onPressed: _checked
                            ? () => Navigator.of(context).pop(true)
                            : null,
                      ),
                    ],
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
