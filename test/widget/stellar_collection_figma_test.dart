import 'dart:io';
import 'dart:ui' as ui;

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/rewards/presentation/collection_screen.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/collection_preview_screen.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_showcase.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_detail_screen.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_share_card.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_widget.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReconciledStonesSnapshot _mixedSnapshot({
  Set<StoneId> unlockedIds = const {
    StoneId.kernelStone,
    StoneId.pointerStone,
    StoneId.compilerStone,
  },
  Set<StoneId> equippedIds = const {
    StoneId.kernelStone,
    StoneId.pointerStone,
  },
}) {
  final stones = <StoneId, ReconciledStoneState>{};
  for (final def in StoneCatalog.all) {
    final unlocked = unlockedIds.contains(def.stoneId);
    final equipped = unlocked && equippedIds.contains(def.stoneId);
    final stage = unlocked
        ? StoneStage.release
        : (def.stoneId == StoneId.runtimeStone
            ? StoneStage.beta
            : (def.stoneId == StoneId.uptimeStone
                ? StoneStage.draft
                : StoneStage.locked));
    final progress = unlocked
        ? 1.0
        : (def.stoneId == StoneId.runtimeStone
            ? 0.68
            : (def.stoneId == StoneId.uptimeStone ? 0.32 : 0.08));
    stones[def.stoneId] = ReconciledStoneState(
      evaluation: StoneEvaluation(
        definition: def,
        progress: progress,
        currentValue: unlocked ? 100 : (progress * 100).round(),
        targetValue: 100,
        progressLabel:
            unlocked ? 'Unlocked' : '${(progress * 25).round()} / 25 progress',
        stage: stage,
        unlocked: unlocked,
      ),
      displayStage: stage,
      unlockAnimationPlayed: unlocked,
      unlockedAt: unlocked ? DateTime(2026, 12, 20) : null,
      equipped: equipped,
    );
  }
  return ReconciledStonesSnapshot(
    stones: stones,
    badges: {
      RarityBadgeId.singleStone: BadgeEvaluation(
        badgeId: RarityBadgeId.singleStone,
        earned: unlockedIds.isNotEmpty,
      ),
      RarityBadgeId.tripleStack: BadgeEvaluation(
        badgeId: RarityBadgeId.tripleStack,
        earned: unlockedIds.length >= 3,
      ),
      RarityBadgeId.fullStack: const BadgeEvaluation(
        badgeId: RarityBadgeId.fullStack,
        earned: false,
      ),
      RarityBadgeId.singularityArchitect: const BadgeEvaluation(
        badgeId: RarityBadgeId.singularityArchitect,
        earned: false,
      ),
    },
    trial: ProductionTrialEvaluation(
      active: false,
      completed: false,
      consecutiveDays: 0,
      dayCompletedFlags: List<bool>.filled(7, false),
    ),
    deployCompletedAt: null,
    pendingAnimations: const [],
  );
}

