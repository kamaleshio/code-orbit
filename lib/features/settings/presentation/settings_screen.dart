import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/services/background_sync_service.dart';
import 'package:codeorbit/core/services/cloud_sync_service.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/action_throttler.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/integrations/data/secure_store/session_wipe_service.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/settings/presentation/controllers/settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _editDisplayName(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final controller = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();

    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Edit Display Name',
          style: AppTypography.headingMedium
              .copyWith(color: AppColors.darkTextPrimary),
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Your name or handle',
              helperText: 'Shows in greetings and profile',
            ),
            validator: UserProfile.validateDisplayName,
            maxLength: 30,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.black,
            ),
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(context).pop(controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (updated != null && context.mounted) {
      await ref.read(userProfileProvider.notifier).updateDisplayName(updated);
      await Haptics.selectionClick();
      if (context.mounted) {
        AppSnackbar.showSuccess(context, 'Display name updated');
      }
    }
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Row(
          children: [
            const Icon(Icons.shield_outlined,
                color: AppColors.primary, size: 24),
            const SizedBox(width: AppSpacing.sm8),
            Text(
              'Privacy Policy',
              style: AppTypography.headingMedium
                  .copyWith(color: AppColors.darkTextPrimary),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Local-First & Zero Telemetry',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Code Orbit is designed local-first. All your solved problems, scratchpad notes, sketches, and practice metrics are stored directly on your device in SQLite.\n\n'
                '• No advertising trackers or third-party analytics\n'
                '• Your solution code, notes, and READMEs are sent ONLY to your own connected GitHub repository when you authorize a push — never to any developer or third-party server.\n'
                '• Authentication tokens and session cookies are kept exclusively in hardware-backed secure storage (Android KeyStore / iOS Keychain) and are never logged or included in JSON/CSV exports.\n\n'
                'Network calls are made only to platforms you explicitly connect (GitHub, LeetCode, Codeforces). You can scrub all tokens, cookies, and WebView storage at any time via Settings -> Disconnect All Accounts.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.black,
            ),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String _formatTimeSince(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Future<void> _showCloudSignInModal(
      BuildContext context, WidgetRef ref) async {
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.darkBorder)),
        ),
        padding: EdgeInsets.only(
          left: AppSpacing.lg24,
          right: AppSpacing.lg24,
          top: AppSpacing.lg24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.darkBorder,
                    borderRadius: AppRadii.pillRadius,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              Text(
                'Cloud Sync (Optional)',
                style: AppTypography.headingSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Sync your practice history and settings seamlessly across your devices. Code Orbit is 100% local-first and fully usable without an account.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.md16),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.darkTextPrimary),
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'you@example.com',
                  prefixIcon:
                      Icon(Icons.email_outlined, color: AppColors.primary),
                ),
                validator: (val) {
                  final trimmed = val?.trim() ?? '';
                  if (trimmed.isEmpty || !trimmed.contains('@')) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg24),
              AppButton(
                text: 'Connect Cloud Sync',
                icon: Icons.cloud_sync_rounded,
                onPressed: () async {
                  if (formKey.currentState?.validate() ?? false) {
                    final notifier = ref.read(cloudSyncProvider.notifier);
                    final success =
                        await notifier.signInOrCreate(emailController.text);
                    if (!context.mounted) return;
                    Navigator.of(ctx).pop();
                    if (success) {
                      AppSnackbar.showSuccess(context,
                          'Cloud sync enabled for ${emailController.text.trim()}');
                    } else {
                      AppSnackbar.showError(
                          context, 'Failed to connect cloud account.');
                    }
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _syncCloud(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(cloudSyncProvider.notifier);
    final result = await notifier.syncNow();
    if (!context.mounted) return;
    if (result.success) {
      await Haptics.lightImpact();
      if (!context.mounted) return;
      AppSnackbar.showSuccess(context,
          'Cloud sync complete (${result.syncedCount} items in sync).');
    } else {
      AppSnackbar.showError(context, result.error ?? 'Sync failed.');
    }
  }

  Future<void> _signOutCloud(BuildContext context, WidgetRef ref) async {
    await ref.read(cloudSyncProvider.notifier).signOut();
    await Haptics.lightImpact();
    if (!context.mounted) return;
    AppSnackbar.showInfo(
        context, 'Signed out of cloud sync. Local data preserved.');
  }

  Future<void> _deleteCloudAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await UndoService.showStagedConfirmationSheet(
      context: context,
      title: 'Delete Cloud Account?',
      description:
          'This permanently removes your account and cloud sync backup. Your local database on this phone will remain untouched.',
      confirmButtonText: 'Delete Cloud Account',
    );

    if (confirmed && context.mounted) {
      await ref.read(cloudSyncProvider.notifier).deleteAccount();
      await Haptics.heavyImpact();
      if (!context.mounted) return;
      AppSnackbar.showSuccess(context, 'Cloud account deleted.');
    }
  }

  Future<void> _pushAllToGitHub(BuildContext context, WidgetRef ref) async {
    final pipeline = ref.read(githubSyncPipelineProvider);
    AppSnackbar.showInfo(context, 'Pushing pending solutions to GitHub...');
    final result = await pipeline.pushAllPending();
    if (!context.mounted) return;
    if (result.failed == 0) {
      AppSnackbar.showSuccess(
        context,
        'Pushed ${result.pushed} problem(s) to GitHub (${result.skipped} already synced).',
      );
    } else {
      AppSnackbar.showError(
        context,
        'Pushed ${result.pushed}, ${result.failed} failed: ${result.errors.join(", ")}',
      );
    }
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    await ActionThrottler.instance.runAsync('export_data', () async {
      final activities = await ref.read(allActivitiesStreamProvider.future);
      if (activities.isEmpty) {
        if (context.mounted) {
          AppSnackbar.showInfo(context, 'No activities logged to export.');
        }
        return;
      }

      if (!context.mounted) return;
      final choice = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          backgroundColor: AppColors.darkSurface,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.cardRadius,
            side: BorderSide(color: AppColors.darkBorder),
          ),
          title: Text(
            'Export Practice History',
            style: AppTypography.headingSmall
                .copyWith(color: AppColors.darkTextPrimary),
          ),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop('json'),
              child: Row(
                children: [
                  const Icon(Icons.code_rounded, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Complete Backup (JSON)',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.darkTextPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Full metadata, solutions, tags, and notes',
                        style: AppTypography.bodySmall
                            .copyWith(color: AppColors.darkTextSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 16),
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop('csv'),
              child: Row(
                children: [
                  const Icon(Icons.table_chart_rounded,
                      color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Spreadsheet Archive (CSV)',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.darkTextPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Tabular view for Excel / Google Sheets',
                        style: AppTypography.bodySmall
                            .copyWith(color: AppColors.darkTextSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );

      if (choice == null || !context.mounted) return;

      try {
        if (choice == 'json') {
          await ExportService.exportActivitiesToJson(activities);
        } else {
          await ExportService.exportActivitiesToCsv(activities);
        }
        await Haptics.lightImpact();
      } catch (e) {
        if (context.mounted) {
          AppSnackbar.showError(context, 'Export failed: $e');
        }
      }
    });
  }

  Future<void> _clearAllData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _EraseConfirmationDialog(),
    );

    if ((confirmed ?? false) && context.mounted) {
      await ref.read(settingsRepositoryProvider).clearAllData();
      await ref.read(cloudSyncProvider.notifier).signOut();
      ref.invalidate(userProfileProvider);
      await Haptics.heavyImpact();
      if (context.mounted) {
        AppSnackbar.showInfo(context, 'All practice data has been reset.');
      }
    }
  }

  Future<void> _disconnectAllAccounts(
      BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Disconnect All Accounts?',
          style: AppTypography.headingMedium
              .copyWith(color: AppColors.darkTextPrimary),
        ),
        content: Text(
          'This will disconnect all linked platforms (GitHub, LeetCode, Codeforces), wipe all stored tokens and session cookies from secure storage, clear in-app WebView cookies and storage, and pause background synchronization.',
          style: AppTypography.bodyMedium
              .copyWith(color: AppColors.darkTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Disconnect & Scrub'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await Haptics.heavyImpact();
      final syncEngine = ref.read(syncEngineProvider);
      await syncEngine.disconnectAccount(
          platform: 'leetcode', deleteImportedData: true);
      await syncEngine.disconnectAccount(
          platform: 'codeforces', deleteImportedData: true);
      await ref.read(githubDeviceFlowProvider.notifier).disconnect();
      await const SessionWipeService().wipeAllSessionsAndCredentials();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('github_push_consent_granted');
      } catch (_) {}
      await BackgroundSyncService().cancelAll();
      ref.invalidate(connectedAccountsStreamProvider);

      if (context.mounted) {
        AppSnackbar.showSuccess(context,
            'All accounts disconnected and credentials & cookies scrubbed.');
      }
    }
  }

  String _formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final displayMin = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMin $period';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final weeklyGoal = ref.watch(weeklyGoalProvider);
    final connectedAccounts =
        ref.watch(connectedAccountsStreamProvider).valueOrNull ?? [];
    final cloudAccount = ref.watch(cloudSyncProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(
          AppStrings.navSettings,
          style: AppTypography.headingLarge
              .copyWith(color: AppColors.darkTextPrimary),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.md16,
            ),
            children: [
              // ==========================================
              // 1. PROFILE HEADER CARD
              // ==========================================
              AppCard(
                child: Row(
                  children: [
                    // Avatar circle with initials & ring style border
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.darkSurfaceHigh,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: profile.orbitRingStyle == 'cosmic'
                              ? Colors.cyanAccent
                              : AppColors.primary,
                          width: 2.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          profile.initials,
                          style: AppTypography.headingMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: profile.orbitRingStyle == 'cosmic'
                                ? Colors.cyanAccent
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  profile.displayName.isNotEmpty
                                      ? profile.displayName
                                      : 'Set display name',
                                  style: AppTypography.headingSmall.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: profile.displayName.isNotEmpty
                                        ? AppColors.darkTextPrimary
                                        : AppColors.darkTextTertiary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 16),
                                color: AppColors.primary,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                tooltip: 'Edit Name',
                                onPressed: () => _editDisplayName(
                                  context,
                                  ref,
                                  profile.displayName,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${stats.displayStreak}d streak · ${stats.displayTotalSolved} solved',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.darkTextSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl24),

              // ==========================================
              // 2. PRACTICE GROUP
              // ==========================================
              _buildSectionHeader('Practice'),
              _buildGroupedCard([
                // Weekly Target Row with Stepper
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.track_changes_rounded,
                      color: AppColors.primary),
                  title: const Text('Weekly Goal'),
                  subtitle: Text(
                    '$weeklyGoal problems / week',
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.darkTextSecondary),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline_rounded,
                            size: 22),
                        color: weeklyGoal > 1
                            ? AppColors.primary
                            : AppColors.darkTextTertiary,
                        onPressed: weeklyGoal > 1
                            ? () {
                                ref
                                    .read(weeklyGoalProvider.notifier)
                                    .setGoal(weeklyGoal - 1);
                                ref
                                    .read(userProfileProvider.notifier)
                                    .updateWeeklyGoal(weeklyGoal - 1);
                                Haptics.selectionClick();
                              }
                            : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline_rounded,
                            size: 22),
                        color: weeklyGoal < 14
                            ? AppColors.primary
                            : AppColors.darkTextTertiary,
                        onPressed: weeklyGoal < 14
                            ? () {
                                ref
                                    .read(weeklyGoalProvider.notifier)
                                    .setGoal(weeklyGoal + 1);
                                ref
                                    .read(userProfileProvider.notifier)
                                    .updateWeeklyGoal(weeklyGoal + 1);
                                Haptics.selectionClick();
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 56),
                // Reminders Row
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading:
                      const Icon(Icons.alarm_rounded, color: AppColors.primary),
                  title: const Text('Daily Reminders'),
                  subtitle: Text(
                    profile.reminderEnabled
                        ? 'Scheduled for ${_formatTime(profile.reminderHour, profile.reminderMinute)}'
                        : 'Disabled',
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.darkTextSecondary),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.darkTextTertiary),
                  onTap: () => context.push('/settings/reminders'),
                ),
              ]),
              const SizedBox(height: AppSpacing.xl24),

              // ==========================================
              // 3. ACCOUNTS GROUP
              // ==========================================
              _buildSectionHeader('Accounts & Sync'),
              _buildGroupedCard([
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.cloud_sync_rounded,
                      color: AppColors.primary),
                  title: const Text('Platform Accounts'),
                  subtitle: Text(
                    connectedAccounts.isEmpty
                        ? 'Connect LeetCode or Codeforces'
                        : '${connectedAccounts.length} platform(s) connected',
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.darkTextSecondary),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.darkTextTertiary),
                  onTap: () => context.push('/settings/connected-accounts'),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.folder_zip_outlined,
                      color: AppColors.primary),
                  title: const Text('GitHub Repository Target'),
                  subtitle: const Text('Auto-push solutions to GitHub'),
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.darkTextTertiary),
                  onTap: () => context.push('/settings/github-repo'),
                ),
              ]),
              const SizedBox(height: AppSpacing.xl24),

              // ==========================================
              // 4. CLOUD ACCOUNT & ONLINE SYNC (WP10)
              // ==========================================
              _buildSectionHeader('Cloud Account (Optional)'),
              _buildGroupedCard([
                if (!cloudAccount.isSignedIn)
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                    leading: const Icon(Icons.cloud_outlined,
                        color: AppColors.primary),
                    title: const Text('Sign In or Create Account'),
                    subtitle: const Text(
                      'Sync across devices. Fully optional; Code Orbit is 100% local-first.',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded,
                        color: AppColors.darkTextTertiary),
                    onTap: () => _showCloudSignInModal(context, ref),
                  )
                else ...[
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                    leading: const Icon(Icons.cloud_done_rounded,
                        color: AppColors.success),
                    title: Text(cloudAccount.email ?? 'Cloud Account'),
                    subtitle: Text(
                      cloudAccount.lastSyncedAt != null
                          ? 'Last synced: ${_formatTimeSince(cloudAccount.lastSyncedAt!)}'
                          : 'Online sync active',
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.darkTextSecondary),
                    ),
                    trailing: cloudAccount.isSyncing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                        : TextButton(
                            onPressed: () => _syncCloud(context, ref),
                            child: const Text('Sync Now'),
                          ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                    leading: const Icon(Icons.devices_rounded,
                        color: AppColors.primary),
                    title: const Text('Connected Devices'),
                    subtitle: Text(
                      cloudAccount.connectedDevices.join(', '),
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.darkTextSecondary),
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                    leading: const Icon(Icons.logout_rounded,
                        color: AppColors.warning),
                    title: const Text('Sign Out of Cloud'),
                    subtitle: const Text(
                      'Keeps all local practice data intact on device',
                    ),
                    onTap: () => _signOutCloud(context, ref),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                    leading: const Icon(Icons.delete_sweep_outlined,
                        color: AppColors.error),
                    title: Text(
                      'Delete Cloud Account',
                      style: AppTypography.labelLarge
                          .copyWith(color: AppColors.error),
                    ),
                    subtitle: const Text(
                      'Deletes cloud copy with 10s staged countdown',
                    ),
                    onTap: () => _deleteCloudAccount(context, ref),
                  ),
                ],
              ]),
              const SizedBox(height: AppSpacing.xl24),

              // ==========================================
              // 5. APPEARANCE GROUP
              // ==========================================
              _buildSectionHeader('Appearance & Feedback'),
              _buildGroupedCard([
                // Ring Style
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.donut_large_rounded,
                      color: AppColors.primary),
                  title: const Text('Orbit Ring Style',
                      overflow: TextOverflow.ellipsis),
                  trailing: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isDense: true,
                      value: profile.orbitRingStyle,
                      dropdownColor: AppColors.darkSurface,
                      items: const [
                        DropdownMenuItem(
                            value: 'classic', child: Text('Classic')),
                        DropdownMenuItem(
                            value: 'cosmic', child: Text('Cosmic')),
                        DropdownMenuItem(
                            value: 'minimal', child: Text('Minimal')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          ref
                              .read(userProfileProvider.notifier)
                              .updateOrbitRingStyle(val);
                          Haptics.selectionClick();
                        }
                      },
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                // Theme Mode
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.palette_outlined,
                      color: AppColors.primary),
                  title: const Text('Theme', overflow: TextOverflow.ellipsis),
                  trailing: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isDense: true,
                      value: profile.themeMode,
                      dropdownColor: AppColors.darkSurface,
                      items: const [
                        DropdownMenuItem(value: 'dark', child: Text('Dark')),
                        DropdownMenuItem(
                            value: 'system', child: Text('System')),
                        DropdownMenuItem(value: 'light', child: Text('Light')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          ref
                              .read(userProfileProvider.notifier)
                              .updateThemeMode(val);
                          Haptics.selectionClick();
                        }
                      },
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                // Reduce Motion
                SwitchListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  secondary: const Icon(Icons.motion_photos_off_outlined,
                      color: AppColors.primary),
                  title: const Text('Reduce Motion'),
                  subtitle: const Text('Disable continuous orbital rotations'),
                  value: profile.reduceMotion,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(userProfileProvider.notifier)
                        .updateReduceMotion(value: val);
                    Haptics.selectionClick();
                  },
                ),
                const Divider(height: 1, indent: 56),
                // Haptics
                SwitchListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  secondary: const Icon(Icons.vibration_rounded,
                      color: AppColors.primary),
                  title: const Text('Haptic Feedback'),
                  value: profile.hapticsEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(userProfileProvider.notifier)
                        .updateHapticsEnabled(value: val);
                    Haptics.selectionClick();
                  },
                ),
              ]),
              const SizedBox(height: AppSpacing.xl24),

              // ==========================================
              // 6. DATA & STORAGE GROUP
              // ==========================================
              _buildSectionHeader('Data & Storage'),
              _buildGroupedCard([
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.upload_rounded,
                      color: AppColors.primary),
                  title: const Text('Push All to GitHub'),
                  subtitle: const Text(
                      'Sync all pending problem solutions to repository'),
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.darkTextTertiary),
                  onTap: () => _pushAllToGitHub(context, ref),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.auto_delete_outlined,
                      color: AppColors.primary),
                  title: const Text('Recently Deleted'),
                  subtitle: const Text(
                      'Restore or permanently delete items (30-day retention)'),
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.darkTextTertiary),
                  onTap: () => context.push('/settings/recently-deleted'),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.file_download_outlined,
                      color: AppColors.primary),
                  title: const Text('Export Practice History'),
                  subtitle: const Text('Save your solutions as CSV archive'),
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.darkTextTertiary),
                  onTap: () => _exportData(context, ref),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.link_off_rounded,
                      color: AppColors.warning),
                  title: const Text('Disconnect All Accounts'),
                  subtitle:
                      const Text('Scrub tokens and reset sync connections'),
                  onTap: () => _disconnectAllAccounts(context, ref),
                ),
              ]),
              const SizedBox(height: AppSpacing.xl24),

              // ==========================================
              // 6. HELP GROUP
              // ==========================================
              _buildSectionHeader('Help'),
              _buildGroupedCard([
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.replay_rounded,
                      color: AppColors.primary),
                  title: const Text('Replay Setup'),
                  subtitle: const Text('Review first-run onboarding steps'),
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.darkTextTertiary),
                  onTap: () async {
                    await ref.read(userProfileProvider.notifier).replaySetup();
                    if (context.mounted) {
                      await context.push('/onboarding');
                    }
                  },
                ),
              ]),
              const SizedBox(height: AppSpacing.xl24),

              // ==========================================
              // 7. ABOUT & HIDDEN DEVELOPER GROUP
              // ==========================================
              _AboutAndDeveloperSection(
                onShowPrivacyPolicy: () => _showPrivacyPolicy(context),
                buildSectionHeader: _buildSectionHeader,
                buildGroupedCard: _buildGroupedCard,
              ),
              const SizedBox(height: AppSpacing.xl28),

              // ==========================================
              // 7. DANGER ZONE GROUP
              // ==========================================
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.sm8),
                child: Text(
                  'Danger zone',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.error,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: AppRadii.cardRadius,
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.45),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
                  leading: const Icon(Icons.delete_forever_rounded,
                      color: AppColors.error),
                  title: Text(
                    'Erase All Local Data',
                    style: AppTypography.labelLarge
                        .copyWith(color: AppColors.error),
                  ),
                  subtitle: const Text('Permanently wipe database and restart'),
                  onTap: () => _clearAllData(context, ref),
                ),
              ),
              const SizedBox(height: AppSpacing.xl32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.sm8),
      child: Text(
        title,
        style: AppTypography.headingSmall.copyWith(
          color: AppColors.darkTextPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildGroupedCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: children,
      ),
    );
  }
}

