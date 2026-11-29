import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/rewards/presentation/accepted_and_pushed_overlay.dart';
import 'package:codeorbit/features/rewards/presentation/success_moment_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrapWithApp(
    Widget child, {
    bool reduceMotion = false,
    double textScale = 1.0,
  }) {
    return ProviderScope(
      overrides: [
        userProfileProvider.overrideWith(
          (_) => UserProfileNotifier()..updateReduceMotion(value: reduceMotion),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: child,
        ),
      ),
    );
  }

  group('AcceptedAndPushedOverlay Widget Tests', () {
    testWidgets('plays 2.5s pushed animation and shows metadata and actions',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const AcceptedAndPushedOverlay(
            problemTitle: 'Two Sum',
            difficulty: 'Easy',
            pushedToRepo: 'octocat/code-orbit-solutions',
            commitUrl:
                'https://github.com/octocat/code-orbit-solutions/commit/abc123',
            streakDays: 5,
          ),
        ),
      );

      // Early during animation, tap-to-skip prompt is shown.
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Tap anywhere to skip'), findsOneWidget);

      // Finish 2.5s animation.
      await tester.pump(const Duration(milliseconds: 2400));
      expect(find.text('Tap anywhere to skip'), findsNothing);
      expect(find.text('Accepted and pushed'), findsOneWidget);
      expect(find.text('Two Sum'), findsOneWidget);
      expect(find.text('Easy'), findsOneWidget);
      expect(find.text('Streak: 5 days'), findsOneWidget);
      expect(
        find.text('Pushed to octocat/code-orbit-solutions'),
        findsOneWidget,
      );
      expect(find.text('View commit'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping anywhere skips animation immediately', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const AcceptedAndPushedOverlay(
            problemTitle: '3Sum',
            difficulty: 'Medium',
            pushedToRepo: 'octocat/code-orbit-solutions',
            commitUrl:
                'https://github.com/octocat/code-orbit-solutions/commit/xyz',
            streakDays: 1,
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Tap anywhere to skip'), findsOneWidget);

      await tester.tapAt(const Offset(100, 100));
      await tester.pump();

      expect(find.text('Tap anywhere to skip'), findsNothing);
      expect(find.text('Accepted and pushed'), findsOneWidget);
      expect(find.text('Streak: 1 day'), findsOneWidget);
    });

    testWidgets('pendingPush renders calm offline message without View commit',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const AcceptedAndPushedOverlay(
            problemTitle: 'Merge Intervals',
            difficulty: 'Medium',
            pendingPush: true,
            streakDays: 3,
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 2600));
      expect(find.text('Saved locally'), findsOneWidget);
      expect(
        find.text('Saved. Will push when you are online.'),
        findsOneWidget,
      );
      expect(find.text('Accepted and pushed'), findsNothing);
      expect(find.text('View commit'), findsNothing);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('respects reduceMotion with 300ms fade and no skip prompt',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const AcceptedAndPushedOverlay(
            problemTitle: 'Median of Two Sorted Arrays',
            difficulty: 'Hard',
            pushedToRepo: 'octocat/code-orbit-solutions',
            streakDays: 12,
          ),
          reduceMotion: true,
        ),
      );

      expect(find.text('Tap anywhere to skip'), findsNothing);
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Accepted and pushed'), findsOneWidget);
      expect(find.text('Streak: 12 days'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'renders cleanly at 320px width and 1.3x text scale, Continue pops dialog',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        wrapWithApp(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    SuccessMomentSheet.show(
                      context,
                      problemTitle:
                          'Longest Substring Without Repeating Characters',
                      difficulty: 'Medium',
                      topic: 'Sliding Window',
                      pushedToRepo: 'octocat/code-orbit-solutions',
                      commitUrl: 'https://github.com/octocat/repo/commit/1',
                      streakDays: 4,
                    );
                  },
                  child: const Text('Trigger'),
                ),
              ),
            ),
          ),
          textScale: 1.3,
        ),
      );

      await tester.tap(find.text('Trigger'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2600));

      expect(find.text('Accepted and pushed'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Accepted and pushed'), findsNothing);
    });
  });
}
