import 'package:drift/drift.dart';

@DataClassName('ScratchpadNoteEntry')
class ScratchpadNotes extends Table {
  TextColumn get problemId => text()(); // e.g. activity id or platform_slug
  TextColumn get platform => text()();
  TextColumn get slug => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {problemId};
}
