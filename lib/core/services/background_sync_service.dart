import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';
import 'package:workmanager/workmanager.dart';

/// Background task identifier.
const String kBackgroundSyncTaskKey = 'com.codeorbit.background_sync_task';
const String kBackgroundSyncUniqueName = 'com.codeorbit.periodic_sync';

/// Top-level callback entry point for Android WorkManager background execution.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    final opId = const Uuid().v4();
    AppLogger.instance.info(
      'background_sync_task_start',
      operationId: opId,
      feature: 'background_sync',
      message: 'WorkManager executing background task: $taskName',
    );

    final db = AppDatabase();
    try {
      final secureStore = SecureStore();
      await secureStore.scrubLegacyLeetCodeSession();
      final syncEngine = SyncEngine(db: db, secureStore: secureStore);
      final accounts = await db.connectedAccountDao.getAllAccounts();

      for (final account in accounts) {
        await syncEngine.syncAccount(
          platform: account.platform,
          operationId: opId,
        );
      }

      // Process due persistent retry entries whose backoff delay has elapsed.
      final dueRetries = await db.foundationDao.getDueRetries();
      for (final retry in dueRetries) {
        try {
          if (retry.taskType == 'platform_sync') {
            final res = await syncEngine.syncAccount(
              platform: retry.id.replaceFirst('sync_', ''),
              operationId: opId,
            );
            if (res.success) {
              await db.foundationDao.removeRetry(retry.id);
            }
          }
        } catch (_) {}
      }

      // Auto-push any pending activities to GitHub
      final gitClient =
          GitDataClient(tokenProvider: secureStore.getGitHubToken);
      final gitHubPipeline = GitHubSyncPipeline(
        db: db,
        gitDataClient: gitClient,
        secureStore: secureStore,
      );
      await gitHubPipeline.pushAllPending(operationId: opId);

      AppLogger.instance.info(
        'background_sync_task_completed',
        operationId: opId,
        feature: 'background_sync',
      );
      return true;
    } catch (e, stack) {
      AppLogger.instance.error(
        'background_sync_task_failed',
        operationId: opId,
        feature: 'background_sync',
        error: e,
        stackTrace: stack,
      );
      return false;
    } finally {
      await db.close();
    }
  });
}

/// Manages background synchronization via Android WorkManager.
///
/// Android platform constraints & caveats documented here:
/// 1. Requires `NetworkType.connected` and `requiresBatteryNotLow: true`.
/// 2. Android WorkManager enforces a 15-minute minimum periodic interval and may
///    defer execution during Doze mode or OEM background battery restrictions.
/// 3. Executes purely headless Dart/SQLite/Dio calls using official APIs
///    (GitHub OAuth Device Flow, GitHub Git Data API, Codeforces REST API).
class BackgroundSyncService {
  BackgroundSyncService({Workmanager? workmanager})
      : _workmanager = workmanager ?? Workmanager();

  static const String workManagerConstraintsSummary =
      'Android WorkManager runs at least every 15 minutes when online and battery '
      'is not low; Doze/OEM power-saving may defer execution.';

  final Workmanager _workmanager;
  static const _uuid = Uuid();

  /// Initializes the background workmanager dispatcher.
  Future<void> initialize() async {
    if (kIsWeb) return; // Background workmanager is mobile-native
    try {
      await _workmanager.initialize(
        callbackDispatcher,
        isInDebugMode: kDebugMode,
      );
      AppLogger.instance.info(
        'background_sync_initialized',
        feature: 'background_sync',
      );
    } catch (e) {
      AppLogger.instance.error(
        'background_sync_init_error',
        feature: 'background_sync',
        error: e,
      );
    }
  }

  /// Registers a periodic sync task scheduled every [frequency] (default 15 minutes,
  /// the Android platform minimum), gated on active network connectivity.
  Future<void> registerPeriodicSync({
    Duration frequency = const Duration(minutes: 15),
  }) async {
    if (kIsWeb) return;
    try {
      await _workmanager.registerPeriodicTask(
        kBackgroundSyncUniqueName,
        kBackgroundSyncTaskKey,
        frequency: frequency,
        initialDelay: const Duration(minutes: 15),
        constraints: Constraints(
          networkType: NetworkType.connected,
          requiresBatteryNotLow: true,
        ),
        existingWorkPolicy: ExistingWorkPolicy.keep,
      );
      AppLogger.instance.info(
        'background_sync_registered',
        feature: 'background_sync',
        message: 'Periodic sync registered: every ${frequency.inMinutes}m',
      );
    } catch (e) {
      AppLogger.instance.error(
        'background_sync_registration_failed',
        feature: 'background_sync',
        error: e,
      );
    }
  }

  /// Manually triggers an immediate one-off background sync task.
  Future<void> triggerOneOffSync() async {
    if (kIsWeb) return;
    try {
      await _workmanager.registerOneOffTask(
        'one_off_${_uuid.v4()}',
        kBackgroundSyncTaskKey,
        constraints: Constraints(
          networkType: NetworkType.connected,
        ),
      );
    } catch (e) {
      AppLogger.instance.error(
        'background_sync_one_off_error',
        feature: 'background_sync',
        error: e,
      );
    }
  }

  /// Cancels all scheduled background sync tasks.
  Future<void> cancelAll() async {
    if (kIsWeb) return;
    try {
      await _workmanager.cancelAll();
      AppLogger.instance.info(
        'background_sync_cancelled',
        feature: 'background_sync',
      );
    } catch (e) {
      AppLogger.instance.error(
        'background_sync_cancel_error',
        feature: 'background_sync',
        error: e,
      );
    }
  }
}
