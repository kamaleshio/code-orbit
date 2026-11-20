import 'package:drift/drift.dart';

@DataClassName('UserTemplateEntry')
@TableIndex(name: 'idx_templates_topic_lang', columns: {#topic, #language})
class UserTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get topic => text()();
  TextColumn get language => text()();
  TextColumn get templateName => text()();
  TextColumn get code => text().withDefault(const Constant(''))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
