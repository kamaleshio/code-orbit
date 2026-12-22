import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/reminders/data/reminder_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  bool _permissionGranted = false;
  bool _checkingPermission = true;
  String _timezoneName = 'UTC';

  static const _weekdayLabels = <(int, String)>[
    (1, 'M'),
    (2, 'T'),
    (3, 'W'),
    (4, 'T'),
    (5, 'F'),
    (6, 'S'),
    (7, 'S'),
  ];

  static const _reminderTypes = <(String, String, String)>[
    (
      'daily_practice',
      'Daily Practice',
      'Solve one coding problem today to keep your rhythm steady.',
    ),
    (
      'streak_protection',
      'Streak Protection',
      'Quick check-in: log an accepted solve before midnight to protect your streak.',
    ),
    (
      'weekly_goal',
      'Weekly Goal Check',
      'Review your weekly target progress and close out remaining solves.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _refreshEnvironment();
  }

  Future<void> _refreshEnvironment() async {
    setState(() => _checkingPermission = true);
    final notifService = ref.read(notificationServiceProvider);
    final granted = await notifService.areNotificationsEnabled();
    final tzName = notifService.currentTimezoneName;
    if (mounted) {
      setState(() {
        _permissionGranted = granted;
        _timezoneName = tzName;
        _checkingPermission = false;
      });
    }
  }

  Future<bool> _requestPermissionWithRationale() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Allow Practice Reminders?',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Why it is needed: Android requires your permission before posting local study reminder notifications.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'What uses it: Only the practice, streak, or weekly goal reminders you schedule here on your device. You can continue using CodeOrbit fully without allowing notifications, and change this anytime in Android Settings.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
          ],
        ),
        actions: [
          AppButton(
            text: 'Not Now',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.darkTextSecondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            text: 'Continue',
            isFullWidth: false,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (proceed != true || !mounted) return false;

    final notifService = ref.read(notificationServiceProvider);
    final granted = await notifService.requestPermission();
    if (mounted) {
      setState(() => _permissionGranted = granted);
      if (granted) {
        await ref.read(reminderServiceProvider).rescheduleAllEnabledReminders();
        if (mounted) {
          AppSnackbar.showSuccess(context, 'Notification permissions granted.');
        }
      } else {
        AppSnackbar.showError(
          context,
          'Notifications remain off. You can enable them anytime in system settings.',
          actionLabel: 'Settings',
          onAction: notifService.openSystemNotificationSettings,
        );
      }
    }
    return granted;
  }

  Future<void> _openEditor({ReminderEntry? existing}) async {
    final titleCtrl = TextEditingController(
      text: existing?.title ?? 'Daily coding practice',
    );
    final messageCtrl = TextEditingController(
      text: existing?.customMessage ?? _reminderTypes.first.$3,
    );
    var selectedType = existing?.reminderType ?? 'daily_practice';
    var time = TimeOfDay(
      hour: existing?.hour ?? 20,
      minute: existing?.minute ?? 0,
    );
    var weekdays = existing != null
        ? NotificationService.parseWeekdaysJson(existing.weekdaysJson)
        : <int>[1, 2, 3, 4, 5, 6, 7];
    var enabled = existing?.isEnabled ?? true;
    var quietEnabled = existing?.quietHoursEnabled ?? false;
    var quietStart = TimeOfDay(
      hour: existing?.quietStartHour ?? 22,
      minute: existing?.quietStartMinute ?? 0,
    );
    var quietEnd = TimeOfDay(
      hour: existing?.quietEndHour ?? 7,
      minute: existing?.quietEndMinute ?? 0,
    );

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isQuietCollision = enabled &&
              NotificationService.isTimeWithinQuietHours(
                hour: time.hour,
                minute: time.minute,
                quietHoursEnabled: quietEnabled,
                quietStartHour: quietStart.hour,
                quietStartMinute: quietStart.minute,
                quietEndHour: quietEnd.hour,
                quietEndMinute: quietEnd.minute,
              );
          return Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.lg20,
              right: AppSpacing.lg20,
              top: AppSpacing.md16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing == null
                        ? 'New Practice Reminder'
                        : 'Edit Reminder',
                    style: AppTypography.headingSmall.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  DropdownButtonFormField<String>(
                    value: _reminderTypes.any((t) => t.$1 == selectedType)
                        ? selectedType
                        : 'daily_practice',
                    dropdownColor: AppColors.darkSurfaceHigh,
                    decoration: const InputDecoration(
                      labelText: 'Reminder Purpose',
                    ),
                    items: _reminderTypes
                        .map(
                          (t) => DropdownMenuItem(
                            value: t.$1,
                            child: Text(t.$2),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      final match =
                          _reminderTypes.firstWhere((t) => t.$1 == val);
                      setModalState(() {
                        selectedType = val;
                        if (existing == null) {
                          titleCtrl.text = match.$2;
                          messageCtrl.text = match.$3;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  TextField(
                    controller: titleCtrl,
                    maxLength: 50,
                    onChanged: (_) => setModalState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  TextField(
                    controller: messageCtrl,
                    maxLength: 140,
                    maxLines: 2,
                    onChanged: (_) => setModalState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Notification Message',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Schedule Time'),
                    subtitle: Text('Timezone: $_timezoneName'),
                    trailing: Text(
                      _formatTime(time.hour, time.minute),
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: ctx,
                        initialTime: time,
                      );
                      if (picked != null) {
                        setModalState(() => time = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(
                    weekdays.length == 7
                        ? 'Frequency: Daily'
                        : 'Frequency: Custom Weekdays',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: _weekdayLabels.map((entry) {
                      final active = weekdays.contains(entry.$1);
                      return FilterChip(
                        label: Text(entry.$2),
                        selected: active,
                        selectedColor:
                            AppColors.primary.withValues(alpha: 0.25),
                        checkmarkColor: AppColors.primary,
                        onSelected: (sel) {
                          setModalState(() {
                            if (sel) {
                              weekdays = [...weekdays, entry.$1]..sort();
                            } else if (weekdays.length > 1) {
                              weekdays =
                                  weekdays.where((d) => d != entry.$1).toList();
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primary,
                    title: const Text('Respect Quiet Hours'),
                    subtitle: Text(
                      quietEnabled
                          ? 'Paused between ${_formatTime(quietStart.hour, quietStart.minute)} and ${_formatTime(quietEnd.hour, quietEnd.minute)}'
                          : 'Do not suppress during late hours',
                    ),
                    value: quietEnabled,
                    onChanged: (v) => setModalState(() => quietEnabled = v),
                  ),
                  if (quietEnabled)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final p = await showTimePicker(
                                context: ctx,
                                initialTime: quietStart,
                              );
                              if (p != null) {
                                setModalState(() => quietStart = p);
                              }
                            },
                            child: Text(
                              'Start: ${_formatTime(quietStart.hour, quietStart.minute)}',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final p = await showTimePicker(
                                context: ctx,
                                initialTime: quietEnd,
                              );
                              if (p != null) setModalState(() => quietEnd = p);
                            },
                            child: Text(
                              'End: ${_formatTime(quietEnd.hour, quietEnd.minute)}',
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (isQuietCollision) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Selected reminder time falls inside Quiet Hours, so it will be suppressed until moved outside that window.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.darkBackground,
                      borderRadius: AppRadii.mdBorder,
                      border: Border.all(color: AppColors.darkBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NOTIFICATION PREVIEW',
                          style: AppTypography.codeSmall.copyWith(
                            fontSize: 10,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          titleCtrl.text.trim().isEmpty
                              ? 'Daily coding practice'
                              : titleCtrl.text.trim(),
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        Text(
                          messageCtrl.text.trim().isEmpty
                              ? _reminderTypes.first.$3
                              : messageCtrl.text.trim(),
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md16),
                  AppButton(
                    text:
                        existing == null ? 'Save Reminder' : 'Update Reminder',
                    onPressed: () async {
                      if (enabled && !_permissionGranted) {
                        await _requestPermissionWithRationale();
                      }
                      final result =
                          await ref.read(reminderServiceProvider).saveReminder(
                                id: existing?.id,
                                title: titleCtrl.text,
                                reminderType: selectedType,
                                customMessage: messageCtrl.text,
                                isEnabled: enabled,
                                hour: time.hour,
                                minute: time.minute,
                                weekdays: weekdays,
                                quietHoursEnabled: quietEnabled,
                                quietStartHour: quietStart.hour,
                                quietStartMinute: quietStart.minute,
                                quietEndHour: quietEnd.hour,
                                quietEndMinute: quietEnd.minute,
                              );
                      if (ctx.mounted) Navigator.of(ctx).pop(true);
                      if (mounted) {
                        if (!result.permissionGranted && enabled) {
                          AppSnackbar.showError(
                            context,
                            'Saved reminder as paused because notification permission is disabled.',
                          );
                        } else if (result.suppressedByQuietHours) {
                          AppSnackbar.showInfo(
                            context,
                            'Reminder saved, paused during quiet hours.',
                          );
                        } else {
                          AppSnackbar.showSuccess(
                            context,
                            'Reminder scheduled for ${_formatTime(time.hour, time.minute)}.',
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    titleCtrl.dispose();
    messageCtrl.dispose();
    if ((saved ?? false) && mounted) {
      await _refreshEnvironment();
    }
  }

  Future<void> _sendTestNotification() async {
    final notifService = ref.read(notificationServiceProvider);
    if (!_permissionGranted) {
      final granted = await _requestPermissionWithRationale();
      if (!granted) return;
    }

    await notifService.showInstantNotification(
      id: 9999,
      title: 'Orbit Practice Reminder',
      body: 'Time to keep your streak in orbit! Solve a problem today.',
    );
    if (mounted) {
      AppSnackbar.showSuccess(context, 'Test notification sent.');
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
    final remindersAsync = ref.watch(remindersStreamProvider);
    final reminders = remindersAsync.valueOrNull ?? const <ReminderEntry>[];

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Practice Reminders'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.black,
        onPressed: _openEditor,
        icon: const Icon(Icons.add_alarm_rounded),
        label: const Text('Add Reminder'),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: OrbitPullRefreshView(
            onRefresh: () async {
              await _refreshEnvironment();
              ref.invalidate(remindersStreamProvider);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md16,
                AppSpacing.pageMargin,
                96,
              ),
              children: [
                // Permission Health Card with contextual rationale + settings fallback
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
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
                                      ? 'Checking permission status...'
                                      : (_permissionGranted
                                          ? 'Notifications Enabled'
                                          : 'Notification Permission Off'),
                                  style: AppTypography.labelLarge.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  _permissionGranted
                                      ? 'Local timezone: $_timezoneName (battery-friendly inexact schedule)'
                                      : 'Optional. Allow notifications to receive your custom study reminders.',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.darkTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (!_permissionGranted) ...[
                        const SizedBox(height: AppSpacing.md12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            AppButton(
                              text: 'Enable Notifications',
                              isFullWidth: false,
                              onPressed: _requestPermissionWithRationale,
                            ),
                            AppButton(
                              text: 'Open System Settings',
                              variant: AppButtonVariant.outlined,
                              isFullWidth: false,
                              onPressed: () => ref
                                  .read(notificationServiceProvider)
                                  .openSystemNotificationSettings(),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg20),

                Text(
                  'Configured Reminders (${reminders.length})',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),

                if (reminders.isEmpty)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No reminders scheduled yet',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Create daily practice reminders, streak protection alerts before midnight, or weekly goal reviews.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md12),
                        AppButton(
                          text: 'Create First Reminder',
                          icon: Icons.add_rounded,
                          onPressed: _openEditor,
                        ),
                      ],
                    ),
                  )
                else
                  ...reminders.map(_buildReminderCard),

                const SizedBox(height: AppSpacing.lg20),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.battery_saver_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm8),
                          Expanded(
                            child: Text(
                              'Battery-Friendly Delivery & Quiet Hours',
                              style: AppTypography.labelLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm8),
                      Text(
                        'CodeOrbit schedules local reminders using battery-efficient inexact Android alarms without requesting intrusive exact-alarm permissions. Device manufacturers may group reminders by a few minutes during Doze mode.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md16),
                AppButton(
                  text: 'Send Test Notification',
                  icon: Icons.notifications_active_outlined,
                  variant: AppButtonVariant.outlined,
                  onPressed: _sendTestNotification,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReminderCard(ReminderEntry r) {
    final days = NotificationService.parseWeekdaysJson(r.weekdaysJson);
    final dayNames = days
        .map((d) =>
            const ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d])
        .join(', ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatTime(r.hour, r.minute),
                        style: AppTypography.headingMedium.copyWith(
                          color: r.isEnabled
                              ? AppColors.primary
                              : AppColors.darkTextSecondary,
                        ),
                      ),
                      Text(
                        r.title,
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  activeColor: AppColors.primary,
                  value: r.isEnabled,
                  onChanged: (val) async {
                    if (val && !_permissionGranted) {
                      final ok = await _requestPermissionWithRationale();
                      if (!ok) return;
                    }
                    await ref
                        .read(reminderServiceProvider)
                        .toggleReminder(r.id, enabled: val);
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              r.customMessage,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${days.length == 7 ? 'Every day' : dayNames} · ${r.timezoneName}'
              '${r.quietHoursEnabled ? ' · Quiet hours ${_formatTime(r.quietStartHour, r.quietStartMinute)}-${_formatTime(r.quietEndHour, r.quietEndMinute)}' : ''}',
              style: AppTypography.codeSmall.copyWith(
                color: AppColors.darkTextTertiary,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  text: 'Edit',
                  variant: AppButtonVariant.text,
                  isFullWidth: false,
                  onPressed: () => _openEditor(existing: r),
                ),
                AppButton(
                  text: 'Delete',
                  variant: AppButtonVariant.text,
                  isFullWidth: false,
                  foregroundColor: AppColors.error,
                  onPressed: () async {
                    await ref
                        .read(reminderServiceProvider)
                        .deleteReminder(r.id);
                    if (mounted) {
                      AppSnackbar.showInfo(context, 'Reminder deleted.');
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
