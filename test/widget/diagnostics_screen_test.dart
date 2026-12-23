import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/error_spike_tracker.dart';
import 'package:codeorbit/core/services/health_service.dart';
import 'package:codeorbit/core/services/session_tracker.dart';
import 'package:codeorbit/features/settings/presentation/diagnostics_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('DiagnosticsScreen Widget (Items 21, 23, 26, 33)', () {
    late AppDatabase db;
    late SessionTracker sessionTracker;
    late HealthService healthService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      sessionTracker = SessionTracker(prefs);
      await sessionTracker.startSession();
      await sessionTracker.recordCleanExit();

      db = AppDatabase.forTesting(NativeDatabase.memory());
      errorSpikeTracker.clear();

      healthService = HealthService(
        db: db,
        sessionTracker: sessionTracker,
        errorTracker: errorSpikeTracker,
        diskSpaceProvider: () async => 512,
      );
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets('renders healthy diagnostics and latency profiling metrics',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            healthServiceProvider.overrideWithValue(healthService),
          ],
          child: const MaterialApp(
            home: DiagnosticsScreen(),
          ),
        ),
      );

      for (var i = 0;
          i < 20 && find.text('System Status').evaluate().isEmpty;
          i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pump();
      }

      expect(find.text('Diagnostics & Health'), findsOneWidget);
      expect(find.text('System Status'), findsOneWidget);
      expect(find.text('HEALTHY'), findsOneWidget);
      expect(find.text('ok'), findsOneWidget);
      expect(find.text('v10'), findsOneWidget);
      expect(find.text('Latency Profiler (p50 / p95)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Export Diagnostics & Logs'),
        200,
      );
      expect(find.text('Export Diagnostics & Logs'), findsOneWidget);
    });

    testWidgets('renders error spike alert banner when error spike is active',
        (tester) async {
      // Simulate 5 errors to trip the spike tracker
      for (var i = 0; i < 5; i++) {
        errorSpikeTracker.recordError();
      }

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            healthServiceProvider.overrideWithValue(healthService),
            errorSpikeProvider.overrideWith(
              (ref) => ErrorSpikeNotifier(errorSpikeTracker),
            ),
          ],
          child: const MaterialApp(
            home: DiagnosticsScreen(),
          ),
        ),
      );

      for (var i = 0;
          i < 20 && find.text('System Status').evaluate().isEmpty;
          i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pump();
      }

      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(find.textContaining('Elevated error rate'), findsOneWidget);
      expect(find.text('DEGRADED'), findsOneWidget);
    });
  });
}
