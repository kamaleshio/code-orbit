import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/deploy_finale_overlay.dart';
import 'package:codeorbit/features/stones/presentation/widgets/deploy_hold_button.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stones_tab.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReconciledStonesSnapshot _buildSnapshot({
  required int unlockedCount,
  DateTime? deployCompletedAt,
}) {
  final stones = <StoneId, ReconciledStoneState>{};
  for (var i = 0; i < StoneCatalog.all.length; i++) {
    final def = StoneCatalog.all[i];
    final unlocked = i < unlockedCount;
    stones[def.stoneId] = ReconciledStoneState(
      evaluation: StoneEvaluation(
        definition: def,
        progress: unlocked ? 1.0 : 0.4,
        currentValue: unlocked ? 1 : 4,
        targetValue: unlocked ? 1 : 10,
        progressLabel: unlocked ? 'Unlocked' : '4 / 10',
        stage: unlocked ? StoneStage.release : StoneStage.draft,
        unlocked: unlocked,
      ),
      displayStage: unlocked ? StoneStage.release : StoneStage.draft,
      unlockAnimationPlayed: true,
      unlockedAt: unlocked ? DateTime(2026, 11, 29) : null,
    );
  }
  return ReconciledStonesSnapshot(
    stones: stones,
    badges: {
      RarityBadgeId.singleStone: BadgeEvaluation(
        badgeId: RarityBadgeId.singleStone,
        earned: unlockedCount >= 1,
      ),
      RarityBadgeId.tripleStack: BadgeEvaluation(
        badgeId: RarityBadgeId.tripleStack,
        earned: unlockedCount >= 3,
      ),
      RarityBadgeId.fullStack: BadgeEvaluation(
        badgeId: RarityBadgeId.fullStack,
        earned: unlockedCount == 6 && deployCompletedAt != null,
      ),
      RarityBadgeId.singularityArchitect: const BadgeEvaluation(
        badgeId: RarityBadgeId.singularityArchitect,
        earned: false,
      ),
    },
    trial: ProductionTrialEvaluation(
      active: deployCompletedAt != null,
      completed: false,
      consecutiveDays: 0,
      dayCompletedFlags: List<bool>.filled(7, false),
    ),
    deployCompletedAt: deployCompletedAt,
    pendingAnimations: const [],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Deploy Finale & Hold Button (Step 7)', () {
    testWidgets(
        'Deploy button is hidden at 5 Stones and completeDeploy rejects',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            allActivitiesStreamProvider.overrideWith((_) => Stream.value([])),
            stonesSnapshotProvider.overrideWith(
              (_) async => _buildSnapshot(unlockedCount: 5),
            ),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: true),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => Column(
                  children: [
                    const Expanded(child: StonesTab()),
                    TextButton(
                      onPressed: () async {
                        await expectLater(
                          () => ref
                              .read(stonesActionControllerProvider)
                              .completeDeploy(),
                          throwsStateError,
                        );
                      },
                      child: const Text('TryDeploy'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Hold to Deploy'), findsNothing);
      expect(find.text('Replay Deploy'), findsNothing);
      await tester.tap(find.text('TryDeploy'));
      await tester.pump();
    });

    testWidgets('Early release before 2s cancels hold cleanly', (tester) async {
      var triggered = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: DeployHoldButton(
                alreadyDeployed: false,
                reduceMotion: false,
                hapticsEnabled: false,
                onDeployTriggered: () async {
                  triggered = true;
                },
              ),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.text('Hold to Deploy'));
      final gesture = await tester.startGesture(center);
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.textContaining('Deploying...'), findsOneWidget);

      await gesture.up();
      await tester.pump();

      expect(triggered, isFalse);
      expect(
        find.text('Hold for 2 seconds without releasing to Deploy'),
        findsOneWidget,
      );
    });

    testWidgets(
        'Holding 2s opens DeployFinaleOverlay with Full Stack & Replay Deploy state',
        (tester) async {
      var triggeredCount = 0;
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
                builder: (context) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: DeployHoldButton(
                    alreadyDeployed: false,
                    reduceMotion: false,
                    hapticsEnabled: false,
                    onDeployTriggered: () async {
                      triggeredCount++;
                      await DeployFinaleOverlay.show(context);
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.text('Hold to Deploy'));
      final gesture = await tester.startGesture(center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2050));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(triggeredCount, 1);
      expect(find.text('Tap anywhere to skip'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 3600));
      expect(find.text('Full Stack'), findsOneWidget);
      expect(
        find.text('All six stones deployed. Zero downtime.'),
        findsOneWidget,
      );
      expect(find.text('Share'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(
          find.text('All six stones deployed. Zero downtime.'), findsNothing);
    });

    testWidgets(
        'reduceMotion requires 2s hold with linear bar and Replay Deploy appears once deployed',
        (tester) async {
      var triggered = false;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: true),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => DeployHoldButton(
                  alreadyDeployed: false,
                  reduceMotion: true,
                  hapticsEnabled: false,
                  onDeployTriggered: () async {
                    triggered = true;
                    await DeployFinaleOverlay.show(context);
                  },
                ),
              ),
            ),
          ),
        ),
      );

      final gesture = await tester
          .startGesture(tester.getCenter(find.text('Hold to Deploy')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(triggered, isFalse);

      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(triggered, isTrue);
      expect(find.text('Tap anywhere to skip'), findsNothing);
      expect(
          find.text('All six stones deployed. Zero downtime.'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pump();

      // When alreadyDeployed == true, StonesTab renders Replay Deploy
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            stonesSnapshotProvider.overrideWith(
              (_) async => _buildSnapshot(
                unlockedCount: 6,
                deployCompletedAt: DateTime(2026, 11, 29),
              ),
            ),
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
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Replay Deploy'), findsOneWidget);
    });
  });
}
