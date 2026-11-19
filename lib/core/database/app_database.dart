import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:codeorbit/core/database/daos/activity_dao.dart';
import 'package:codeorbit/core/database/daos/reminder_settings_dao.dart';
import 'package:codeorbit/core/database/tables/activities_table.dart';
import 'package:codeorbit/core/database/tables/reminder_settings_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Activities, ReminderSettings],
  daos: [ActivityDao, ReminderSettingsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'code_orbit'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
      );
}
