import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/tables/repo_settings_table.dart';
import 'package:drift/drift.dart';

part 'repo_settings_dao.g.dart';

@DriftAccessor(tables: [RepoSettings])
class RepoSettingsDao extends DatabaseAccessor<AppDatabase>
    with _$RepoSettingsDaoMixin {
  RepoSettingsDao(super.db);

  Future<RepoSettingsEntry> getSettings() async {
    final entry = await (select(repoSettings)
          ..where((t) => t.id.equals('default')))
        .getSingleOrNull();

    if (entry != null) return entry;

    const defaultEntry = RepoSettingsCompanion(
      id: Value('default'),
      repoOwner: Value(''),
      repoName: Value(''),
      defaultBranch: Value('main'),
      syncFolder: Value('solutions'),
      useDifficultyFolders: Value(true),
      useLanguageFolders: Value(false),
      useTimestampFilenames: Value(false),
      commitMessageTemplate:
          Value('{platform} {number} {problem} - Code Orbit'),
      repeatSolvePolicy: Value('update_all'),
      syncReadme: Value(true),
      syncNotesAndSketches: Value(true),
    );
    await into(repoSettings).insert(defaultEntry);
    return (select(repoSettings)..where((t) => t.id.equals('default')))
        .getSingle();
  }

  Stream<RepoSettingsEntry> watchSettings() {
    return (select(repoSettings)..where((t) => t.id.equals('default')))
        .watchSingleOrNull()
        .asyncMap((entry) async => entry ?? await getSettings());
  }

  Future<void> updateSettings(RepoSettingsCompanion companion) {
    return into(repoSettings).insertOnConflictUpdate(
      companion.copyWith(
        id: const Value('default'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
