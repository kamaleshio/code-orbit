import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/app_state_view.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:codeorbit/features/legal/domain/legal_documents.dart';
import 'package:codeorbit/features/legal/services/consent_service.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Displays active legal policy versions, auditable consent history, independent
/// optional consent toggles (Diagnostics, Reminders), and data export controls.
class ConsentManagementScreen extends ConsumerStatefulWidget {
  const ConsentManagementScreen({super.key});

  @override
  ConsumerState<ConsentManagementScreen> createState() =>
      _ConsentManagementScreenState();
}

class _ConsentManagementScreenState
    extends ConsumerState<ConsentManagementScreen> {
  ConsentStatusSnapshot? _snapshot;
  bool _loading = true;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final snap = await ref.read(consentServiceProvider).getStatusSnapshot();
      if (mounted) {
        setState(() {
          _snapshot = snap;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleOptional(String docType, bool granted) async {
    if (_updating) return;
    setState(() => _updating = true);
    try {
      final profile = ref.read(userProfileProvider);
      await ref.read(consentServiceProvider).setOptionalConsent(
            documentType: docType,
            granted: granted,
            acceptanceMethod: 'consent_management_toggle',
            userLabel: profile.displayName,
          );
      await _load();
      if (mounted) {
        AppSnackbar.showSuccess(
          context,
          granted
              ? 'Optional $docType preference enabled.'
              : 'Optional $docType consent withdrawn cleanly.',
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'Could not save consent preference right now.',
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _exportPersonalDataBundle() async {
    try {
      final db = ref.read(databaseProvider);
      final profile = ref.read(userProfileProvider);
      final activities = await db.activityDao.getAllActivities();
      final accounts = await db.connectedAccountDao.getAllAccounts();
      final consents = await db.foundationDao.getConsentRecords();
      final reminders = await db.foundationDao.getReminders();
      final auditLogs = await db.foundationDao.getSecurityAuditLogs(limit: 200);

      await ExportService.exportCompleteUserDataJson(
        displayName: profile.displayName,
        weeklyGoal: profile.weeklyGoal,
        languageCode: profile.languageCode,
        activities: activities,
        accounts: accounts,
        consents: consents,
        reminders: reminders,
        auditLogs: auditLogs,
      );
      await db.foundationDao.insertSecurityAuditEvent(
        id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
        eventType: 'personal_data_exported',
        feature: 'privacy_controls',
        status: 'success',
        metadata: {
          'activities_count': activities.length,
          'consents_count': consents.length,
          'reminders_count': reminders.length,
        },
      );
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'Export failed. Please check device storage and retry.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final snap = _snapshot;
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Legal & Consent Controls'),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: _loading && snap == null
              ? const SettingsFullSkeleton()
              : OrbitPullRefreshView(
                  onRefresh: _load,
                  isRefreshing: _loading && snap != null,
                  child: snap == null
                      ? LayoutBuilder(
                          builder: (context, constraints) =>
                              SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: AppStateView(
                                kind: AppStateKind.databaseFailure,
                                title: 'Unable to load privacy controls',
                                message:
                                    'Pull down to refresh or tap Retry to reload your consent snapshot.',
                                onAction: _load,
                              ),
                            ),
                          ),
                        )
                      : ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: AppSpacing.pagePadding,
                          children: [
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Active Mandatory Policies',
                                    style: AppTypography.headingSmall.copyWith(
                                      color: AppColors.darkTextPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Local-only storage scope (`local_sqlite`). Installation ID: ${snap.installationId}',
                                    style: AppTypography.codeSmall.copyWith(
                                      color: AppColors.darkTextTertiary,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md12),
                                  _policyRow(
                                    title: 'Terms & Conditions',
                                    version: LegalDocumentsRegistry
                                        .currentTermsVersion,
                                    accepted: snap.termsAccepted,
                                    onTap: () => context.push('/legal/terms'),
                                  ),
                                  const Divider(height: 16),
                                  _policyRow(
                                    title: 'Privacy Policy',
                                    version: LegalDocumentsRegistry
                                        .currentPrivacyVersion,
                                    accepted: snap.privacyAccepted,
                                    onTap: () => context.push('/legal/privacy'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md16),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Optional Consents (Independent)',
                                    style: AppTypography.headingSmall.copyWith(
                                      color: AppColors.darkTextPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Withdrawing optional consents does not block core coding practice tracking.',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.darkTextSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm8),
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppColors.primary,
                                    title: Text(
                                      'Local Diagnostic Latency Profiling',
                                      style: AppTypography.labelLarge.copyWith(
                                        color: AppColors.darkTextPrimary,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Stores redacted local performance & error telemetry only on this device for manual export.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.darkTextSecondary,
                                      ),
                                    ),
                                    value: snap.diagnosticsConsent,
                                    onChanged: _updating
                                        ? null
                                        : (val) =>
                                            _toggleOptional('diagnostics', val),
                                  ),
                                  const Divider(height: 8),
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppColors.primary,
                                    title: Text(
                                      'Practice Reminder Notifications',
                                      style: AppTypography.labelLarge.copyWith(
                                        color: AppColors.darkTextPrimary,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Enables local Android notification schedules when you configure reminders.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.darkTextSecondary,
                                      ),
                                    ),
                                    value: snap.remindersConsent,
                                    onChanged: _updating
                                        ? null
                                        : (val) =>
                                            _toggleOptional('reminders', val),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md16),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Your Data Rights (DPDP / Local Controls)',
                                    style: AppTypography.headingSmall.copyWith(
                                      color: AppColors.darkTextPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Export a portable JSON bundle containing your profile preferences, practice history, consents, reminders, and redacted audit events (never tokens or cookies).',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.darkTextSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md12),
                                  AppButton(
                                    text:
                                        'Export Personal & Consent Data (JSON)',
                                    icon: Icons.download_rounded,
                                    onPressed: _exportPersonalDataBundle,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md16),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Consent & Acceptance History (${snap.history.length})',
                                    style: AppTypography.headingSmall.copyWith(
                                      color: AppColors.darkTextPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm8),
                                  if (snap.history.isEmpty)
                                    Text(
                                      'No consent records recorded yet.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.darkTextTertiary,
                                      ),
                                    )
                                  else
                                    ...snap.history.map(_buildHistoryTile),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
        ),
      ),
    );
  }

  Widget _policyRow({
    required String title,
    required String version,
    required bool accepted,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  Text(
                    'v$version · ${accepted ? 'Accepted' : 'Acceptance required'}',
                    style: AppTypography.bodySmall.copyWith(
                      color: accepted ? AppColors.success : AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.darkTextTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTile(ConsentRecordEntry record) {
    final isAccepted = record.consentStatus == 'accepted';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.darkBackground,
        borderRadius: AppRadii.smBorder,
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isAccepted
                ? Icons.check_circle_outline
                : Icons.remove_circle_outline,
            size: 18,
            color: isAccepted ? AppColors.success : AppColors.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${record.documentType.toUpperCase()} v${record.documentVersion} · ${record.consentStatus.toUpperCase()}',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Revision: ${record.policyRevisionId}\n'
                  'Method: ${record.acceptanceMethod} · Scope: ${record.storageScope}\n'
                  'UTC: ${record.acceptedAtUtc.toUtc().toIso8601String()}',
                  style: AppTypography.codeSmall.copyWith(
                    color: AppColors.darkTextTertiary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
