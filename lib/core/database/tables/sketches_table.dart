import 'package:drift/drift.dart';

@DataClassName('SketchEntry')
@TableIndex(name: 'idx_sketches_slug', columns: {#problemSlug})
class Sketches extends Table {
  TextColumn get id => text()();
  TextColumn get problemSlug => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get strokeDataJson => text().withDefault(const Constant('[]'))();
  TextColumn get svgData => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
