import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/services/stone_animation_coordinator.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_stage_up_overlay.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_unlock_overlay.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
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

  group('Stage-Up Celebration & Sequential Animation Queue (Step 6)', () {
    testWidgets('Stage-up Draft -> Beta plays 1.5s glow-up and shows toast',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: false),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    StoneStageUpOverlay.show(
                      context,
                      evaluation: StoneEvaluation(
                        definition: StoneCatalog.pointer,
                        progress: 0.65,
                        currentValue: 5,
                        targetValue: 8,
                        progressLabel: '5 / 8 Adept topics',
                        stage: StoneStage.beta,
                        unlocked: false,
                      ),
                    );
                  },
                  child: const Text('StageUp'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('StageUp'));
      await tester.pump();
      expect(find.text('Pointer Stone · Beta'), findsOneWidget);
      expect(find.text('Exact unlock conditions revealed'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Pointer Stone · Beta'), findsNothing);
      expect(
        find.text('Pointer Stone reached Beta · Conditions revealed!'),
        findsOneWidget,
      );
    });

    testWidgets(
        'Sequential animation queue plays multiple unlocks one after another and marks played',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      await db.stoneDao.upsertStoneState(
        StoneStatesCompanion.insert(
          stoneId: StoneId.uptimeStone.id,
          unlockedAt: Value(DateTime(2026, 11, 29).millisecondsSinceEpoch),
          stageSeen: const Value(3),
          unlockAnimationPlayed: const Value(0),
        ),
      );
      await db.stoneDao.upsertStoneState(
        StoneStatesCompanion.insert(
          stoneId: StoneId.kernelStone.id,
          unlockedAt: Value(DateTime(2026, 11, 29).millisecondsSinceEpoch),
          stageSeen: const Value(3),
          unlockAnimationPlayed: const Value(0),
        ),
      );

      final queuePlayer = StoneAnimationQueuePlayer();
      final pending = [
        StoneAnimationEvent.unlock(fakeEval(StoneCatalog.uptime)),
        StoneAnimationEvent.unlock(fakeEval(StoneCatalog.kernel)),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            stonesSnapshotProvider.overrideWith(
              (_) => Completer<ReconciledStonesSnapshot>().future,
            ),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: true),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => ElevatedButton(
                  onPressed: () {
                    queuePlayer.consumeQueue(context, ref, pending);
                  },
                  child: const Text('RunQueue'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('RunQueue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      // First Stone plays first
      expect(find.text('Uptime Stone'), findsOneWidget);
      expect(find.text('Kernel Stone'), findsNothing);

      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      // Second Stone starts right after Continue
      expect(find.text('Kernel Stone'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
      expect(find.text('Kernel Stone'), findsNothing);

      final rows = (await tester.runAsync(
        () => db.stoneDao.getAllStoneStates(),
      ))!;
      expect(rows.length, 2);
      for (final row in rows) {
        expect(row.unlockAnimationPlayed, 1);
      }
    });
  });
}
