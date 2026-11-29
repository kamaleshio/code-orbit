import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_unlock_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrap(Widget child, {bool reduceMotion = false}) {
    return ProviderScope(
      overrides: [
        userProfileProvider.overrideWith(
          (_) => UserProfileNotifier()..updateReduceMotion(value: reduceMotion),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: child,
      ),
    );
  }

  StoneEvaluation fakeEval(StoneDefinition def) => StoneEvaluation(
        definition: def,
        progress: 1.0,
        currentValue: 1,
        targetValue: 1,
        progressLabel: '1 / 1',
        stage: StoneStage.release,
        unlocked: true,
      );

  group('Six Stone Unlock Animations (Step 5)', () {
    testWidgets(
        'uptime_stone plays ECG animation, counts 100 days, skips on tap',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          StoneUnlockOverlay(evaluation: fakeEval(StoneCatalog.uptime)),
        ),
      );

      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Tap anywhere to skip'), findsOneWidget);

      await tester.tapAt(const Offset(100, 100));
      await tester.pump();

      expect(find.text('100 days'), findsOneWidget);
      expect(find.text('Uptime Stone'), findsOneWidget);
      expect(find.text(StoneCatalog.uptime.unlockMessage), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'all other 5 Stone unlock overlays complete cleanly with exact messages',
        (tester) async {
      for (final def in [
        StoneCatalog.kernel,
        StoneCatalog.pointer,
        StoneCatalog.compiler,
        StoneCatalog.daemon,
        StoneCatalog.runtime,
      ]) {
        await tester.pumpWidget(
          wrap(StoneUnlockOverlay(evaluation: fakeEval(def))),
        );
        await tester.pump(const Duration(milliseconds: 3400));

        expect(find.text(def.name), findsOneWidget);
        expect(find.text(def.unlockMessage), findsOneWidget);
        expect(find.text('Share'), findsOneWidget);
        expect(find.text('Continue'), findsOneWidget);

        if (def.stoneId == StoneId.compilerStone) {
          expect(find.text('Build succeeded'), findsOneWidget);
        }
        if (def.stoneId == StoneId.runtimeStone) {
          expect(find.text('> mount runtime_stone'), findsOneWidget);
          expect(find.text('Exit code 0 / OK'), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('respects reduceMotion with static 300ms fade at 320dp @ 1.3x',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        wrap(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: StoneUnlockOverlay(
              evaluation: fakeEval(StoneCatalog.kernel),
            ),
          ),
          reduceMotion: true,
        ),
      );

      expect(find.text('Tap anywhere to skip'), findsNothing);
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Kernel Stone'), findsOneWidget);
      expect(find.text(StoneCatalog.kernel.unlockMessage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
