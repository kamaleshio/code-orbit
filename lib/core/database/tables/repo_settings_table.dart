import 'package:drift/drift.dart';

@DataClassName('RepoSettingsEntry')
class RepoSettings extends Table {
  TextColumn get id => text().withDefault(const Constant('default'))();
  TextColumn get repoOwner => text().withDefault(const Constant(''))();
  TextColumn get repoName => text().withDefault(const Constant(''))();
  TextColumn get defaultBranch => text().withDefault(const Constant('main'))();
  TextColumn get syncFolder =>
      text().withDefault(const Constant('solutions'))();
  BoolColumn get useDifficultyFolders =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get useLanguageFolders =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get useTimestampFilenames =>
      boolean().withDefault(const Constant(false))();
  TextColumn get commitMessageTemplate => text().withDefault(
        const Constant('{platform} {number} {problem} - Code Orbit'),
      )();
  TextColumn get repeatSolvePolicy => text().withDefault(
      const Constant('update_all'))(); // 'update_all', 'first_only'
  BoolColumn get syncReadme => boolean().withDefault(const Constant(true))();
  BoolColumn get syncNotesAndSketches =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