Future<void> _saveWidgetPng(
  WidgetTester tester,
  GlobalKey key,
  String outPath,
) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
  });
  await tester.pump();
  await tester.runAsync(() async {
    final obj =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await obj.toImage(pixelRatio: 2.0);
    try {
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      final file = File(outPath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bd!.buffer.asUint8List());
    } finally {
      img.dispose();
    }
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Stellar Collection Figma Match & Interactions', () {
    late AppDatabase db;
    late UndoService undoService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      undoService = UndoService(db);
      await undoService.ensureTombstonesTable();
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
        'renders Stellar Collection Stones page cleanly at 320px, 360px, and 412px without overflow',
        (tester) async {
      await tester.runAsync(StoneShareExporter.preloadBundledFonts);
      final snap = _mixedSnapshot();
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      for (final width in [320.0, 360.0, 412.0]) {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              undoServiceProvider.overrideWithValue(undoService),
              allActivitiesStreamProvider
                  .overrideWith((_) => db.activityDao.watchAllActivities()),
              stonesSnapshotProvider.overrideWith((_) async => snap),
              userProfileProvider.overrideWith(
                (_) => UserProfileNotifier()..updateReduceMotion(value: true),
              ),
            ],
            child: MotionPolicyScope(
              policy: const MotionPolicy(reduced: true),
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                home: const CollectionScreen(initialTabIndex: 1),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Stellar Collection'), findsOneWidget);
        expect(find.text('Orbit Gauntlet'), findsOneWidget);
        expect(find.text('2 / 6 EQUIPPED'), findsOneWidget);
        expect(find.text('2 / 6 slotted'), findsOneWidget);
        expect(find.text('The six stones'), findsOneWidget);
        expect(find.text('3 unlocked'), findsOneWidget);

        final scrollable = find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.text('Rarity badges'),
          200,
          scrollable: scrollable,
        );
        expect(find.text('Rarity badges'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'every stone card and gauntlet socket opens the correct individual StoneDetailScreen and supports stone switching',
        (tester) async {
      final snap = _mixedSnapshot();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
            allActivitiesStreamProvider
                .overrideWith((_) => db.activityDao.watchAllActivities()),
            stonesSnapshotProvider.overrideWith((_) async => snap),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: true),
            ),
          ],
          child: MotionPolicyScope(
            policy: const MotionPolicy(reduced: true),
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const CollectionScreen(initialTabIndex: 1),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();

      // Tap Runtime Stone socket (unequipped & locked Beta)
      final runtimeSocket = find.bySemanticsLabel('Runtime Stone socket, Beta');
      expect(runtimeSocket, findsOneWidget);
      await tester.tap(runtimeSocket);
      await tester.pumpAndSettle();

      expect(find.byType(StoneDetailScreen), findsOneWidget);
      expect(find.text(StoneCatalog.runtime.name), findsWidgets);
      expect(find.text(StoneCatalog.runtime.material), findsOneWidget);
      expect(find.text('Unlock at 100% to Equip'), findsOneWidget);

      // Switch to Compiler Stone (unlocked & unequipped) using top gem strip
      final compilerChip = find.byWidgetPredicate(
        (w) =>
            w is StoneWidget && w.definition.stoneId == StoneId.compilerStone,
      );
      await tester.tap(compilerChip.first);
      await tester.pumpAndSettle();

      expect(find.text(StoneCatalog.compiler.name), findsWidgets);
      expect(find.text('Equip to Orbit Gauntlet'), findsOneWidget);

      await tester.tap(find.byTooltip('Back to Collection'));
      await tester.pumpAndSettle();
      expect(find.byType(StoneDetailScreen), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'equipping and unequipping updates DB persistence, stone cards, and Orbit Gauntlet sockets live',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final base = DateTime(2026, 10, 1);
      for (var i = 0; i < 25; i++) {
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'hard_test_$i',
            title: 'Hard Problem $i',
            platform: 'LeetCode',
            topic: 'DP',
            difficulty: 'Hard',
            completionDate: base.add(Duration(days: i ~/ 2)),
            source: const drift.Value('synced'),
            externalId: drift.Value('hard-test-$i'),
          ),
        );
      }
      // Mark unlock celebration already played so StoneUnlockOverlay does not
      // appear over the gauntlet while verifying equip/unequip persistence.
      await db.stoneDao.upsertStoneState(
        StoneStatesCompanion(
          stoneId: drift.Value(StoneId.kernelStone.id),
          unlockedAt: drift.Value(base.millisecondsSinceEpoch),
          stageSeen: drift.Value(StoneStage.release.order),
          unlockAnimationPlayed: const drift.Value(1),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
            allActivitiesStreamProvider
                .overrideWith((_) => db.activityDao.watchAllActivities()),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: true),
            ),
          ],
          child: MotionPolicyScope(
            policy: const MotionPolicy(reduced: true),
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const CollectionScreen(initialTabIndex: 1),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('1 / 6 slotted'), findsOneWidget);
      expect(find.text('Equipped'), findsOneWidget);

      // Open Kernel Stone detail page and unequip it
      await tester.tap(find.bySemanticsLabel('Kernel Stone socket, equipped'));
      await tester.pumpAndSettle();
      expect(find.text('Unequip from Orbit Gauntlet'), findsOneWidget);

      await tester.ensureVisible(find.text('Unequip from Orbit Gauntlet'));
      await tester.tap(find.text('Unequip from Orbit Gauntlet'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Equip to Orbit Gauntlet'), findsOneWidget);

      // Return to Stellar Collection -> both card & gauntlet reflect 0/6
      await tester.tap(find.byTooltip('Back to Collection'));
      await tester.pumpAndSettle();
      expect(find.text('0 / 6 slotted'), findsOneWidget);
      expect(find.text('Equipped'), findsNothing);
      expect(find.bySemanticsLabel('Kernel Stone socket, unlocked, unequipped'),
          findsOneWidget);

      // Re-open Kernel Stone detail and equip again
      await tester.tap(
        find.bySemanticsLabel('Kernel Stone socket, unlocked, unequipped'),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Equip to Orbit Gauntlet'));
      await tester.tap(find.text('Equip to Orbit Gauntlet'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Back to Collection'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 6 slotted'), findsOneWidget);
      expect(find.text('Equipped'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'Preview Finale reflects real collection progress without faking completion',
        (tester) async {
      final snap = _mixedSnapshot();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
            allActivitiesStreamProvider
                .overrideWith((_) => db.activityDao.watchAllActivities()),
            stonesSnapshotProvider.overrideWith((_) async => snap),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: true),
            ),
          ],
          child: MotionPolicyScope(
            policy: const MotionPolicy(reduced: true),
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const CollectionScreen(initialTabIndex: 1),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();

      await tester.tap(find.text('Preview'));
      await tester.pumpAndSettle();

      expect(find.byType(CollectionPreviewScreen), findsOneWidget);
      expect(find.text('2 / 6 EQUIPPED'), findsOneWidget);
      expect(find.text('3 / 6 unlocked'), findsOneWidget);
      expect(find.text('Triple Stack'), findsOneWidget);
      expect(find.text('Unlocked Stones (3)'), findsOneWidget);
      expect(find.text('Locked Stones (3)'), findsOneWidget);
      expect(find.text('FULL STACK ACTIVE'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'captures rendered visual screenshots of Collection, Gauntlet, Preview, and all 6 Stone Details',
        (tester) async {
      await tester.runAsync(StoneShareExporter.preloadBundledFonts);
      final snap = _mixedSnapshot(
        unlockedIds: StoneId.values.toSet(),
        equippedIds: const {
          StoneId.kernelStone,
          StoneId.pointerStone,
          StoneId.runtimeStone,
        },
      );
      final mixedPreviewSnap = _mixedSnapshot();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      Future<void> captureWidget(Widget child, String filename) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              undoServiceProvider.overrideWithValue(undoService),
              allActivitiesStreamProvider
                  .overrideWith((_) => db.activityDao.watchAllActivities()),
              stonesSnapshotProvider
                  .overrideWith((_) async => mixedPreviewSnap),
              userProfileProvider.overrideWith(
                (_) => UserProfileNotifier()..updateReduceMotion(value: true),
              ),
            ],
            child: MotionPolicyScope(
              policy: const MotionPolicy(reduced: true),
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                home: RepaintBoundary(
                  key: key,
                  child: child,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await _saveWidgetPng(
          tester,
          key,
          'build/stellar_screenshots/$filename',
        );
      }

      // 1. Main Stellar Collection page
      await captureWidget(
        const CollectionScreen(initialTabIndex: 1),
        '01_stellar_collection_main.png',
      );

      // 2. Orbit Gauntlet Showcase (3/6 equipped mixed state)
      await captureWidget(
        Scaffold(
          backgroundColor: const Color(0xFF101216),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ExoHandShowcase(
                snapshot: snap,
                onSocketTap: (_) {},
                onPreviewTap: () {},
                onShareTap: () {},
              ),
            ),
          ),
        ),
        '02_orbit_gauntlet_showcase.png',
      );

      // 3. Preview Finale screen (real progress)
      await captureWidget(
        CollectionPreviewScreen(initialSnapshot: mixedPreviewSnap),
        '03_preview_finale.png',
      );

      // 4. All six individual Stone Detail screens
      for (var i = 0; i < StoneCatalog.all.length; i++) {
        final def = StoneCatalog.all[i];
        await captureWidget(
          StoneDetailScreen(
            initialStoneId: def.stoneId,
            initialSnapshot: mixedPreviewSnap,
          ),
          '04_stone_detail_${i + 1}_${def.id}.png',
        );
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
