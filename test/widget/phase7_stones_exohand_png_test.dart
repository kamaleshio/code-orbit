import 'dart:ui' as ui;

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_showcase.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_share_card.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_widget.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stones_tab.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReconciledStonesSnapshot _snapshotForEquipped(Set<StoneId> equippedIds,
    {Set<StoneId>? unlockedOverride}) {
  final unlockedSet = unlockedOverride ?? equippedIds;
  final stones = <StoneId, ReconciledStoneState>{};
  for (final def in StoneCatalog.all) {
    final unlocked = unlockedSet.contains(def.stoneId);
    final isEq = unlocked && equippedIds.contains(def.stoneId);
    stones[def.stoneId] = ReconciledStoneState(
      evaluation: StoneEvaluation(
        definition: def,
        progress: unlocked ? 1.0 : 0.25,
        currentValue: unlocked ? 1 : 0,
        targetValue: 1,
        progressLabel: unlocked ? 'Unlocked' : 'In progress',
        stage: unlocked ? StoneStage.release : StoneStage.draft,
        unlocked: unlocked,
      ),
      displayStage: unlocked ? StoneStage.release : StoneStage.draft,
      unlockAnimationPlayed: unlocked,
      unlockedAt: unlocked ? DateTime(2026, 11, 29) : null,
      equipped: isEq,
    );
  }
  return ReconciledStonesSnapshot(
    stones: stones,
    badges: {
      for (final b in RarityBadgeId.values)
        b: BadgeEvaluation(badgeId: b, earned: false),
    },
    trial: const ProductionTrialEvaluation(
      active: false,
      completed: false,
      consecutiveDays: 0,
      dayCompletedFlags: [false, false, false, false, false, false, false],
    ),
    deployCompletedAt: unlockedSet.length == 6 ? DateTime(2026, 11, 29) : null,
    pendingAnimations: const [],
  );
}

