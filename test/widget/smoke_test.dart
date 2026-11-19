import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/app/app.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
  });

  Future<void> pumpPastSplash(WidgetTester tester) async {
    // Advance past splash transition (2.2s)
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('Smoke test - App boots to splash and transitions to dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allActivitiesStreamProvider.overrideWith((ref) => Stream.value([])),
          filteredActivitiesStreamProvider
              .overrideWith((ref) => Stream.value([])),
        ],
        child: const CodeOrbitApp(),
      ),
    );

    // Initial frame on splash screen
    expect(find.text(AppStrings.appName.toUpperCase()), findsOneWidget);

    await pumpPastSplash(tester);

    // Navigates to dashboard with empty state
    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.emptyDashboardTitle), findsOneWidget);
    expect(find.text(AppStrings.logProblem), findsOneWidget);
  });

  group('Overflow verification tests at multiple phone widths and text scales', () {
    const testWidths = [320.0, 360.0, 412.0];

    for (final width in testWidths) {
      testWidgets('Renders dashboard at width ${width}px and 1.3x text scale without error',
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
              overrides: [
                allActivitiesStreamProvider
                    .overrideWith((ref) => Stream.value([])),
                filteredActivitiesStreamProvider
                    .overrideWith((ref) => Stream.value([])),
              ],
              child: const CodeOrbitApp(),
            ),
          ),
        );

        await pumpPastSplash(tester);

        // Expect no RenderFlex overflows
        expect(tester.takeException(), isNull);
        expect(find.text(AppStrings.emptyDashboardTitle), findsOneWidget);
      });
    }
  });
}
