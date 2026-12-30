import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_manual_cookie_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLeetCodeAuthClient extends Mock implements LeetCodeAuthClient {}

void main() {
  late MockLeetCodeAuthClient mockAuthClient;

  setUp(() {
    mockAuthClient = MockLeetCodeAuthClient();
  });

  Widget buildTestWidget() {
    return ProviderScope(
      overrides: [
        leetCodeAuthClientProvider.overrideWithValue(mockAuthClient),
      ],
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: const Scaffold(
          body: LeetCodeManualCookieDialog(),
        ),
      ),
    );
  }

  group('LeetCodeManualCookieDialog Widget Tests', () {
    testWidgets('renders title, instructions, and cookie input fields',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Connect LeetCode (Auth Mode)'), findsOneWidget);
      expect(find.textContaining('How to get your session cookie:'),
          findsOneWidget);
      expect(find.textContaining('LEETCODE_SESSION *'), findsOneWidget);
      expect(find.textContaining('csrftoken (Optional)'), findsOneWidget);
      expect(find.text('Verify & Connect'), findsOneWidget);
    });

    testWidgets('shows validation error when session is submitted empty',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Verify & Connect'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Verify & Connect'));
      await tester.pumpAndSettle();

      expect(find.text('Please paste your LEETCODE_SESSION cookie.'),
          findsOneWidget);
    });

    testWidgets('shows error message when validateSession returns invalid',
        (tester) async {
      when(() => mockAuthClient.validateSession(
            sessionCookie: any(named: 'sessionCookie'),
            csrfToken: any(named: 'csrfToken'),
          )).thenAnswer(
        (_) async => const LeetCodeSessionValidationResult(
          isValid: false,
          errorCode: 'SESSION_EXPIRED',
          message:
              'Invalid or expired session. Please verify you copied the full LEETCODE_SESSION cookie.',
        ),
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField).first,
        'expired_or_invalid_cookie',
      );
      await tester.ensureVisible(find.text('Verify & Connect'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Verify & Connect'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Invalid or expired session'),
        findsOneWidget,
      );
    });
  });
}
