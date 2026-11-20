import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Layout Stability & CLS Prevention (Item 16)', () {
    testWidgets('ActivityCardSkeleton matches target height of 84px',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ActivityCardSkeleton(),
          ),
        ),
      );

      final skeletonFinder = find.byType(ActivityCardSkeleton);
      expect(skeletonFinder, findsOneWidget);

      final size = tester.getSize(skeletonFinder);
      expect(size.height, ActivityCardSkeleton.targetHeight);
    });

    testWidgets('DashboardMetricSkeleton matches target height of 190px',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DashboardMetricSkeleton(),
          ),
        ),
      );

      final skeletonFinder = find.byType(DashboardMetricSkeleton);
      expect(skeletonFinder, findsOneWidget);

      final size = tester.getSize(skeletonFinder);
      expect(size.height, DashboardMetricSkeleton.targetHeight);
    });

    test(
        'Typography numbers feature tabular figures to prevent horizontal jitter',
        () {
      expect(
        AppTypography.codeNumber.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(
        AppTypography.codeInline.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(
        AppTypography.codeSmall.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(
        AppTypography.displayLarge.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });
  });
}
