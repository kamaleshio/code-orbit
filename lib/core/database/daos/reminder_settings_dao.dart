import 'package:drift/drift.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/tables/reminder_settings_table.dart';

part 'reminder_settings_dao.g.dart';

@DriftAccessor(tables: [ReminderSettings])
class ReminderSettingsDao extends DatabaseAccessor<AppDatabase>
    with _$ReminderSettingsDaoMixin {
  ReminderSettingsDao(super.db);

  Stream<ReminderSettingsEntry?> watchSettings() {
    return (select(reminderSettings)..limit(1)).watchSingleOrNull();
  }

  Future<ReminderSettingsEntry?> getSettings() {
    return (select(reminderSettings)..limit(1)).getSingleOrNull();
  }

  Future<int> saveSettings(ReminderSettingsCompanion settings) async {
    final existing = await getSettings();
    if (existing == null) {
      return into(reminderSettings).insert(settings);
    } else {
      return (update(reminderSettings)
            ..where((tbl) => tbl.id.equals(existing.id)))
          .write(settings);
    }
  }
}
