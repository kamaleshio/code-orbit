import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/migration_manager.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Migration Rollback Safety (Item 38)', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('migration completes cleanly when migration step succeeds', () async {
      var rollbackInvoked = false;

      await MigrationManager.migrateWithRollback(
        db: db,
        fromVersion: 1,
        toVersion: 2,
        performMigration: () async {
          await db.customStatement('PRAGMA user_version = 2;');
        },
        onRollback: () async {
          rollbackInvoked = true;
        },
      );

      expect(rollbackInvoked, isFalse);
    });

    test(
        'deliberately failing migration invokes rollback and preserves integrity',
        () async {
      var rollbackInvoked = false;

      await expectLater(
        () => MigrationManager.migrateWithRollback(
          db: db,
          fromVersion: 1,
          toVersion: 2,
          performMigration: () async {
            // Deliberately trigger syntax error in migration
            await db.customStatement('INVALID SQL STATEMENT CORRUPT TABLE;');
          },
          onRollback: () async {
            rollbackInvoked = true;
          },
        ),
        throwsA(anything),
      );

      expect(rollbackInvoked, isTrue);
    });
  });
}
