import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/data/secure_store/session_wipe_service.dart';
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
    await _db.transaction(() async {
      await _db.delete(_db.activities).go();
      await _db.delete(_db.connectedAccounts).go();
      await _db.delete(_db.repoSettings).go();
      await _db.delete(_db.reminderSettings).go();
      await _db.delete(_db.scratchpadNotes).go();
      await _db.delete(_db.sketches).go();
      await _db.delete(_db.topicNotes).go();
      await _db.delete(_db.userTemplates).go();
      await _db.delete(_db.stoneStates).go();
      await _db.delete(_db.badgeStates).go();
      await _db.delete(_db.exoStates).go();
    });

    for (final rawTable in const ['tombstones', 'deleted_entities']) {
      try {
        await _db.customStatement('DELETE FROM $rawTable;');
      } catch (_) {}
    }

    try {
      await SecureStore().deleteAllCredentials();
      await const SessionWipeService().clearWebViewData();
    } catch (_) {}

    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in const [
        'stardust_spent_amount',
        'unlocked_ring_skins',
        'equipped_ring_skin',
        'equipped_title_id',
        'equipped_companion_id',
        'cloud_sync_signed_in',
        'cloud_sync_email',
        'cloud_sync_account_id',
        'cloud_sync_last_synced',
        'cloud_sync_devices',
        'user_display_name',
        'weekly_goal',
        'collection_star_map_explainer_dismissed',
        'collection_streak_fleet_explainer_dismissed',
        'profile_banner_dismissed',
        'github_push_consent_granted',
      ]) {
        await prefs.remove(key);
      }
    } catch (_) {}

    await _notificationService.cancelAll();
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final notif = ref.watch(notificationServiceProvider);
  return SettingsRepository(db, notif);
});
