import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/error_spike_tracker.dart';
import 'package:codeorbit/core/services/health_service.dart';
import 'package:codeorbit/core/services/session_tracker.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('HealthService (Item 21)', () {
    late AppDatabase db;
    late SessionTracker sessionTracker;
    late ErrorSpikeTracker errorTracker;
    late HealthService healthService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      sessionTracker = SessionTracker(prefs);
      await sessionTracker.startSession();
      await sessionTracker.recordCleanExit();

      errorTracker = ErrorSpikeTracker();
      db = AppDatabase.forTesting(NativeDatabase.memory());

      healthService = HealthService(
        db: db,
        sessionTracker: sessionTracker,
        errorTracker: errorTracker,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('verifies PRAGMA quick_check and schema version match', () async {
      final result = await healthService.performHealthCheck();

      expect(result.isHealthy, isTrue);
      expect(result.dbIntegrity, 'ok');
      expect(result.schemaVersion, 10);
      expect(result.expectedSchemaVersion, 10);
      expect(result.sessionStats.totalSessions, 1);
      expect(result.hasErrorSpike, isFalse);
    });

    test('detects degraded state when error spike is active', () async {
      for (var i = 0; i < 5; i++) {
        errorTracker.recordError();
      }

      final result = await healthService.performHealthCheck();
      expect(result.hasErrorSpike, isTrue);
      expect(result.isHealthy, isFalse);
    });
  });
}
