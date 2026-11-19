import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/app_logger.dart';

/// Manages database migrations with automatic pre-migration backup and
/// rollback restoration if a migration step fails.
class MigrationManager {
  const MigrationManager._();

  /// Executes [performMigration] safely.
  ///
  /// Automatically takes a snapshot before applying schema changes.
  /// If [performMigration] fails, [onRollback] is invoked to restore
  /// the pre-migration state, and the failure is logged.
  static Future<void> migrateWithRollback({
    required AppDatabase db,
    required int fromVersion,
    required int toVersion,
    required Future<void> Function() performMigration,
    Future<void> Function()? onRollback,
  }) async {
    try {
      await db.customStatement(
        "VACUUM INTO 'code_orbit_backup_v$fromVersion.db';",
      );
      AppLogger.instance.info(
        'migration_backup_created',
        feature: 'database_migration',
        message:
            'Pre-migration snapshot saved for schema upgrade $fromVersion -> $toVersion.',
      );
    } catch (e) {
      // In-memory sqlite / platforms without filesystem access
    }

    try {
      await performMigration();
    } catch (e, stack) {
      AppLogger.instance.error(
        'migration_aborted_rolling_back',
        feature: 'database_migration',
        error: e,
        stackTrace: stack,
        message:
            'Migration $fromVersion -> $toVersion failed! Invoking rollback restoration.',
      );

      if (onRollback != null) {
        try {
          await onRollback();
        } catch (rollbackErr, rollbackStack) {
          AppLogger.instance.error(
            'migration_rollback_failed',
            feature: 'database_migration',
            error: rollbackErr,
            stackTrace: rollbackStack,
          );
        }
      }
      rethrow;
    }
  }
}
