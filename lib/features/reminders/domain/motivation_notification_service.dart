import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/features/reminders/data/reminder_preferences_repository.dart';

class MotivationScheduledSlot {
  const MotivationScheduledSlot({
    required this.scheduledAt,
    required this.messageIndex,
    required this.message,
  });

  final DateTime scheduledAt;
  final int messageIndex;
  final String message;
}

/// Manages automated motivational reminders, message rotation without consecutive
/// repeats, frequency intervals, and strict quiet-hours deferral.
class MotivationNotificationService {
  const MotivationNotificationService();

  static const String notificationTitle = 'CodeOrbit — Stay in Orbit';

  static const List<String> messages = <String>[
    'One problem today. One step closer to mastery.',
    'Consistency beats intensity. Keep your coding streak alive!',
    "You don't need to solve everything today. Just keep improving.",
    'Every difficult problem makes you a stronger developer.',
    'Your future self will thank you for practising today.',
    'Small progress is still progress. Keep going!',
    'Think. Code. Debug. Repeat.',
    'Your next breakthrough could be one problem away.',
    "Don't break the chain. Keep your developer journey moving.",
    'Stay curious. Stay consistent. Keep building.',
    'Twenty focused minutes sharpens your problem-solving instincts.',
    'Read carefully, trace examples, and trust the fundamentals.',
    'Clean logic comes from steady daily reps, not burnout.',
    "Turn tough edge cases into tomorrow's confidence.",
  ];

  /// Selects the next message index sequentially avoiding immediate repetition.
  int nextMessageIndex(int lastIndex) {
    if (messages.isEmpty) return 0;
    return (lastIndex + 1) % messages.length;
  }

  /// Checks whether [time] falls inside configured quiet hours.
  bool isWithinQuietHours(DateTime time, ReminderPreferencesModel prefs) {
    return NotificationService.isTimeWithinQuietHours(
      hour: time.hour,
      minute: time.minute,
      quietHoursEnabled: prefs.quietHoursEnabled,
      quietStartHour: prefs.quietStartHour,
      quietStartMinute: prefs.quietStartMinute,
      quietEndHour: prefs.quietEndHour,
      quietEndMinute: prefs.quietEndMinute,
    );
  }

  /// Computes upcoming motivational reminder slots strictly AFTER [now], skipping
  /// quiet hours (never emitting a backlog for past missed intervals).
  List<MotivationScheduledSlot> computeUpcomingSlots({
    required DateTime now,
    required ReminderPreferencesModel prefs,
    int horizonHours = 24,
    int maxSlots = 16,
  }) {
    final freq = prefs.effectiveMotivationFrequency;
    if (!prefs.motivationEnabled || freq == MotivationFrequency.disabled) {
      return const [];
    }

    final horizonEnd = now.add(Duration(hours: horizonHours));
    final slots = <MotivationScheduledSlot>[];
    var msgIdx = prefs.lastMotivationIndex;

    if (freq == MotivationFrequency.onceDaily) {
      // Mid-day motivation anchor at 2:00 PM local time (or deferred out of quiet hours)
      var candidate = DateTime(now.year, now.month, now.day, 14, 0);
      if (!candidate.isAfter(now)) {
        candidate = candidate.add(const Duration(days: 1));
      }
      candidate = _advancePastQuietHours(candidate, prefs);
      if (!candidate.isAfter(horizonEnd)) {
        msgIdx = nextMessageIndex(msgIdx);
        slots.add(
          MotivationScheduledSlot(
            scheduledAt: candidate,
            messageIndex: msgIdx,
            message: messages[msgIdx],
          ),
        );
      }
      return slots;
    }

    final interval = freq.interval!;
    // Start cleanly at the next whole-hour cadence strictly after `now` so
    // rescheduling updates predictably without past-due backlog bursts.
    var cursor = DateTime(now.year, now.month, now.day, now.hour)
        .add(const Duration(hours: 1));
    var safety = 0;

    while (
        !cursor.isAfter(horizonEnd) && slots.length < maxSlots && safety < 96) {
      safety++;
      if (!isWithinQuietHours(cursor, prefs)) {
        msgIdx = nextMessageIndex(msgIdx);
        slots.add(
          MotivationScheduledSlot(
            scheduledAt: cursor,
            messageIndex: msgIdx,
            message: messages[msgIdx],
          ),
        );
        cursor = cursor.add(interval);
      } else {
        // Defer cleanly past quiet hours in 15-minute increments without
        // piling up a backlog of suppressed reminders.
        cursor = _advancePastQuietHours(cursor, prefs);
      }
    }

    return slots;
  }

  DateTime _advancePastQuietHours(
    DateTime start,
    ReminderPreferencesModel prefs,
  ) {
    if (!prefs.quietHoursEnabled) return start;
    var cursor = start;
    for (var i = 0; i < 96; i++) {
      if (!isWithinQuietHours(cursor, prefs)) {
        return cursor;
      }
      cursor = cursor.add(const Duration(minutes: 15));
    }
    return start;
  }
}
