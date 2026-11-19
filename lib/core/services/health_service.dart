import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/error_spike_tracker.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/session_tracker.dart';
import 'package:codeorbit/core/services/storage_guard.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Structured result of the app diagnostic health check.
class HealthCheckResult {
  const HealthCheckResult({
    required this.isHealthy,
    required this.dbIntegrity,
    required this.schemaVersion,
    required this.expectedSchemaVersion,
    required this.notificationStatus,
    required this.availableDiskSpaceMb,
    required this.sessionStats,
    required this.hasErrorSpike,
    required this.timestamp,
  });

  final bool isHealthy;
  final String dbIntegrity;
  final int schemaVersion;
  final int expectedSchemaVersion;
  final String notificationStatus;
  final int availableDiskSpaceMb;
  final SessionStats sessionStats;
  final bool hasErrorSpike;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'isHealthy': isHealthy,
        'dbIntegrity': dbIntegrity,
        'schemaVersion': schemaVersion,
        'expectedSchemaVersion': expectedSchemaVersion,
        'notificationStatus': notificationStatus,
        'availableDiskSpaceMb': availableDiskSpaceMb,
        'sessionStats': sessionStats.toJson(),
        'hasErrorSpike': hasErrorSpike,
        'timestamp': timestamp.toIso8601String(),
      };
}

/// Comprehensive health check service verifying SQLite integrity, migrations,
/// disk headroom, session stability, and notification readiness.
class HealthService {
  HealthService({
    required this.db,
    required this.sessionTracker,
    this.notificationService,
    this.errorTracker,
  });

  final AppDatabase db;
  final SessionTracker sessionTracker;
  final NotificationService? notificationService;
  final ErrorSpikeTracker? errorTracker;

  static const int currentExpectedSchemaVersion = 2;

  Future<HealthCheckResult> performHealthCheck() async {
    final now = DateTime.now();

    // 1. Verify SQLite PRAGMA quick_check
    String dbStatus;
    try {
      final rows = await db.customSelect('PRAGMA quick_check;').get();
      if (rows.isNotEmpty && rows.first.data.values.isNotEmpty) {
        dbStatus = rows.first.data.values.first.toString();
      } else {
        dbStatus = 'empty_result';
      }
    } catch (e) {
      dbStatus = 'error: $e';
    }

    // 2. Verify Schema Version
    var schemaVer = 0;
    try {
      final verRows = await db.customSelect('PRAGMA user_version;').get();
      if (verRows.isNotEmpty && verRows.first.data.values.isNotEmpty) {
        schemaVer =
            int.tryParse(verRows.first.data.values.first.toString()) ?? 0;
      }
    } catch (_) {
      schemaVer = -1;
    }

    // 3. Notification Service Status
    final notifStatus = (notificationService?.isInitialized ?? false)
        ? 'Initialized'
        : 'Pending / Web Preview';

    // 4. Storage Space Check
    final freeSpace = await StorageGuard.getAvailableDiskSpaceMb();

    // 5. Session Stats
    final stats = sessionTracker.getStats();

    // 6. Error Spike
    final hasSpike = errorTracker?.hasSpike() ?? false;

    final isHealthy = dbStatus.toLowerCase() == 'ok' &&
        schemaVer == currentExpectedSchemaVersion &&
        freeSpace > 10 &&
        !hasSpike;

    return HealthCheckResult(
      isHealthy: isHealthy,
      dbIntegrity: dbStatus,
      schemaVersion: schemaVer,
      expectedSchemaVersion: currentExpectedSchemaVersion,
      notificationStatus: notifStatus,
      availableDiskSpaceMb: freeSpace,
      sessionStats: stats,
      hasErrorSpike: hasSpike,
      timestamp: now,
    );
  }
}

final healthServiceProvider = Provider<HealthService>((ref) {
  throw UnimplementedError('healthServiceProvider must be overridden');
});
