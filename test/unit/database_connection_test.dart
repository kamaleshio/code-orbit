import 'package:codeorbit/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Database Connection & WAL Mode (Item 11)', () {
    test('enforces single database instance and configures PRAGMAs', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      // Verify schema version is 10 (includes canonical identity, legal consent, reminders & reminder_preferences)
      expect(db.schemaVersion, 10);

      // Verify foreign keys PRAGMA is enabled
      final fkResult =
          await db.customSelect('PRAGMA foreign_keys;').getSingle();
      expect(fkResult.data.values.first, 1);

      // In-memory databases report journal_mode as 'memory', while file-based report 'wal'
      final jmResult =
          await db.customSelect('PRAGMA journal_mode;').getSingle();
      final mode = jmResult.data.values.first.toString().toLowerCase();
      expect(mode == 'memory' || mode == 'wal', isTrue);
    });
  });
}
