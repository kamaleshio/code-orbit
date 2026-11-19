import 'package:codeorbit/core/services/session_tracker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SessionTracker (Item 22)', () {
    late SharedPreferences prefs;
    late SessionTracker tracker;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      tracker = SessionTracker(prefs);
    });

    test('initial state has 100% crash-free rate with zero sessions', () {
      final stats = tracker.getStats();
      expect(stats.totalSessions, 0);
      expect(stats.cleanExits, 0);
      expect(stats.crashesDetected, 0);
      expect(stats.crashFreeRate, 100.0);
    });

    test('clean session records clean exit and maintains 100% crash-free rate',
        () async {
      await tracker.startSession();
      await tracker.recordCleanExit();

      final stats = tracker.getStats();
      expect(stats.totalSessions, 1);
      expect(stats.cleanExits, 1);
      expect(stats.crashesDetected, 0);
      expect(stats.crashFreeRate, 100.0);
    });

    test(
        'detects abnormal termination / crash on next launch if clean exit omitted',
        () async {
      // Session 1 starts but never records clean exit
      await tracker.startSession();

      // Session 2 starts
      await tracker.startSession();
      await tracker.recordCleanExit();

      final stats = tracker.getStats();
      expect(stats.totalSessions, 2);
      expect(stats.cleanExits, 1);
      expect(stats.crashesDetected, 1);
      expect(stats.crashFreeRate, 50.0);
    });
  });
}
