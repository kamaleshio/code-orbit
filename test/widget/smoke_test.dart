import 'package:codeorbit/app/app.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/legal/services/consent_service.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase testDb;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    testDb = AppDatabase.forTesting(NativeDatabase.memory());
    await ConsentService(testDb).acceptMandatoryPolicies(
      userLabel: 'SmokeTest',
      acceptanceMethod: 'test_fixture',
    );
  });

  tearDown(() async {
    await testDb.close();
  });

  Future<void> pumpPastSplash(WidgetTester tester) async {
    // Advance past splash transition (2.2s)
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  List<Override> createOverrides() {
    return [
      databaseProvider.overrideWithValue(testDb),
      allActivitiesStreamProvider.overrideWith((ref) => Stream.value([])),
      filteredActivitiesStreamProvider.overrideWith((ref) => Stream.value([])),
      connectedAccountsStreamProvider.overrideWith((ref) => Stream.value([])),
    ];
  }

  testWidgets('Smoke test - App boots to splash and transitions to dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(),
        child: const CodeOrbitApp(),
      ),
    );

    // Initial frame on splash screen -> Terminal Build -> Centered Keycap Reveal
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('orb@local:~'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.text('CO'), findsOneWidget);
    expect(find.text('BIT'), findsOneWidget);

    await pumpPastSplash(tester);

    // Navigates to dashboard with empty state
    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.emptyDashboardTitle), findsOneWidget);
    expect(find.text(AppStrings.logProblem), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  group('Overflow verification tests at multiple phone widths and text scales',
      () {
    const testWidths = [320.0, 360.0, 412.0];

    for (final width in testWidths) {
      testWidgets(
          'Renders dashboard at width ${width}px and 1.3x text scale without error',
          (WidgetTester tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(1.3),
            ),
            child: ProviderScope(
              overrides: createOverrides(),
              child: const CodeOrbitApp(),
            ),
          ),
        );

        await pumpPastSplash(tester);

        // Expect no RenderFlex overflows
        expect(tester.takeException(), isNull);
        expect(find.text(AppStrings.emptyDashboardTitle), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      });
    }
  });
}
