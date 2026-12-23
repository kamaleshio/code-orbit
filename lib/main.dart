import 'dart:async';
import 'dart:ui';

import 'package:codeorbit/app/app.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/background_sync_service.dart';
import 'package:codeorbit/core/services/error_spike_tracker.dart';
import 'package:codeorbit/core/services/health_service.dart';
import 'package:codeorbit/core/services/log_rotation_service.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/session_tracker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/widgets/app_recovery_screen.dart';
import 'package:codeorbit/features/reminders/data/reminder_scheduler.dart';
import 'package:codeorbit/features/reminders/data/reminder_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final sessionTrackerProvider = Provider<SessionTracker>((ref) {
  throw UnimplementedError('sessionTrackerProvider must be overridden');
});

Future<void> main() async {
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    final prefs = await SharedPreferences.getInstance();
    final sessionTracker = SessionTracker(prefs);
    await sessionTracker.startSession();

    final logRotationService = LogRotationService();
    AppLogger.instance.addListener((record) {
      unawaited(logRotationService.writeRecord(record));
    });

    FlutterError.onError = (details) {
      AppLogger.instance.error(
        'flutter_error',
        error: details.exception,
        message: details.exceptionAsString(),
      );
      errorSpikeTracker.recordError();
      FlutterError.presentError(details);
    };

    ErrorWidget.builder = (details) => AppRecoveryScreen(details: details);

    PlatformDispatcher.instance.onError = (error, stack) {
      AppLogger.instance.error(
        'platform_dispatcher_error',
        error: error,
      );
      errorSpikeTracker.recordError();
      return true;
    };

    final db = AppDatabase();

    AppLifecycleListener(
      onExitRequested: () async {
        await sessionTracker.recordCleanExit();
        try {
          await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE);');
          await db.close();
        } catch (_) {}
        return AppExitResponse.exit;
      },
      onPause: () {
        unawaited(sessionTracker.recordCleanExit());
        unawaited(
          db
              .customStatement('PRAGMA wal_checkpoint(PASSIVE);')
              .then((_) => null, onError: (_) => null),
        );
      },
      onDetach: () {
        unawaited(sessionTracker.recordCleanExit());
        unawaited(db.close().then((_) => null, onError: (_) => null));
      },
      onResume: () {
        unawaited(sessionTracker.startSession());
      },
    );

    final notificationService = NotificationService();
    await notificationService.initialize();
    try {
      await ReminderService(db, notificationService)
          .rescheduleAllEnabledReminders();
      await ReminderScheduler(db, notificationService).syncSchedules();
    } catch (_) {}

    final backgroundSync = BackgroundSyncService();
    await backgroundSync.initialize();
    await backgroundSync.registerPeriodicSync();

    final healthService = HealthService(
      db: db,
      sessionTracker: sessionTracker,
      notificationService: notificationService,
      errorTracker: errorSpikeTracker,
    );

    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        sessionTrackerProvider.overrideWithValue(sessionTracker),
        notificationServiceProvider.overrideWithValue(notificationService),
        healthServiceProvider.overrideWithValue(healthService),
      ],
    );

    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const CodeOrbitApp(),
      ),
    );
  }, (error, stack) {
    AppLogger.instance.error(
      'zone_error',
      error: error,
      stackTrace: stack,
    );
    errorSpikeTracker.recordError();
  });
}
