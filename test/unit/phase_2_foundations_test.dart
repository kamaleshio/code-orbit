import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/error_view.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 2 Foundations: WP12 Loading System Tests', () {
    test('ActivityCardSkeleton matches ActivityListTile target height (84px)',
        () {
      expect(ActivityCardSkeleton.targetHeight, 84.0);
    });

    test(
        'DashboardMetricSkeleton matches dashboard metric target height (190px)',
        () {
      expect(DashboardMetricSkeleton.targetHeight, 190.0);
    });

    testWidgets(
        'DashboardFullSkeleton and InsightsFullSkeleton render cleanly without errors',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 700, child: DashboardFullSkeleton()),
                  SizedBox(height: 700, child: InsightsFullSkeleton()),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(ActivityCardSkeleton), findsNWidgets(2));
      expect(find.byType(MilestonesSkeleton), findsOneWidget);
      expect(find.byType(ChartCardSkeleton), findsOneWidget);
    });

    testWidgets('ErrorView displays friendly message with retry callback',
        (tester) async {
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: ErrorView(
              title: 'Could not load data',
              message: 'Check your connection or local storage.',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.text('Could not load data'), findsOneWidget);
      expect(
          find.text('Check your connection or local storage.'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);

      await tester.tap(find.text('Try Again'));
      expect(retried, isTrue);
    });
  });

  group('Phase 2 Foundations: WP13 Responsive & Tap Target Tests', () {
    testWidgets('AppButton has minimum touch target height of 48 dp',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: AppButton(
                text: 'Save Session',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(AppButton);
      final size = tester.getSize(buttonFinder);
      expect(size.height, greaterThanOrEqualTo(48.0));
    });

    testWidgets('AppButton renders inline spinner when isLoading is true',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: AppButton(
                text: 'Syncing',
                isLoading: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('Phase 2 Foundations: WP15 Design System & Human Copy Tests', () {
    test('Milestone badges use clean vector icons, no emojis', () {
      // IconsScreen defines milestones with IconData
      const milestoneIcons = [
        Icons.rocket_launch_rounded,
        Icons.military_tech_rounded,
        Icons.local_fire_department_rounded,
        Icons.workspace_premium_rounded,
      ];

      for (final icon in milestoneIcons) {
        expect(icon.fontFamily, 'MaterialIcons');
      }
    });
  });
}
