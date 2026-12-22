import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/legal/services/consent_service.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class ReminderSaveResult {
  const ReminderSaveResult({
    required this.reminder,
    required this.scheduledInOs,
    required this.permissionGranted,
    required this.suppressedByQuietHours,
  });

  final ReminderEntry reminder;
  final bool scheduledInOs;
  final bool permissionGranted;
  final bool suppressedByQuietHours;
}

/// Persistent SQLite-backed service coordinating multiple coding practice
/// reminders, weekday/frequency rules, quiet hours, timezone-aware inexact
/// scheduling, and startup rescheduling.
class ReminderService {
  ReminderService(this._db, this._notificationService);

  final AppDatabase _db;
  final NotificationService _notificationService;
  static const _uuid = Uuid();

  Stream<List<ReminderEntry>> watchReminders() =>
      _db.foundationDao.watchReminders();

  Future<List<ReminderEntry>> getReminders() =>
      _db.foundationDao.getReminders();

  Future<int> _allocateNotificationId() async {
    final existing = await _db.foundationDao.getReminders();
    final used = existing.map((r) => r.notificationId).toSet();
    var candidate = 1001;
    while (used.contains(candidate)) {
      candidate++;
    }
    return candidate;
  }

  Future<ReminderSaveResult> saveReminder({
    String? id,
    required String title,
    required String reminderType,
    required String customMessage,
    required bool isEnabled,
    required int hour,
    required int minute,
    required List<int> weekdays,
    bool quietHoursEnabled = false,
    int quietStartHour = 22,
    int quietStartMinute = 0,
    int quietEndHour = 7,
    int quietEndMinute = 0,
  }) async {
    final existing =
        id != null ? await _db.foundationDao.getReminderById(id) : null;
    final reminderId = existing?.id ?? id ?? _uuid.v4();
    final notificationId =
        existing?.notificationId ?? await _allocateNotificationId();
    final cleanDays =
        (weekdays.where((d) => d >= 1 && d <= 7).toSet().toList()..sort());
    final effectiveDays =
        cleanDays.isEmpty ? const [1, 2, 3, 4, 5, 6, 7] : cleanDays;
    final frequency = effectiveDays.length == 7 ? 'daily' : 'custom';
    final tzName = await _notificationService.refreshLocalTimezone();
    final now = DateTime.now().toUtc();

    final hasPermission =
        isEnabled && await _notificationService.areNotificationsEnabled();
    final effectiveEnabled = isEnabled && hasPermission;
    final quietSuppressed = effectiveEnabled &&
        NotificationService.isTimeWithinQuietHours(
          hour: hour,
          minute: minute,
          quietHoursEnabled: quietHoursEnabled,
          quietStartHour: quietStartHour,
          quietStartMinute: quietStartMinute,
          quietEndHour: quietEndHour,
          quietEndMinute: quietEndMinute,
        );

    final companion = RemindersCompanion(
      id: Value(reminderId),
      notificationId: Value(notificationId),
      title:
          Value(title.trim().isEmpty ? 'Daily coding practice' : title.trim()),
      reminderType: Value(reminderType),
      customMessage: Value(
        customMessage.trim().isEmpty
            ? 'Time to keep your streak in orbit! Solve one problem today.'
            : customMessage.trim(),
      ),
      isEnabled: Value(effectiveEnabled),
      hour: Value(hour.clamp(0, 23)),
      minute: Value(minute.clamp(0, 59)),
      weekdaysJson: Value(jsonEncode(effectiveDays)),
      frequency: Value(frequency),
      timezoneName: Value(tzName),
      quietHoursEnabled: Value(quietHoursEnabled),
      quietStartHour: Value(quietStartHour.clamp(0, 23)),
      quietStartMinute: Value(quietStartMinute.clamp(0, 59)),
      quietEndHour: Value(quietEndHour.clamp(0, 23)),
      quietEndMinute: Value(quietEndMinute.clamp(0, 59)),
      lastScheduledAt: Value(effectiveEnabled && !quietSuppressed ? now : null),
      updatedAt: Value(now),
      createdAt: existing != null ? Value(existing.createdAt) : Value(now),
    );

    await _db.foundationDao.upsertReminder(companion);
    final saved = (await _db.foundationDao.getReminderById(reminderId))!;

    await _notificationService.scheduleReminderEntry(saved);

    if (effectiveEnabled) {
      try {
        await ConsentService(_db).setOptionalConsent(
          documentType: 'reminders',
          granted: true,
          acceptanceMethod: 'reminder_enabled',
        );
      } catch (_) {}
    }

    await _db.foundationDao.insertSecurityAuditEvent(
      id: _uuid.v4(),
      eventType: existing == null ? 'reminder_created' : 'reminder_updated',
      feature: 'reminders',
      status: (isEnabled && !hasPermission) ? 'denied' : 'success',
      metadata: {
        'reminder_id': reminderId,
        'enabled': effectiveEnabled,
        'frequency': frequency,
        'quiet_suppressed': quietSuppressed,
      },
    );

    return ReminderSaveResult(
      reminder: saved,
      scheduledInOs: effectiveEnabled && !quietSuppressed,
      permissionGranted: hasPermission,
      suppressedByQuietHours: quietSuppressed,
    );
  }

