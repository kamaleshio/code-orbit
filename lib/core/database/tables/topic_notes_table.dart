import 'package:drift/drift.dart';

@DataClassName('TopicNoteEntry')
class TopicNotes extends Table {
  TextColumn get topic => text()(); // e.g. 'Dynamic Programming', 'Graph'
  TextColumn get contentMarkdown => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {topic};
}
