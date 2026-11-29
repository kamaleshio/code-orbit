import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/migration_manager.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Database Migration v2 -> v3', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('v3 schema opens with all extended tables and indices', () async {
      // Force database to open and execute migrations
      final result =
          await db.customSelect('PRAGMA table_info(activities);').get();
      final columnNames = result.map((row) => row.read<String>('name')).toSet();

      // Verify v3 integration columns exist on activities table
      expect(columnNames, contains('source'));
      expect(columnNames, contains('external_id'));
      expect(columnNames, contains('problem_number'));
      expect(columnNames, contains('slug'));
      expect(columnNames, contains('solved_at'));
      expect(columnNames, contains('language'));
      expect(columnNames, contains('runtime_ms'));
      expect(columnNames, contains('runtime_percentile'));
      expect(columnNames, contains('memory_bytes'));
      expect(columnNames, contains('memory_percentile'));
      expect(columnNames, contains('tags'));
      expect(columnNames, contains('solution_code'));
      expect(columnNames, contains('github_sync_state'));
      expect(columnNames, contains('github_path'));
      expect(columnNames, contains('github_commit_sha'));
      expect(columnNames, contains('last_pushed_content_hash'));

      // Verify new v3 tables exist
      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table';",
          )
          .get();
      final tableNames = tables.map((row) => row.read<String>('name')).toSet();

      expect(tableNames, contains('connected_accounts'));
      expect(tableNames, contains('scratchpad_notes'));
      expect(tableNames, contains('sketches'));
      expect(tableNames, contains('topic_notes'));
      expect(tableNames, contains('user_templates'));
      expect(tableNames, contains('repo_settings'));

      // Verify repo settings default entry can be accessed
      final settings = await db.repoSettingsDao.getSettings();
      expect(settings.defaultBranch, 'main');
      expect(settings.syncFolder, 'solutions');
      expect(settings.useDifficultyFolders, isTrue);
    });

    test('migration rollback activates on schema upgrade failure', () async {
      var rollbackTriggered = false;

      await expectLater(
        () => MigrationManager.migrateWithRollback(
          db: db,
          fromVersion: 2,
          toVersion: 3,
          performMigration: () async {
            throw Exception('Simulated disk failure during v3 migration');
          },
          onRollback: () async {
            rollbackTriggered = true;
          },
        ),
        throwsA(isA<Exception>()),
      );

      expect(rollbackTriggered, isTrue);
    });
  });
}
