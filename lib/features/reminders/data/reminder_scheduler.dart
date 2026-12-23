import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/reminders/data/reminder_preferences_repository.dart';
import 'package:codeorbit/features/reminders/domain/daily_focus_reminder_service.dart';
import 'package:codeorbit/features/reminders/domain/motivation_notification_service.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReminderScheduleResult {
  const ReminderScheduleResult({
    required this.preferences,
    required this.permissionGranted,
    required this.dailyScheduled,
    required this.motivationScheduledCount,
    required this.quietHoursActiveNow,
    required this.timezoneName,
    this.dailyNextAt,
    this.motivationNextAt,
  });

  final ReminderPreferencesModel preferences;
  final bool permissionGranted;
  final bool dailyScheduled;
  final int motivationScheduledCount;
  final bool quietHoursActiveNow;
  final String timezoneName;
  final DateTime? dailyNextAt;
  final DateTime? motivationNextAt;
}

/// Coordinates lifecycle-safe, duplicate-free scheduling and cancellation for
/// Daily Focus and Motivation notifications across startup, preference updates,
/// and Android WorkManager background reconciliation.
class ReminderScheduler {
  ReminderScheduler(
    this._db,
    this._notificationService, {
    DailyFocusReminderService dailyService = const DailyFocusReminderService(),
    MotivationNotificationService motivationService =
        const MotivationNotificationService(),
  })  : _repo = ReminderPreferencesRepository(_db),
        _dailyService = dailyService,
        _motivationService = motivationService;

  static const int dailyFocusNotificationId = 2001;
  static const int motivationIdStart = 2101;
  static const int motivationSlotCapacity = 24;
  static const String dailyFocusPayload = 'daily_focus';
  static const String motivationPayload = 'motivation';

  final AppDatabase _db;
  final NotificationService _notificationService;
  final ReminderPreferencesRepository _repo;
  final DailyFocusReminderService _dailyService;
  final MotivationNotificationService _motivationService;

  /// Persists updated [preferences] to Drift/SQLite and immediately reconciles
  /// all OS schedules cleanly.
  Future<ReminderScheduleResult> updateAndReschedule(
    ReminderPreferencesModel preferences, {
    DateTime? now,
    bool checkPermission = true,
  }) async {
    await _repo.savePreferences(preferences, recordAudit: true);
    return syncSchedules(now: now, checkPermission: checkPermission);
  }

  /// Cancels any existing Daily Focus & Motivation schedules and re-creates
  /// upcoming slots strictly after [now] according to persisted preferences.
  Future<ReminderScheduleResult> syncSchedules({
    DateTime? now,
    bool checkPermission = true,
  }) async {
    final clockNow = now ?? DateTime.now();
    final prefs = await _repo.getPreferences();
    final tzName = await _notificationService.refreshLocalTimezone();
    final hasPermission = !checkPermission ||
        await _notificationService.areNotificationsEnabled();

    // Always clear previous Daily Focus + Motivation IDs before rescheduling to
    // prevent stale or duplicate notifications when time/frequency changes.
    await _notificationService.cancelNotificationId(dailyFocusNotificationId);
    await _notificationService.cancelNotificationRange(
      motivationIdStart,
      motivationSlotCapacity,
    );

    final quietActiveNow =
        _motivationService.isWithinQuietHours(clockNow, prefs);
    DateTime? dailyNextAt;
    var dailyScheduled = false;
    DateTime? motivationNextAt;
    var motivationScheduledCount = 0;

    if (prefs.dailyFocusEnabled) {
      dailyNextAt = _dailyService.nextOccurrence(
        now: clockNow,
        hour: prefs.dailyFocusHour,
        minute: prefs.dailyFocusMinute,
      );
      if (hasPermission) {
        final msg = await _dailyService.buildPersonalizedMessage(
          db: _db,
          prefs: prefs,
          now: clockNow,
        );
        await _notificationService.scheduleDailySlot(
          id: dailyFocusNotificationId,
          hour: prefs.dailyFocusHour,
          minute: prefs.dailyFocusMinute,
          title: msg.title,
          body: msg.body,
          payload: dailyFocusPayload,
        );
        dailyScheduled = true;
      }
    }

    final motivationSlots = _motivationService.computeUpcomingSlots(
      now: clockNow,
      prefs: prefs,
      horizonHours: 24,
      maxSlots: 16,
    );
    if (motivationSlots.isNotEmpty) {
      motivationNextAt = motivationSlots.first.scheduledAt;
      if (hasPermission) {
        for (var i = 0; i < motivationSlots.length; i++) {
          final slot = motivationSlots[i];
          await _notificationService.scheduleOneShotSlot(
            id: motivationIdStart + i,
            scheduledLocalTime: slot.scheduledAt,
            title: MotivationNotificationService.notificationTitle,
            body: slot.message,
            payload: motivationPayload,
          );
        }
        motivationScheduledCount = motivationSlots.length;
      }
    }

    final updated = prefs.copyWith(
      timezoneName: tzName,
      lastMotivationIndex: motivationSlots.isNotEmpty
          ? motivationSlots.last.messageIndex
          : prefs.lastMotivationIndex,
      lastDailyScheduledAt:
          dailyScheduled ? clockNow.toUtc() : prefs.lastDailyScheduledAt,
      lastMotivationScheduledAt: motivationScheduledCount > 0
          ? clockNow.toUtc()
          : prefs.lastMotivationScheduledAt,
    );
    await _repo.savePreferences(updated, recordAudit: false);

    AppLogger.instance.info(
      'reminder_schedules_synced',
      feature: 'reminders',
      message: 'Daily=${dailyScheduled ? prefs.formattedDailyTime : 'off'}, '
          'Motivation=$motivationScheduledCount slots, TZ=$tzName',
    );

    return ReminderScheduleResult(
      preferences: updated,
      permissionGranted: hasPermission,
      dailyScheduled: dailyScheduled,
      motivationScheduledCount: motivationScheduledCount,
      quietHoursActiveNow: quietActiveNow,
      timezoneName: tzName,
      dailyNextAt: dailyNextAt,
      motivationNextAt: motivationNextAt,
    );
  }

  /// Sends an immediate preview notification for Daily Focus or Motivation.
  Future<void> sendPreviewNotification({
    required bool dailyFocus,
    DateTime? now,
  }) async {
    final prefs = await _repo.getPreferences();
    if (dailyFocus) {
      final msg = await _dailyService.buildPersonalizedMessage(
        db: _db,
        prefs: prefs,
        now: now,
      );
      await _notificationService.showInstantNotification(
        id: 9991,
        title: msg.title,
        body: msg.body,
        payload: dailyFocusPayload,
      );
    } else {
      final nextIdx =
          _motivationService.nextMessageIndex(prefs.lastMotivationIndex);
      await _notificationService.showInstantNotification(
        id: 9992,
        title: MotivationNotificationService.notificationTitle,
        body: MotivationNotificationService.messages[nextIdx],
        payload: motivationPayload,
      );
    }
  }
}

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return ReminderScheduler(
    ref.watch(databaseProvider),
    ref.watch(notificationServiceProvider),
  );
});