  Future<ReminderSaveResult?> toggleReminder(
    String id, {
    required bool enabled,
  }) async {
    final existing = await _db.foundationDao.getReminderById(id);
    if (existing == null) return null;
    final days = NotificationService.parseWeekdaysJson(existing.weekdaysJson);
    return saveReminder(
      id: existing.id,
      title: existing.title,
      reminderType: existing.reminderType,
      customMessage: existing.customMessage,
      isEnabled: enabled,
      hour: existing.hour,
      minute: existing.minute,
      weekdays: days,
      quietHoursEnabled: existing.quietHoursEnabled,
      quietStartHour: existing.quietStartHour,
      quietStartMinute: existing.quietStartMinute,
      quietEndHour: existing.quietEndHour,
      quietEndMinute: existing.quietEndMinute,
    );
  }

  Future<void> deleteReminder(String id) async {
    final existing = await _db.foundationDao.getReminderById(id);
    if (existing == null) return;
    await _notificationService.cancelReminderNotificationIds(
      existing.notificationId,
    );
    await _db.foundationDao.deleteReminder(id);
    await _db.foundationDao.insertSecurityAuditEvent(
      id: _uuid.v4(),
      eventType: 'reminder_deleted',
      feature: 'reminders',
      status: 'success',
      metadata: {'reminder_id': id},
    );
  }

  /// Idempotently reconciles and reschedules all enabled reminders (e.g. on
  /// app startup or timezone change) without duplicating notifications.
  Future<int> rescheduleAllEnabledReminders() async {
    final list = await _db.foundationDao.getReminders();
    if (list.isEmpty) return 0;

    final hasPermission = await _notificationService.areNotificationsEnabled();
    var scheduledCount = 0;

    for (final reminder in list) {
      if (reminder.isEnabled && hasPermission) {
        await _notificationService.scheduleReminderEntry(reminder);
        final tzName = await _notificationService.refreshLocalTimezone();
        await _db.foundationDao.upsertReminder(
          RemindersCompanion(
            id: Value(reminder.id),
            timezoneName: Value(tzName),
            lastScheduledAt: Value(DateTime.now().toUtc()),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
        scheduledCount++;
      } else {
        await _notificationService.cancelReminderNotificationIds(
          reminder.notificationId,
        );
      }
    }

    AppLogger.instance.info(
      'reminders_reconciled',
      feature: 'reminders',
      message: 'Reconciled ${list.length} reminders ($scheduledCount active).',
    );
    return scheduledCount;
  }
}

final reminderServiceProvider = Provider<ReminderService>((ref) {
  final db = ref.watch(databaseProvider);
  final notif = ref.watch(notificationServiceProvider);
  return ReminderService(db, notif);
});

final remindersStreamProvider = StreamProvider<List<ReminderEntry>>((ref) {
  return ref.watch(reminderServiceProvider).watchReminders();
});
