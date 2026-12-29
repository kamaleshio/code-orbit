import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/features/onboarding/presentation/widgets/onboarding_illustrations.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/collection_preview_screen.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_showcase.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReconciledStonesSnapshot _sampleStonesSnapshot() {
  final stones = <StoneId, ReconciledStoneState>{};
  for (final def in StoneCatalog.all) {
    final unlocked = def.stoneId == StoneId.kernelStone;
    stones[def.stoneId] = ReconciledStoneState(
      evaluation: StoneEvaluation(
        definition: def,
        progress: unlocked ? 1.0 : 0.25,
        currentValue: unlocked ? 10 : 1,
        targetValue: 10,
        progressLabel: unlocked ? 'Unlocked' : '1 / 10 progress',
        stage: unlocked ? StoneStage.release : StoneStage.draft,
        unlocked: unlocked,
      ),
      displayStage: unlocked ? StoneStage.release : StoneStage.draft,
      unlockAnimationPlayed: unlocked,
      unlockedAt: unlocked ? DateTime(2026, 12, 20) : null,
      equipped: unlocked,
    );
  }
  return ReconciledStonesSnapshot(
    stones: stones,
    badges: const {
      RarityBadgeId.singleStone: BadgeEvaluation(
        badgeId: RarityBadgeId.singleStone,
        earned: true,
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

void main() {
  group('UI/UX Refinement & Accessibility Regressions', () {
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
      'EmptyState honors reduced motion and settles cleanly without continuous ticker churn',
      (tester) async {
        var actionTapped = 0;

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: MotionPolicyScope(
              policy: const MotionPolicy(reduced: true),
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                home: Scaffold(
                  body: EmptyState(
                    title: 'Nothing Here',
                    message: 'Try adding a problem.',
                    actionLabel: 'Add Solve',
                    onAction: () => actionTapped++,
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle(const Duration(seconds: 2));
        await tester.tap(find.text('Add Solve'));
        expect(actionTapped, 1);
      },
    );

    testWidgets(
      'ExoHandShowcase Share and Preview controls meet 48x48dp touch targets',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: ExoHandShowcase(
                snapshot: _sampleStonesSnapshot(),
                reduceMotion: true,
                onSocketTap: (_) {},
                onShareTap: () {},
                onPreviewTap: () {},
              ),
            ),
          ),
        );
        await tester.pump();

        final shareSize = tester.getSize(find.byTooltip('Share Exo-Hand'));
        final previewSize = tester.getSize(
          find.ancestor(
            of: find.text('Preview'),
            matching: find.byType(InkWell),
          ),
        );
        expect(shareSize.width, greaterThanOrEqualTo(48));
        expect(shareSize.height, greaterThanOrEqualTo(48));
        expect(previewSize.width, greaterThanOrEqualTo(48));
        expect(previewSize.height, greaterThanOrEqualTo(48));
      },
    );

    testWidgets(
      'CollectionPreviewScreen loading state uses OrbitLoader instead of generic spinner',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              stonesSnapshotProvider.overrideWith(
                (_) => const Stream<ReconciledStonesSnapshot>.empty().first,
              ),
            ],
            child: MotionPolicyScope(
              policy: const MotionPolicy(reduced: true),
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                home: const CollectionPreviewScreen(),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(OrbitLoader), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      'Onboarding vector illustrations render cleanly',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    OnboardingOrbitSatellitesIllustration(animationValue: 0.25),
                    OnboardingStreakRingsIllustration(animationValue: 0.25),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );
  });
}
