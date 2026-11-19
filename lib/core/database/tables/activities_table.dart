import 'package:drift/drift.dart';

@DataClassName('ActivityEntry')
class Activities extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get platform => text()();
  TextColumn get topic => text()();
  TextColumn get difficulty => text()();
  TextColumn get problemUrl => text().nullable()();
  DateTimeColumn get completionDate => dateTime()();
  TextColumn get notes => text().nullable()();
  IntColumn get timeSpentMinutes => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
