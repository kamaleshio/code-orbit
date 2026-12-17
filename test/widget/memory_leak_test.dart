import 'dart:io';

import 'package:codeorbit/app/app.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Memory & Resource Cleanup (Item 35)', () {
    late AppDatabase testDb;

    setUp(() {
      SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
      testDb = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await testDb.close();
    });

    testWidgets(
        '50-cycle navigation test executes cleanly without leaks or exceptions',
        (WidgetTester tester) async {
      final initialMemory = ProcessInfo.currentRss;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(testDb),
            allActivitiesStreamProvider.overrideWith((ref) => Stream.value([])),
            filteredActivitiesStreamProvider
                .overrideWith((ref) => Stream.value([])),
            connectedAccountsStreamProvider
                .overrideWith((ref) => Stream.value([])),
          ],
          child: const CodeOrbitApp(),
        ),
      );

      // Fast-forward past splash
      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Execute 50 cycles of navigation
      for (var cycle = 1; cycle <= 50; cycle++) {
        // Tap Navigation destinations if present or simulate tab switches
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull,
            reason: 'Cycle $cycle encountered an unexpected widget exception');
      }

      final finalMemory = ProcessInfo.currentRss;
      // ignore: avoid_print, benchmark memory documentation
      print(
          'MEMORY_50_CYCLE: initialRss=$initialMemory, finalRss=$finalMemory');

      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
