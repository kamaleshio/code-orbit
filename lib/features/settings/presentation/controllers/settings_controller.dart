import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/main.dart';

final reminderSettingsStreamProvider =
    StreamProvider<ReminderSettingsEntry?>((ref) {
  final db = ref.watch(databaseProvider);
  return db.reminderSettingsDao.watchSettings();
});

class WeeklyGoalNotifier extends StateNotifier<int> {
  WeeklyGoalNotifier() : super(5) {
    _load();
  }

  static const _key = 'weekly_goal';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = prefs.getInt(_key) ?? 5;
    } catch (_) {}
  }

  Future<void> setGoal(int goal) async {
    state = goal;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, goal);
    } catch (_) {}
  }
}

final weeklyGoalProvider =
    StateNotifierProvider<WeeklyGoalNotifier, int>((ref) {
  return WeeklyGoalNotifier();
});

class SettingsRepository {
  SettingsRepository(this._db, this._notificationService);

  final AppDatabase _db;
  final NotificationService _notificationService;

  Future<void> updateReminder({
    required bool isEnabled,
    required int hour,
    required int minute,
  }) async {
    if (isEnabled) {
      final granted = await _notificationService.requestPermission();
      if (!granted) {
        // Permission denied by user
        await _db.reminderSettingsDao.saveSettings(
          ReminderSettingsCompanion(
            isEnabled: const Value(false),
            hour: Value(hour),
            minute: Value(minute),
          ),
        );
        return;
      }
      await _notificationService.scheduleDailyReminder(
        hour: hour,
        minute: minute,
      );
    } else {
      await _notificationService.cancelAll();
    }

    await _db.reminderSettingsDao.saveSettings(
      ReminderSettingsCompanion(
        isEnabled: Value(isEnabled),
        hour: Value(hour),
        minute: Value(minute),
      ),
    );
  }

  Future<void> clearAllData() async {
    await _db.activityDao.deleteAllActivities();
    await _notificationService.cancelAll();
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final notif = ref.watch(notificationServiceProvider);
  return SettingsRepository(db, notif);
});
