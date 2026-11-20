import 'package:drift/drift.dart';

@DataClassName('ReminderSettingsEntry')
class ReminderSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(false))();
  IntColumn get hour => integer().withDefault(const Constant(20))();
  IntColumn get minute => integer().withDefault(const Constant(0))();
  TextColumn get repeatDays =>
      text().withDefault(const Constant('1,2,3,4,5,6,7'))();
  TextColumn get customMessage => text()
      .withDefault(const Constant('Time to keep your streak in orbit!'))();
}
