import 'dart:async';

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
import 'package:codeorbit/features/reminders/data/reminder_preferences_repository.dart';
import 'package:codeorbit/features/reminders/data/reminder_scheduler.dart';
import 'package:codeorbit/features/reminders/data/sms_delivery_service.dart';
import 'package:codeorbit/features/reminders/domain/daily_focus_reminder_service.dart';
import 'package:codeorbit/features/reminders/domain/motivation_notification_service.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _TimePreset {
  const _TimePreset(this.label, this.hour, this.minute);
  final String label;
  final int hour;
  final int minute;
}

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen>
    with WidgetsBindingObserver {
  static const List<_TimePreset> _presets = [
    _TimePreset('7:00 AM', 7, 0),
    _TimePreset('8:00 AM', 8, 0),
    _TimePreset('9:30 AM', 9, 30),
    _TimePreset('12:00 PM', 12, 0),
    _TimePreset('6:00 PM', 18, 0),
  ];

  bool _notificationsAllowed = true;
  String _timezoneName = 'UTC';
  DailyFocusReminderMessage? _dailyPreview;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refreshEnvironment());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshEnvironment());
    }
  }

  Future<void> _refreshEnvironment() async {
    final notif = ref.read(notificationServiceProvider);
    final allowed = await notif.areNotificationsEnabled();
    final tz = await notif.refreshLocalTimezone();
    final db = ref.read(databaseProvider);
    final prefs =
        await ref.read(reminderPreferencesRepositoryProvider).getPreferences();
    final preview =
        await const DailyFocusReminderService().buildPersonalizedMessage(
      db: db,
      prefs: prefs,
    );
    if (!mounted) return;
    setState(() {
      _notificationsAllowed = allowed;
      _timezoneName = tz;
      _dailyPreview = preview;
    });
  }

  Future<bool> _ensureNotificationPermission() async {
    final notif = ref.read(notificationServiceProvider);
    if (await notif.areNotificationsEnabled()) return true;
    if (!mounted) return false;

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
          style: AppTypography.headingMedium
              .copyWith(color: AppColors.darkTextPrimary),
        ),
        content: Text(
          'CodeOrbit uses local on-device notifications only to alert you for your Daily Focus problem and optional motivation check-ins. No telemetry or server push is used.',
          style: AppTypography.bodyMedium
              .copyWith(color: AppColors.darkTextSecondary),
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
            text: 'Allow Notifications',
            isFullWidth: false,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (proceed != true) return false;

    var granted = false;
    try {
      granted = await notif.requestPermission();
    } catch (_) {}
    await _refreshEnvironment();
    if (!granted && mounted) {
      AppSnackbar.showError(
        context,
        'Notifications are blocked in Android settings.',
        actionLabel: 'Settings',
        onAction: notif.openSystemNotificationSettings,
      );
    }
    return granted;
  }

  Future<void> _updatePreferences(ReminderPreferencesModel next) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (next.dailyFocusEnabled || next.motivationEnabled) {
        await _ensureNotificationPermission();
      }
      final scheduler = ref.read(reminderSchedulerProvider);
      final result = await scheduler.updateAndReschedule(next);
      final db = ref.read(databaseProvider);
      final preview =
          await const DailyFocusReminderService().buildPersonalizedMessage(
        db: db,
        prefs: result.preferences,
      );
      if (!mounted) return;
      setState(() {
        _notificationsAllowed = result.permissionGranted;
        _timezoneName = result.timezoneName;
        _dailyPreview = preview;
      });
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'Could not update reminder schedule. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDailyTime(ReminderPreferencesModel prefs) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: prefs.dailyFocusHour,
        minute: prefs.dailyFocusMinute,
      ),
    );
    if (picked == null || !mounted) return;
    await _updatePreferences(
      prefs.copyWith(
        dailyFocusEnabled: true,
        dailyFocusHour: picked.hour,
        dailyFocusMinute: picked.minute,
      ),
    );
  }

  Future<void> _pickQuietTime(
    ReminderPreferencesModel prefs, {
    required bool isStart,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: isStart ? prefs.quietStartHour : prefs.quietEndHour,
        minute: isStart ? prefs.quietStartMinute : prefs.quietEndMinute,
      ),
    );
    if (picked == null || !mounted) return;
    await _updatePreferences(
      isStart
          ? prefs.copyWith(
              quietHoursEnabled: true,
              quietStartHour: picked.hour,
              quietStartMinute: picked.minute,
            )
          : prefs.copyWith(
              quietHoursEnabled: true,
              quietEndHour: picked.hour,
              quietEndMinute: picked.minute,
            ),
    );
  }

  Future<void> _sendPreview({required bool dailyFocus}) async {
    final granted = await _ensureNotificationPermission();
    if (!granted) return;
    try {
      await ref
          .read(reminderSchedulerProvider)
          .sendPreviewNotification(dailyFocus: dailyFocus);
      if (mounted) {
        AppSnackbar.showSuccess(
          context,
          dailyFocus
              ? 'Daily Focus preview notification sent.'
              : 'Motivation preview notification sent.',
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(context, 'Failed to send preview notification.');
      }
    }
  }

  Future<void> _openSmsConfiguration(ReminderPreferencesModel prefs) async {
    final phoneController = TextEditingController(
      text: prefs.smsPhoneNumber ?? '',
    );
    var consent = prefs.smsConsentGranted;
    var enabled = prefs.smsEnabled;
    final smsService = SmsDeliveryService(db: ref.read(databaseProvider));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg20,
              AppSpacing.lg20,
              AppSpacing.lg20,
              MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SMS Delivery (Optional)',
                    style: AppTypography.headingMedium
                        .copyWith(color: AppColors.darkTextPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    smsService.isProviderConfigured
                        ? 'Authorized HTTPS SMS provider configured. Explicit opt-in consent is required before dispatching reminder messages.'
                        : 'SMS delivery is currently unavailable because no authorized SMS provider endpoint is configured in this local-first build. Local notifications remain active without carrier fees.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md12),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurfaceHigh,
                      borderRadius: AppRadii.inputRadius,
                      border: Border.all(color: AppColors.darkBorderSubtle),
                    ),
                    child: Text(
                      'Privacy & Consent Notice: CodeOrbit never requests Android SEND_SMS permission and never sends silent messages. Standard carrier rates may apply when an authorized external provider is configured. You may opt out at any time.',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.5,
                        color: AppColors.darkTextSecondary,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    style: AppTypography.bodyMedium
                        .copyWith(color: AppColors.darkTextPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Destination Phone Number (E.164)',
                      hintText: '+15551234567',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primary,
                    checkColor: Colors.black,
                    value: consent,
                    title: Text(
                      'I consent to receive optional coding reminder SMS messages when a provider is configured.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    onChanged: (v) {
                      setSheetState(() {
                        consent = v ?? false;
                        if (!consent) enabled = false;
                      });
                    },
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primary,
                    value: enabled,
                    title: Text(
                      'Enable SMS backup delivery',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.darkTextPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      smsService.isProviderConfigured
                          ? 'Provider ready'
                          : 'Unavailable until provider configured',
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.darkTextTertiary),
                    ),
                    onChanged: consent
                        ? (v) => setSheetState(() => enabled = v)
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  Row(
                    children: [
                      if (prefs.smsConsentGranted ||
                          (prefs.smsPhoneNumber?.isNotEmpty ?? false))
                        AppButton(
                          text: 'Opt Out',
                          variant: AppButtonVariant.text,
                          isFullWidth: false,
                          foregroundColor: AppColors.error,
                          onPressed: () async {
                            Navigator.of(ctx).pop();
                            await _updatePreferences(
                              prefs.copyWith(
                                smsEnabled: false,
                                smsConsentGranted: false,
                                clearSmsPhoneNumber: true,
                              ),
                            );
                            if (mounted) {
                              AppSnackbar.showInfo(
                                  context, 'Opted out of SMS reminders.');
                            }
                          },
                        ),
                      const Spacer(),
                      AppButton(
                        text: 'Save',
                        isFullWidth: false,
                        onPressed: () async {
                          final rawPhone = phoneController.text.trim();
                          if (enabled &&
                              !SmsDeliveryService.isValidE164Phone(rawPhone)) {
                            AppSnackbar.showError(
                              context,
                              'Enter a valid E.164 number such as +15551234567.',
                            );
                            return;
                          }
                          Navigator.of(ctx).pop();
                          await _updatePreferences(
                            prefs.copyWith(
                              smsEnabled: enabled && consent,
                              smsConsentGranted: consent,
                              smsPhoneNumber:
                                  rawPhone.isEmpty ? null : rawPhone,
                              clearSmsPhoneNumber: rawPhone.isEmpty,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    phoneController.dispose();
  }

  String _formatNextDaily(ReminderPreferencesModel prefs) {
    if (!prefs.dailyFocusEnabled) return 'Paused';
    final now = DateTime.now();
    final next = const DailyFocusReminderService().nextOccurrence(
      now: now,
      hour: prefs.dailyFocusHour,
      minute: prefs.dailyFocusMinute,
    );
    final isToday =
        next.day == now.day && next.month == now.month && next.year == now.year;
    final dayLabel = isToday ? 'Today' : 'Tomorrow';
    return '$dayLabel at ${prefs.formattedDailyTime}';
  }

  String _formatNextMotivation(ReminderPreferencesModel prefs) {
    if (!prefs.motivationEnabled ||
        prefs.motivationFrequency == MotivationFrequency.disabled) {
      return 'Disabled';
    }
    final slots = const MotivationNotificationService().computeUpcomingSlots(
      now: DateTime.now(),
      prefs: prefs,
      horizonHours: 24,
      maxSlots: 1,
    );
    if (slots.isEmpty) return 'Next slot after quiet hours';
    final next = slots.first.scheduledAt;
    final now = DateTime.now();
    final isToday =
        next.day == now.day && next.month == now.month && next.year == now.year;
    final dayLabel = isToday ? 'Today' : 'Tomorrow';
    return '$dayLabel at ${ReminderPreferencesModel.formatTime(next.hour, next.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final prefsAsync = ref.watch(reminderPreferencesStreamProvider);
    final prefs = prefsAsync.valueOrNull ?? const ReminderPreferencesModel();
    final dailyPreview = _dailyPreview ??
        const DailyFocusReminderService().composeMessage(
          hour: prefs.dailyFocusHour,
        );
    final smsService = SmsDeliveryService(db: ref.read(databaseProvider));
    const motivationSvc = MotivationNotificationService();
    final nextMotIdx =
        motivationSvc.nextMessageIndex(prefs.lastMotivationIndex);
    final motivationPreviewBody =
        MotivationNotificationService.messages[nextMotIdx];

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        title: Text(
          'Reminders & Daily Focus',
          style: AppTypography.headingMedium
              .copyWith(color: AppColors.darkTextPrimary),
        ),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(child: OrbitLoader(size: 18)),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh_rounded, size: 20),
              color: AppColors.darkTextSecondary,
              tooltip: 'Refresh reminder status',
              onPressed: _refreshEnvironment,
            ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              if (!_notificationsAllowed) ...[
                AppCard(
                  borderColor: AppColors.warning,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.notifications_off_outlined,
                            color: AppColors.warning,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm8),
                          Expanded(
                            child: Text(
                              'Notifications Disabled in Android Settings',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.darkTextPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Enable notification permission so Daily Focus and Motivation reminders can alert you on schedule.',
                        style: AppTypography.bodySmall
                            .copyWith(color: AppColors.darkTextSecondary),
                      ),
                      const SizedBox(height: AppSpacing.sm8),
                      Wrap(
                        spacing: 8,
                        children: [
                          AppButton(
                            text: 'Enable Notifications',
                            isFullWidth: false,
                            onPressed: _ensureNotificationPermission,
                          ),
                          AppButton(
                            text: 'System Settings',
                            variant: AppButtonVariant.text,
                            isFullWidth: false,
                            onPressed: () => ref
                                .read(notificationServiceProvider)
                                .openSystemNotificationSettings(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md16),
              ],

              // 1. DAILY FOCUS REMINDER
              AppCard(
                borderColor: prefs.dailyFocusEnabled
                    ? AppColors.primary.withValues(alpha: 0.4)
                    : AppColors.darkBorderSubtle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.14),
                            borderRadius: AppRadii.inputRadius,
                          ),
                          child: const Icon(
                            Icons.bolt_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Focus Reminder',
                                style: AppTypography.headingSmall.copyWith(
                                  color: AppColors.darkTextPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Next: ${_formatNextDaily(prefs)}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.darkTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: prefs.dailyFocusEnabled,
                          activeColor: AppColors.primary,
                          onChanged: (val) => _updatePreferences(
                            prefs.copyWith(dailyFocusEnabled: val),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md12),
                    Text(
                      'Preferred reminder time',
                      style: AppTypography.labelMedium
                          .copyWith(color: AppColors.darkTextSecondary),
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final preset in _presets)
                          ChoiceChip(
                            label: Text(preset.label),
                            selected: prefs.dailyFocusHour == preset.hour &&
                                prefs.dailyFocusMinute == preset.minute,
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.darkSurfaceHigh,
                            labelStyle: AppTypography.labelSmall.copyWith(
                              color: (prefs.dailyFocusHour == preset.hour &&
                                      prefs.dailyFocusMinute == preset.minute)
                                  ? Colors.black
                                  : AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) => _updatePreferences(
                              prefs.copyWith(
                                dailyFocusEnabled: true,
                                dailyFocusHour: preset.hour,
                                dailyFocusMinute: preset.minute,
                              ),
                            ),
                          ),
                        ActionChip(
                          avatar: const Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          label: Text(
                            _presets.any(
                              (p) =>
                                  p.hour == prefs.dailyFocusHour &&
                                  p.minute == prefs.dailyFocusMinute,
                            )
                                ? 'Custom'
                                : 'Custom (${prefs.formattedDailyTime})',
                          ),
                          backgroundColor: AppColors.darkSurfaceHigh,
                          labelStyle: AppTypography.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          onPressed: () => _pickDailyTime(prefs),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md12),
                    _NotificationPreviewBox(
                      title: dailyPreview.title,
                      body: dailyPreview.body,
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    AppButton(
                      text: 'Send Daily Preview',
                      variant: AppButtonVariant.secondary,
                      icon: Icons.notifications_active_outlined,
                      onPressed: () => _sendPreview(dailyFocus: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md16),

              // 2. MOTIVATION REMINDERS
              AppCard(
                borderColor: prefs.motivationEnabled
                    ? AppColors.primary.withValues(alpha: 0.3)
                    : AppColors.darkBorderSubtle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.14),
                            borderRadius: AppRadii.inputRadius,
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Motivation Reminders',
                                style: AppTypography.headingSmall.copyWith(
                                  color: AppColors.darkTextPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Next: ${_formatNextMotivation(prefs)}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.darkTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: prefs.motivationEnabled,
                          activeColor: AppColors.primary,
                          onChanged: (val) => _updatePreferences(
                            prefs.copyWith(
                              motivationEnabled: val,
                              motivationFrequency: val &&
                                      prefs.motivationFrequency ==
                                          MotivationFrequency.disabled
                                  ? MotivationFrequency.every2Hours
                                  : prefs.motivationFrequency,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md12),
                    Text(
                      'Cadence',
                      style: AppTypography.labelMedium
                          .copyWith(color: AppColors.darkTextSecondary),
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final freq in MotivationFrequency.values)
                          ChoiceChip(
                            label: Text(freq.label),
                            selected:
                                prefs.effectiveMotivationFrequency == freq,
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.darkSurfaceHigh,
                            labelStyle: AppTypography.labelSmall.copyWith(
                              color: prefs.effectiveMotivationFrequency == freq
                                  ? Colors.black
                                  : AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) => _updatePreferences(
                              prefs.copyWith(
                                motivationEnabled:
                                    freq != MotivationFrequency.disabled,
                                motivationFrequency: freq,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const Divider(height: AppSpacing.lg24),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Quiet Hours (${prefs.formattedQuietWindow})',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.darkTextPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Never send motivation alerts during quiet hours or emit missed backlogs.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.darkTextSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: prefs.quietHoursEnabled,
                          activeColor: AppColors.primary,
                          onChanged: (v) => _updatePreferences(
                            prefs.copyWith(quietHoursEnabled: v),
                          ),
                        ),
                      ],
                    ),
                    if (prefs.quietHoursEnabled) ...[
                      const SizedBox(height: AppSpacing.sm8),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text:
                                  'Start: ${ReminderPreferencesModel.formatTime(prefs.quietStartHour, prefs.quietStartMinute)}',
                              variant: AppButtonVariant.outlined,
                              onPressed: () =>
                                  _pickQuietTime(prefs, isStart: true),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm8),
                          Expanded(
                            child: AppButton(
                              text:
                                  'End: ${ReminderPreferencesModel.formatTime(prefs.quietEndHour, prefs.quietEndMinute)}',
                              variant: AppButtonVariant.outlined,
                              onPressed: () =>
                                  _pickQuietTime(prefs, isStart: false),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md12),
                    _NotificationPreviewBox(
                      title: MotivationNotificationService.notificationTitle,
                      body: motivationPreviewBody,
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                    AppButton(
                      text: 'Send Motivation Preview',
                      variant: AppButtonVariant.text,
                      icon: Icons.bolt_outlined,
                      onPressed: () => _sendPreview(dailyFocus: false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md16),

              // 3. DELIVERY METHOD
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivery Method',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md12),
                    _DeliveryStatusRow(
                      icon: Icons.notifications_outlined,
                      title: 'Local Notifications',
                      subtitle:
                          'Timezone: $_timezoneName · Battery-friendly inexact scheduling',
                      statusLabel: _notificationsAllowed
                          ? 'Allowed'
                          : 'Permission Needed',
                      statusColor: _notificationsAllowed
                          ? AppColors.easy
                          : AppColors.warning,
                    ),
                    const Divider(height: AppSpacing.lg20),
                    InkWell(
                      onTap: () => _openSmsConfiguration(prefs),
                      borderRadius: AppRadii.inputRadius,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: _DeliveryStatusRow(
                          icon: Icons.sms_outlined,
                          title: 'Optional SMS Delivery',
                          subtitle: smsService.isProviderConfigured
                              ? (prefs.smsEnabled && prefs.smsConsentGranted
                                  ? 'Opted in (${SmsDeliveryService.maskPhone(prefs.smsPhoneNumber)})'
                                  : 'Provider ready · Tap to configure opt-in')
                              : 'Unavailable until provider configured · No SEND_SMS permission',
                          statusLabel: smsService.isProviderConfigured
                              ? (prefs.smsEnabled ? 'Opted In' : 'Off')
                              : 'Unconfigured',
                          statusColor: smsService.isProviderConfigured &&
                                  prefs.smsEnabled
                              ? AppColors.easy
                              : AppColors.darkTextTertiary,
                        ),
                      ),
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
}

class _NotificationPreviewBox extends StatelessWidget {
  const _NotificationPreviewBox({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md12),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceHigh,
        borderRadius: AppRadii.inputRadius,
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NOTIFICATION PREVIEW',
            style: AppTypography.labelSmall.copyWith(
              fontSize: 10,
              letterSpacing: 1.0,
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            body,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.darkTextSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryStatusRow extends StatelessWidget {
  const _DeliveryStatusRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.statusColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String statusLabel;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: AppSpacing.md12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.14),
            borderRadius: AppRadii.pillRadius,
            border: Border.all(color: statusColor.withValues(alpha: 0.45)),
          ),
          child: Text(
            statusLabel,
            style: AppTypography.labelSmall.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
