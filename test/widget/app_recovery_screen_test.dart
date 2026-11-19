import 'package:codeorbit/core/widgets/app_recovery_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRecoveryScreen Widget Tests (Item 31)', () {
    testWidgets('renders branded recovery elements and restart button',
        (tester) async {
      var restartCalled = false;
      final errorDetails = FlutterErrorDetails(
        exception: Exception('Widget build exploded'),
        stack: StackTrace.current,
      );

      await tester.pumpWidget(
        AppRecoveryScreen(
          details: errorDetails,
          onRestart: () {
            restartCalled = true;
          },
        ),
      );

      expect(find.text('Orbit Stumbled'), findsOneWidget);
      expect(
        find.text(
          'An unexpected interface error occurred. No practice data was lost.',
        ),
        findsOneWidget,
      );
      expect(find.text('Restart Code Orbit'), findsOneWidget);
      expect(find.text('View Diagnostics'), findsOneWidget);

      // Verify diagnostics toggle
      await tester.tap(find.text('View Diagnostics'));
      await tester.pumpAndSettle();

      expect(find.text('Hide Details'), findsOneWidget);
      expect(find.textContaining('Widget build exploded'), findsOneWidget);

      // Verify restart action
      await tester.tap(find.text('Restart Code Orbit'));
      expect(restartCalled, isTrue);
    });
  });
}