class _AboutAndDeveloperSection extends StatefulWidget {
  const _AboutAndDeveloperSection({
    required this.onShowPrivacyPolicy,
    required this.buildSectionHeader,
    required this.buildGroupedCard,
  });

  final VoidCallback onShowPrivacyPolicy;
  final Widget Function(String title) buildSectionHeader;
  final Widget Function(List<Widget> children) buildGroupedCard;

  @override
  State<_AboutAndDeveloperSection> createState() =>
      _AboutAndDeveloperSectionState();
}

class _AboutAndDeveloperSectionState extends State<_AboutAndDeveloperSection> {
  int _versionTapCount = 0;
  bool _developerMenuUnlocked = false;

  void _onVersionTap() {
    if (_developerMenuUnlocked) return;
    setState(() {
      _versionTapCount++;
      if (_versionTapCount >= 7) {
        _developerMenuUnlocked = true;
      }
    });
    if (_developerMenuUnlocked) {
      AppSnackbar.showInfo(context, 'Developer options unlocked.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        widget.buildSectionHeader('About'),
        widget.buildGroupedCard([
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
            leading: const OrbitLogo(size: 28),
            title: const Text(AppStrings.appName),
            subtitle: const Text(
                'v${AppStrings.appVersion} · Local-first practice orbit'),
            onTap: _onVersionTap,
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
            leading:
                const Icon(Icons.shield_outlined, color: AppColors.primary),
            title: const Text('Privacy Policy'),
            subtitle: const Text('Zero ads, zero telemetry, local storage'),
            trailing: const Icon(Icons.chevron_right_rounded,
                color: AppColors.darkTextTertiary),
            onTap: widget.onShowPrivacyPolicy,
          ),
        ]),
        if (_developerMenuUnlocked) ...[
          const SizedBox(height: AppSpacing.xl24),
          widget.buildSectionHeader('Developer'),
          widget.buildGroupedCard([
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md16),
              leading: const Icon(Icons.monitor_heart_outlined,
                  color: AppColors.primary),
              title: const Text('App Health & Diagnostics'),
              subtitle:
                  const Text('Integrity checks, latency profiler, and logs'),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: AppColors.darkTextTertiary),
              onTap: () => context.push('/settings/diagnostics'),
            ),
          ]),
        ],
      ],
    );
  }
}

