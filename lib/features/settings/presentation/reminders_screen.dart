import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  bool _permissionGranted = false;
  bool _checkingPermission = true;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    setState(() => _checkingPermission = true);
    bool granted = false;
    try {
      final plugin = FlutterLocalNotificationsPlugin();
      final androidImpl = plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      granted = await androidImpl?.areNotificationsEnabled() ?? false;
    } catch (_) {
      granted = false;
    }
    if (mounted) {
      setState(() {
        _permissionGranted = granted;
        _checkingPermission = false;
      });
    }
  }

  Future<void> _requestPermission() async {
    final notifService = ref.read(notificationServiceProvider);
    final granted = await notifService.requestPermission();
    if (mounted) {
      setState(() => _permissionGranted = granted);
      if (granted) {
        AppSnackbar.showSuccess(context, 'Notification permissions granted');
      } else {
        AppSnackbar.showError(
          context,
          'Notifications disabled. Please allow them in your system settings.',
        );
      }
    }
  }

  Future<void> _pickTime(UserProfile profile) async {
    final initial = TimeOfDay(
      hour: profile.reminderHour,
      minute: profile.reminderMinute,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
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

    if (picked != null && mounted) {
      await ref
          .read(userProfileProvider.notifier)
          .updateReminderTime(picked.hour, picked.minute);

      final notifService = ref.read(notificationServiceProvider);
      if (profile.reminderEnabled) {
        await notifService.scheduleDailyReminder(
          hour: picked.hour,
          minute: picked.minute,
        );
      }
      await Haptics.selectionClick();
      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        'Reminder set for ${_formatTime(picked.hour, picked.minute)}',
      );
    }
  }

  Future<void> _toggleEnabled(bool enabled, UserProfile profile) async {
    await ref
        .read(userProfileProvider.notifier)
        .updateReminderEnabled(value: enabled);
    final notifService = ref.read(notificationServiceProvider);
    if (enabled) {
      if (!_permissionGranted) {
        await _requestPermission();
      }
      await notifService.scheduleDailyReminder(
        hour: profile.reminderHour,
        minute: profile.reminderMinute,
      );
    } else {
      await notifService.cancelAll();
    }
    await Haptics.selectionClick();
  }

  Future<void> _sendTestNotification(UserProfile profile) async {
    final notifService = ref.read(notificationServiceProvider);
    if (!_permissionGranted) {
      await _requestPermission();
      if (!_permissionGranted) return;
    }

    await notifService.showInstantNotification(
      id: 9999,
      title: 'Orbit Practice Reminder',
      body: 'Time to keep your streak in orbit! Solve a problem today.',
    );
    if (mounted) {
      AppSnackbar.showSuccess(context, 'Test notification sent');
    }
  }

  String _formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final displayMin = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMin $period';
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final now = DateTime.now();
    final timeZoneOffset = now.timeZoneOffset;
    final tzSign = timeZoneOffset.isNegative ? '-' : '+';
    final tzHours = timeZoneOffset.inHours.abs().toString().padLeft(2, '0');
    final tzMinutes =
        (timeZoneOffset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    final tzString = 'UTC$tzSign$tzHours:$tzMinutes';

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Practice Reminders'),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.md16,
            ),
            children: [
              // Main Reminder Switch Card
              AppCard(
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Daily Practice Reminder',
                        style: AppTypography.headingSmall.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Receive a gentle ping at your chosen hour to maintain your practice habit.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      value: profile.reminderEnabled,
                      activeColor: AppColors.primary,
                      onChanged: (val) => _toggleEnabled(val, profile),
                    ),
                    const Divider(height: 24),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      enabled: profile.reminderEnabled,
                      leading: Container(
                        padding: const EdgeInsets.all(AppSpacing.sm8),
                        decoration: BoxDecoration(
                          color: profile.reminderEnabled
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : AppColors.darkSurfaceHigh,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.schedule_rounded,
                          color: profile.reminderEnabled
                              ? AppColors.primary
                              : AppColors.darkTextTertiary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        'Scheduled Time',
                        style: AppTypography.labelLarge,
                      ),
                      subtitle: Text(
                        'Local timezone: ${now.timeZoneName} ($tzString)',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextTertiary,
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurfaceHigh,
                          borderRadius: AppRadii.mdBorder,
                          border: Border.all(
                            color: profile.reminderEnabled
                                ? AppColors.primary.withValues(alpha: 0.4)
                                : AppColors.darkBorderSubtle,
                          ),
                        ),
                        child: Text(
                          _formatTime(
                              profile.reminderHour, profile.reminderMinute),
                          style: AppTypography.labelMedium.copyWith(
                            color: profile.reminderEnabled
                                ? AppColors.primary
                                : AppColors.darkTextSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      onTap: profile.reminderEnabled
                          ? () => _pickTime(profile)
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl24),

              // System Notification Permission Health Card
              Text(
                'Permission Status',
                style: AppTypography.headingSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm8),
              AppCard(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm8),
                      decoration: BoxDecoration(
                        color: _permissionGranted
                            ? AppColors.success.withValues(alpha: 0.15)
                            : AppColors.warning.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _permissionGranted
                            ? Icons.check_circle_rounded
                            : Icons.notifications_off_rounded,
                        color: _permissionGranted
                            ? AppColors.success
                            : AppColors.warning,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _checkingPermission
                                ? 'Checking status...'
                                : (_permissionGranted
                                    ? 'Notifications Enabled'
                                    : 'Permissions Required'),
                            style: AppTypography.labelLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _permissionGranted
                                ? 'Code Orbit has system permission to deliver daily practice reminders.'
                                : 'Grant permission so your reminders can reach your status bar.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.darkTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_permissionGranted) ...[
                      const SizedBox(width: AppSpacing.sm8),
                      AppButton(
                        text: 'Allow',
                        variant: AppButtonVariant.text,
                        isFullWidth: false,
                        onPressed: _requestPermission,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl24),

              // Battery Optimization Guidance
              Text(
                'Battery & Delivery Reliability',
                style: AppTypography.headingSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm8),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.battery_alert_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.sm8),
                        Expanded(
                          child: Text(
                            'Background Battery Exemption',
                            style: AppTypography.labelLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    Text(
                      'Some Android device manufacturers (Xiaomi, Samsung, OnePlus) aggressively restrict background tasks to save battery, which may delay scheduled notifications.\n\n'
                      'To guarantee exact timing, set Code Orbit\'s battery usage to "Unrestricted" in your device App Info.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl32),

              // Test Notification Action
              AppButton(
                text: 'Send Test Notification',
                icon: Icons.notifications_active_outlined,
                variant: AppButtonVariant.outline,
                onPressed: () => _sendTestNotification(profile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