Future<Uint8List> _captureBoundary(
  WidgetTester tester,
  GlobalKey key, {
  double pixelRatio = 2.0,
}) async {
  final bytes = await tester.runAsync(() async {
    final obj =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await obj.toImage(pixelRatio: pixelRatio);
    try {
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      return bd!.buffer.asUint8List();
    } finally {
      img.dispose();
    }
  });
  return bytes!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 7.1: Single StoneWidget Source of Truth', () {
    testWidgets(
        'every stone renders identically at same logical size across contexts',
        (tester) async {
      for (final def in StoneCatalog.all) {
        final keyA = GlobalKey();
        final keyB = GlobalKey();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RepaintBoundary(
                    key: keyA,
                    child: StoneWidget(
                      definition: def,
                      stage: StoneStage.release,
                      visualState: StoneVisualState.unlocked,
                      size: 64,
                    ),
                  ),
                  RepaintBoundary(
                    key: keyB,
                    child: StoneWidget(
                      definition: def,
                      stage: StoneStage.release,
                      visualState: StoneVisualState.unlocked,
                      size: 64,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();

        final bytesA = await _captureBoundary(tester, keyA);
        final bytesB = await _captureBoundary(tester, keyB);
        expect(listEquals(bytesA, bytesB), isTrue,
            reason: '${def.name} renders must be pixel-identical');
      }
    });

    testWidgets(
        'StoneWidget locked / unlocked / equipped variants match goldens',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            backgroundColor: const Color(0xFF070A12),
            body: RepaintBoundary(
              key: const ValueKey('golden_stone_variants'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final variant in const [
                      (StoneStage.locked, StoneVisualState.locked),
                      (StoneStage.release, StoneVisualState.unlocked),
                      (StoneStage.release, StoneVisualState.equipped),
                    ])
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final def in StoneCatalog.all)
                            Padding(
                              padding: const EdgeInsets.all(6),
                              child: StoneWidget(
                                definition: def,
                                stage: variant.$1,
                                visualState: variant.$2,
                                size: 48,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      await expectLater(
        find.byKey(const ValueKey('golden_stone_variants')),
        matchesGoldenFile('goldens/phase7_stone_variants.png'),
      );
    });
  });

  group('Phase 7.2: Canonical ExoHandWidget & DB Reactivity (0,1,3,6)', () {
    testWidgets(
        'locked or unequipped stones NEVER appear in ExoHandWidget sockets',
        (tester) async {
      // Suppose Kernel is unlocked+equipped, Pointer is unlocked-ONLY,
      // and Uptime is LOCKED (even though passed inside equippedStones!).
      final snap = _snapshotForEquipped(
        {StoneId.kernelStone},
        unlockedOverride: {StoneId.kernelStone, StoneId.pointerStone},
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                height: 230,
                child: ExoHandWidget(
                  equippedStones: const {
                    StoneId.kernelStone,
                    StoneId.uptimeStone, // locked -> must NOT appear
                  },
                  stoneStates: snap.stones,
                  motionPolicy: const MotionPolicy(reduced: true),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final renderedStones = tester
          .widgetList<StoneWidget>(find.byType(StoneWidget))
          .map((w) => w.definition.stoneId)
          .toList();
      expect(renderedStones, equals([StoneId.kernelStone]));
    });

    for (final equippedSet in <Set<StoneId>>[
      const {},
      const {StoneId.kernelStone},
      const {
        StoneId.kernelStone,
        StoneId.pointerStone,
        StoneId.compilerStone,
      },
      StoneCatalog.all.map((d) => d.stoneId).toSet(),
    ]) {
      final count = equippedSet.length;
      testWidgets(
          'ExoHandWidget renders $count equipped stones & matches golden',
          (tester) async {
        final snap = _snapshotForEquipped(equippedSet);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              backgroundColor: const Color(0xFF070A12),
              body: Center(
                child: RepaintBoundary(
                  key: ValueKey('golden_exohand_$count'),
                  child: Container(
                    color: const Color(0xFF070A12),
                    width: 320,
                    height: 250,
                    padding: const EdgeInsets.all(10),
                    child: ExoHandWidget(
                      equippedStones: equippedSet,
                      stoneStates: snap.stones,
                      motionPolicy: const MotionPolicy(reduced: true),
                      animationPhase: 0.25,
                      coreFusionProgress: count == 6 ? 0.85 : 0.0,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();

        expect(find.byType(StoneWidget), findsNWidgets(count));
        await expectLater(
          find.byKey(ValueKey('golden_exohand_$count')),
          matchesGoldenFile('goldens/phase7_exohand_$count.png'),
        );
      });
    }

    testWidgets(
        'ExoHandShowcase reacts live to DB stones_equipped equip/unequip updates',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await UndoService(db).ensureTombstonesTable();

      // Insert 25 synced Hard solves to legitimately unlock Kernel Stone
      final base = DateTime(2026, 10, 1);
      for (var i = 0; i < 25; i++) {
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'hard_$i',
            title: 'Hard $i',
            platform: 'LeetCode',
            topic: 'DP',
            difficulty: 'Hard',
            completionDate: base.add(Duration(days: i ~/ 2)),
            source: const drift.Value('synced'),
            externalId: drift.Value('hard-$i'),
          ),
        );
      }

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            allActivitiesStreamProvider
                .overrideWith((_) => db.activityDao.watchAllActivities()),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: true),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(body: StonesTab()),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Kernel Stone auto-equipped on unlock -> 1/6 slotted
      expect(find.text('1 / 6 slotted'), findsOneWidget);

      // Unequip directly in DB -> Showcase updates reactively to 0/6 slotted
      await tester.runAsync(
        () => db.foundationDao.unequipSlot(StoneId.kernelStone.id),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('0 / 6 slotted'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      await db.close();
      await tester.pump(Duration.zero);
    });
  });

  group('Phase 7.3: Canonical Share PNG Export (1080x1350, Opaque, Parity)',
      () {
    testWidgets(
        'offscreen PNG renders 1080x1350, opaque corners, non-blank content, and matches golden',
        (tester) async {
      const equipped = {
        StoneId.kernelStone,
        StoneId.pointerStone,
        StoneId.compilerStone,
      };
      final snap = _snapshotForEquipped(equipped);

      // 1. Verify golden on StoneShareCard widget tree
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            backgroundColor: const Color(0xFF070A12),
            body: Center(
              child: RepaintBoundary(
                key: const ValueKey('golden_share_card_3'),
                child: StoneShareCard(
                  snapshot: snap,
                  achievementTitle: 'Triple Stack',
                  achievedAt: DateTime(2026, 11, 29),
                  displayName: 'Kamal',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      await expectLater(
        find.byKey(const ValueKey('golden_share_card_3')),
        matchesGoldenFile('goldens/phase7_share_card_3.png'),
      );

      // 2. Verify offscreen PNG exporter at pixelRatio 3.0 -> exact 1080x1350
      final offscreenBytes = await tester.runAsync(
        () => StoneShareExporter.renderOffscreenPng(
          card: StoneShareCard(
            snapshot: snap,
            achievementTitle: 'Triple Stack',
            achievedAt: DateTime(2026, 11, 29),
            displayName: 'Kamal',
          ),
          pixelRatio: 3.0,
        ),
      );

      expect(offscreenBytes, isNotNull);
      expect(offscreenBytes!.sublist(0, 4), [137, 80, 78, 71]);

      final decoded = await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(offscreenBytes);
        final frame = await codec.getNextFrame();
        return frame.image;
      });
      expect(decoded, isNotNull);
      expect(decoded!.width, 1080);
      expect(decoded.height, 1350);

      final rgba = await tester.runAsync(
        () => decoded.toByteData(format: ui.ImageByteFormat.rawRgba),
      );
      decoded.dispose();
      expect(rgba, isNotNull);

      int alphaAt(int x, int y) {
        final idx = (y * 1080 + x) * 4;
        return rgba!.getUint8(idx + 3);
      }

      // All 4 corners must be opaque (alpha == 255)
      expect(alphaAt(0, 0), 255);
      expect(alphaAt(1079, 0), 255);
      expect(alphaAt(0, 1349), 255);
      expect(alphaAt(1079, 1349), 255);

      // Non-blank check: sample across card and verify distinct bright pixels exist
      var brightPixels = 0;
      for (var y = 0; y < 1350; y += 9) {
        for (var x = 0; x < 1080; x += 9) {
          final idx = (y * 1080 + x) * 4;
          final r = rgba!.getUint8(idx);
          final g = rgba.getUint8(idx + 1);
          final b = rgba.getUint8(idx + 2);
          if (r > 60 || g > 60 || b > 60) {
            brightPixels++;
          }
        }
      }
      expect(brightPixels, greaterThan(150));
    });
  });
}
