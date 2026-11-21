import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/services/background_sync_service.dart';
import 'package:codeorbit/core/services/error_spike_tracker.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/action_throttler.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/settings/presentation/controllers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _pickReminderTime(
    BuildContext context,
    WidgetRef ref,
    int currentHour,
    int currentMinute,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentHour, minute: currentMinute),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: AppColors.black,
              surface: AppColors.darkSurface,
              onSurface: AppColors.darkTextPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      await Haptics.selectionClick();
      await ref.read(settingsRepositoryProvider).updateReminder(
            isEnabled: true,
            hour: picked.hour,
            minute: picked.minute,
          );
      if (context.mounted) {
        AppSnackbar.showSuccess(
          context,
          'Reminder set for ${picked.format(context)}',
        );
      }
    }
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    await ActionThrottler.instance.runAsync('export_data', () async {
      final activities =
          await ref.read(filteredActivitiesStreamProvider.future);
      if (activities.isEmpty) {
        if (context.mounted) {
          AppSnackbar.showInfo(context, 'No activities logged to export.');
        }
        return;
      }

      try {
        await ExportService.exportActivitiesToCsv(activities);
        await Haptics.lightImpact();
      } catch (e) {
        if (context.mounted) {
          AppSnackbar.showError(context, 'Export failed: $e');
        }
      }
    });
  }

  Future<void> _disconnectAllAccounts(
    BuildContext context,
    WidgetRef ref,
  ) async {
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
          style: AppTypography.headingMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: Text(
          'This will disconnect all linked platforms (LeetCode, Codeforces), wipe all stored tokens and session cookies from secure storage, and pause background synchronization.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.darkTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.darkTextTertiary,
              ),
            ),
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
        platform: 'leetcode',
        deleteImportedData: true,
      );
      await syncEngine.disconnectAccount(
        platform: 'codeforces',
        deleteImportedData: true,
      );
      final secureStore = SecureStore();
      await secureStore.deleteGitHubToken();
      await secureStore.deleteLeetCodeSession();
      await BackgroundSyncService().cancelAll();
      ref.invalidate(connectedAccountsStreamProvider);

      if (context.mounted) {
        AppSnackbar.showSuccess(
          context,
          'All accounts disconnected and credentials scrubbed from device.',
        );
      }
    }
  }

  Future<void> _clearAllData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: const BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Erase All Data?',
          style: AppTypography.headingMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: Text(
          'This will permanently delete all logged problems, streaks, and settings from your device. This cannot be undone.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.darkTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: Text(
              'Clear Everything',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if ((confirmed ?? false) && context.mounted) {
      await ref.read(settingsRepositoryProvider).clearAllData();
      await Haptics.heavyImpact();
      if (context.mounted) {
        AppSnackbar.showInfo(context, 'All practice data has been reset.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminderSettings =
        ref.watch(reminderSettingsStreamProvider).valueOrNull;
    final weeklyGoal = ref.watch(weeklyGoalProvider);

    final isReminderEnabled = reminderSettings?.isEnabled ?? false;
    final reminderHour = reminderSettings?.hour ?? 20;
    final reminderMinute = reminderSettings?.minute ?? 0;

    final formattedTime = TimeOfDay(
      hour: reminderHour,
      minute: reminderMinute,
    ).format(context);

    final hasErrorSpike = ref.watch(errorSpikeProvider);
    final circuitBreaker = ref.watch(notificationCircuitBreakerProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(
          AppStrings.navSettings,
          style: AppTypography.headingLarge.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              if (circuitBreaker.isOpen) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.15),
                    border: Border.all(color: AppColors.warning),
                    borderRadius: AppRadii.cardRadius,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_off_outlined,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: AppSpacing.sm8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reminders Paused (Circuit Open)',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.warning,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Notification service paused after repeated failures. Tap reset to retry.',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.darkTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: circuitBreaker.reset,
                        child: Text(
                          'Reset',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.warning,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md16),
              ],
              if (hasErrorSpike) ...[
                InkWell(
                  onTap: () => context.push('/settings/diagnostics'),
                  borderRadius: AppRadii.cardRadius,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.15),
                      border: Border.all(color: AppColors.error),
                      borderRadius: AppRadii.cardRadius,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: AppSpacing.sm8),
                        Expanded(
                          child: Text(
                            'Elevated error rate detected. Tap to inspect diagnostics & logs.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md16),
              ],
              // 1. Daily Practice Reminders
              Text(
                'REMINDERS',
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.primary,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm8),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Daily Practice Reminder',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.darkTextPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'A gentle notification to keep your orbit unbroken',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      value: isReminderEnabled,
                      activeColor: AppColors.primary,
                      onChanged: (val) async {
                        await ActionThrottler.instance.runAsync(
                          'toggle_reminder',
                          () async {
                            await Haptics.selectionClick();
                            await ref
                                .read(settingsRepositoryProvider)
                                .updateReminder(
                                  isEnabled: val,
                                  hour: reminderHour,
                                  minute: reminderMinute,
                                );
                          },
                        );
                      },
                    ),
                    if (isReminderEnabled) ...[
                      const Divider(),
                      const SizedBox(height: AppSpacing.sm8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Reminder Time',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                          InkWell(
                            onTap: () => _pickReminderTime(
                              context,
                              ref,
                              reminderHour,
                              reminderMinute,
                            ),
                            borderRadius: AppRadii.pillRadius,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md12,
                                vertical: AppSpacing.xs4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.darkSurfaceHigh,
                                borderRadius: AppRadii.pillRadius,
                                border: Border.all(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.alarm_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    formattedTime,
                                    style: AppTypography.codeSmall.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl24),

              // 2. Weekly Practice Goal
              Text(
                'PRACTICE GOAL',
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.primary,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm8),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Target',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.darkTextPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'How many problems per week complete your orbit ring',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md16),
                    Row(
                      children: [3, 5, 7].map((goal) {
                        final isSelected = weeklyGoal == goal;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Center(
                                child: Text('$goal / week'),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  ref
                                      .read(weeklyGoalProvider.notifier)
                                      .setGoal(goal);
                                  Haptics.selectionClick();
                                }
                              },
                              selectedColor: AppColors.primary,
                              backgroundColor: AppColors.darkSurfaceHigh,
                              labelStyle: AppTypography.labelMedium.copyWith(
                                color: isSelected
                                    ? AppColors.black
                                    : AppColors.darkTextSecondary,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl24),

              // 3. Integrations & Connected Accounts
              Text(
                'INTEGRATIONS & ACCOUNTS',
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.primary,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm8),
              AppCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm8),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurfaceHigh,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.sync_alt_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    'Connected Accounts',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'LeetCode, Codeforces & GitHub Auto-Push',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.darkTextSecondary,
                  ),
                  onTap: () => context.push('/settings/connected-accounts'),
                ),
              ),
              const SizedBox(height: AppSpacing.xl24),

              // 4. Data & Privacy
              Text(
                'DATA & STORAGE',
                style: AppTypography.codeSmall.copyWith(
                  color: AppColors.primary,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm8),
              AppCard(
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(AppSpacing.sm8),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurfaceHigh,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.file_download_outlined,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        'Export Data to CSV',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'Share or backup all logged practice entries',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      onTap: () => _exportData(context, ref),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(AppSpacing.sm8),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.link_off_rounded,
                          color: AppColors.warning,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        'Disconnect All Accounts',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.warning,
                        ),
                      ),
                      subtitle: Text(
                        'Scrub all credentials and stop auto-sync',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      onTap: () => _disconnectAllAccounts(context, ref),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(AppSpacing.sm8),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delete_forever_rounded,
                          color: AppColors.error,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        'Clear All Data',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                      subtitle: Text(
                        'Permanently delete all logs and reset streaks',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      onTap: () => _clearAllData(context, ref),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl24),

              // 4. About App Card
              AppCard(
                child: Column(
                  children: [
                    const Row(
                      children: [
                        OrbitLogo(size: 40),
                        SizedBox(width: AppSpacing.md12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.appName,
                                style: AppTypography.headingSmall,
                              ),
                              SizedBox(height: 2),
                              Text(
                                AppStrings.appTagline,
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md16),
                    const Divider(),
                    const SizedBox(height: AppSpacing.sm8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Version',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        Text(
                          'v${AppStrings.appVersion}',
                          style: AppTypography.codeInline.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Storage',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        Text(
                          'Drift SQLite (Offline)',
                          style: AppTypography.codeSmall.copyWith(
                            color: AppColors.darkTextTertiary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    const Divider(),
                    const SizedBox(height: AppSpacing.sm8),
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.monitor_heart_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      title: Text(
                        'Diagnostics & System Health',
                        style: AppTypography.labelLarge,
                      ),
                      subtitle: Text(
                        'Integrity checks, latency profiler, and logs',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.darkTextTertiary,
                      ),
                      onTap: () => context.push('/settings/diagnostics'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl32),

              // Dynamic Copyright (Hard rule 6)
              Center(
                child: Text(
                  '© ${DateTime.now().year} Code Orbit. All rights reserved.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextTertiary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl28),
            ],
          ),
        ),
      ),
    );
  }
}
