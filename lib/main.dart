import 'dart:async';
import 'dart:ui';

import 'package:codeorbit/app/app.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/error_spike_tracker.dart';
import 'package:codeorbit/core/services/health_service.dart';
import 'package:codeorbit/core/services/log_rotation_service.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/session_tracker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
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

  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.instance.error(
      'platform_dispatcher_error',
      error: error,
    );
    errorSpikeTracker.recordError();
    return true;
  };

  AppLifecycleListener(
    onExitRequested: () async {
      await sessionTracker.recordCleanExit();
      return AppExitResponse.exit;
    },
    onPause: () {
      unawaited(sessionTracker.recordCleanExit());
    },
    onResume: () {
      unawaited(sessionTracker.startSession());
    },
  );

  final db = AppDatabase();
  final notificationService = NotificationService();
  await notificationService.initialize();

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
      healthServiceProvider.overrideWithValue(healthService),
    ],
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CodeOrbitApp(),
    ),
  );
}