class _EraseConfirmationDialog extends StatefulWidget {
  const _EraseConfirmationDialog();

  @override
  State<_EraseConfirmationDialog> createState() =>
      _EraseConfirmationDialogState();
}

class _EraseConfirmationDialogState extends State<_EraseConfirmationDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEraseTyped = _controller.text.trim() == 'ERASE';
    return AlertDialog(
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.cardRadius,
        side: BorderSide(color: AppColors.error),
      ),
      title: Text(
        'Erase All Local Data?',
        style: AppTypography.headingMedium
            .copyWith(color: AppColors.darkTextPrimary),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This will permanently reset your logged problems, streaks, and settings. Type ERASE below to confirm.',
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.darkTextSecondary),
          ),
          const SizedBox(height: AppSpacing.md12),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.darkTextPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Type ERASE',
              filled: true,
              fillColor: AppColors.darkSurfaceHigh,
              border: OutlineInputBorder(
                borderRadius: AppRadii.inputRadius,
                borderSide: const BorderSide(color: AppColors.darkBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadii.inputRadius,
                borderSide: const BorderSide(color: AppColors.darkBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadii.inputRadius,
                borderSide: const BorderSide(color: AppColors.error),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed:
              isEraseTyped ? () => Navigator.of(context).pop(true) : null,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.error,
            disabledForegroundColor:
                AppColors.darkTextTertiary.withValues(alpha: 0.45),
          ),
          child: Text(
            'Erase Data',
            style: AppTypography.labelLarge.copyWith(
              color: isEraseTyped
                  ? AppColors.error
                  : AppColors.darkTextTertiary.withValues(alpha: 0.45),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
