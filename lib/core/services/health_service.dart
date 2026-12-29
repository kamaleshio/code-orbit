import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/core/services/error_spike_tracker.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/session_tracker.dart';
import 'package:codeorbit/core/services/storage_guard.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DiagnosticsIntegrationStatus {
  const DiagnosticsIntegrationStatus({
    required this.leetCodeStatus,
    required this.codeforcesStatus,
    required this.gitHubStatus,
    required this.pendingPushQueueLength,
  });

  final String leetCodeStatus;
  final String codeforcesStatus;
  final String gitHubStatus;
  final int pendingPushQueueLength;
}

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
    this.integrations,
  });

  final bool isHealthy;
  final String dbIntegrity;
  final int schemaVersion;
  final int expectedSchemaVersion;
  final String notificationStatus;
  final int? availableDiskSpaceMb;
  final SessionStats sessionStats;
  final bool hasErrorSpike;
  final DateTime timestamp;
  final DiagnosticsIntegrationStatus? integrations;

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
/// disk headroom, session stability, integration state, and notifications.
class HealthService {
  HealthService({
    required this.db,
    required this.sessionTracker,
    this.notificationService,
    this.errorTracker,
    this.diskSpaceProvider,
  });

  final AppDatabase db;
  final SessionTracker sessionTracker;
  final NotificationService? notificationService;
  final ErrorSpikeTracker? errorTracker;
  final Future<int?> Function()? diskSpaceProvider;

  static const int currentExpectedSchemaVersion = 11;

  Future<HealthCheckResult> performHealthCheck() async {
    final now = DateTime.now();

    final dbStatusFuture = () async {
      try {
        final rows = await db.customSelect('PRAGMA quick_check;').get();
        if (rows.isNotEmpty && rows.first.data.values.isNotEmpty) {
          return rows.first.data.values.first.toString();
        }
        return 'empty_result';
      } catch (e) {
        return 'error: ${e.runtimeType}';
      }
    }();

    final schemaVerFuture = () async {
      try {
        final verRows = await db.customSelect('PRAGMA user_version;').get();
        if (verRows.isNotEmpty && verRows.first.data.values.isNotEmpty) {
          return int.tryParse(verRows.first.data.values.first.toString()) ?? 0;
        }
        return 0;
      } catch (_) {
        return -1;
      }
    }();

    final notifStatus = (notificationService?.isInitialized ?? false)
        ? 'Initialized'
        : 'Pending / Web Preview';

    final freeSpaceFuture =
        (diskSpaceProvider ?? StorageGuard.getAvailableDiskSpaceMb)();

    final integrationsFuture = () async {
      try {
        final repo = CodeOrbitRepository(db);
        final results = await Future.wait<Object?>([
          repo.getConnectedAccounts(),
          repo.getRepoSettings(),
          repo.getPendingPushQueueCount(),
        ]);
        final accounts = results[0]! as List<ConnectedAccountEntry>;
        final repoSettings = results[1]! as RepoSettingsEntry;
        final pendingCount = results[2]! as int;

        final lc = accounts.where((a) => a.platform == 'leetcode').firstOrNull;
        final cf =
            accounts.where((a) => a.platform == 'codeforces').firstOrNull;
        final gh = accounts.where((a) => a.platform == 'github').firstOrNull;

        final lcText =
            lc != null ? 'Connected (@${lc.username})' : 'Disconnected';
        final cfText =
            cf != null ? 'Connected (@${cf.username})' : 'Disconnected';
        final ghText = repoSettings.repoName.isNotEmpty
            ? '${repoSettings.repoOwner}/${repoSettings.repoName}'
            : (gh != null ? 'Connected (@${gh.username})' : 'Unconfigured');

        return DiagnosticsIntegrationStatus(
          leetCodeStatus: lcText,
          codeforcesStatus: cfText,
          gitHubStatus: ghText,
          pendingPushQueueLength: pendingCount,
        );
      } catch (_) {
        return null;
      }
    }();

    final [dbStatusRaw, schemaVerRaw, freeSpaceRaw, integrationsRaw] =
        await Future.wait<Object?>([
      dbStatusFuture,
      schemaVerFuture,
      freeSpaceFuture,
      integrationsFuture,
    ]);
    final dbStatus = dbStatusRaw! as String;
    final schemaVer = schemaVerRaw! as int;
    final freeSpace = freeSpaceRaw as int?;
    final integrations = integrationsRaw as DiagnosticsIntegrationStatus?;

    // 6. Session Stats & Error Spike
    final stats = sessionTracker.getStats();
    final hasSpike = errorTracker?.hasSpike() ?? false;

    final diskHealthy = freeSpace == null || freeSpace > 10;
    final isHealthy = dbStatus.toLowerCase() == 'ok' &&
        schemaVer == currentExpectedSchemaVersion &&
        diskHealthy &&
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
      integrations: integrations,
    );
  }
}

final healthServiceProvider = Provider<HealthService>((ref) {
  throw UnimplementedError('healthServiceProvider must be overridden');
});
