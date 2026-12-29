import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/app_logger.dart';

/// Manages database migrations with optional pre-migration backup,
/// atomic SQLite transaction execution, and rollback restoration on failure.
class MigrationManager {
  const MigrationManager._();

  /// Executes [performMigration] inside a single SQLite transaction.
  ///
  /// When [backupDirectory] is provided, writes a pre-migration snapshot inside
  /// that directory (never polluting the current working directory).
  /// If [performMigration] fails, SQLite rolls back the transaction and
  /// [onRollback] is invoked if supplied.
  static Future<void> migrateWithRollback({
    required AppDatabase db,
    required int fromVersion,
    required int toVersion,
    required Future<void> Function() performMigration,
    Future<void> Function()? onRollback,
    Directory? backupDirectory,
  }) async {
    if (backupDirectory != null) {
      try {
        final rawPath = backupDirectory.path;
        if (rawPath.contains('\x00') || rawPath.contains(';')) {
          throw const FormatException('Unsafe backup directory path.');
        }
        final backupFile =
            '$rawPath${Platform.pathSeparator}code_orbit_backup_v$fromVersion.db';
        await db.customStatement('VACUUM INTO ?;', [backupFile]);
        AppLogger.instance.info(
          'migration_backup_created',
          feature: 'database_migration',
          message:
              'Pre-migration snapshot saved for schema upgrade $fromVersion -> $toVersion.',
        );
      } catch (e) {
        AppLogger.instance.warning(
          'migration_backup_skipped',
          feature: 'database_migration',
          error: e,
        );
      }
    }

    try {
      await db.transaction(() async {
        await performMigration();
      });
    } catch (e, stack) {
      AppLogger.instance.error(
        'migration_aborted_rolling_back',
        feature: 'database_migration',
        error: e,
        stackTrace: stack,
        message:
            'Migration $fromVersion -> $toVersion failed! Transaction rolled back.',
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
