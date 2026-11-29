import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/dashboard_screen.dart';
import 'package:codeorbit/features/rewards/presentation/collection_screen.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/production_trial_card.dart';
import 'package:codeorbit/features/stones/presentation/widgets/rarity_badge_emblem.dart';
import 'package:codeorbit/features/stones/presentation/widgets/singularity_avatar_frame.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stones_tab.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReconciledStonesSnapshot _snapshotWithTrial({
  required int consecutiveDays,
  required bool trialCompleted,
}) {
  final stones = <StoneId, ReconciledStoneState>{};
  for (final def in StoneCatalog.all) {
    stones[def.stoneId] = ReconciledStoneState(
      evaluation: StoneEvaluation(
        definition: def,
        progress: 1.0,
        currentValue: 1,
        targetValue: 1,
        progressLabel: 'Unlocked',
        stage: StoneStage.release,
        unlocked: true,
      ),
      displayStage: StoneStage.release,
      unlockAnimationPlayed: true,
      unlockedAt: DateTime(2026, 11, 20),
    );
  }
  return ReconciledStonesSnapshot(
    stones: stones,
    badges: {
      for (final b in RarityBadgeId.values)
        b: BadgeEvaluation(
          badgeId: b,
          earned: b != RarityBadgeId.singularityArchitect || trialCompleted,
        ),
    },
    trial: ProductionTrialEvaluation(
      active: true,
      completed: trialCompleted,
      consecutiveDays: consecutiveDays,
      dayCompletedFlags: List<bool>.generate(7, (i) => i < consecutiveDays),
    ),
    deployCompletedAt: DateTime(2026, 11, 21),
    pendingAnimations: const [],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Badge Ladder, Production Trial & Singularity Architect (Step 8)', () {
    testWidgets(
        'ProductionTrialCard & StonesTab show 7 day dots and no overflow at 320dp @ 1.3x',
        (tester) async {
      tester.view.physicalSize = const Size(320, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            stonesSnapshotProvider.overrideWith(
              (_) async => _snapshotWithTrial(
                consecutiveDays: 3,
                trialCompleted: false,
              ),
            ),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: true),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
              child: Scaffold(body: StonesTab()),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ProductionTrialCard), findsOneWidget);
      expect(find.text('3 / 7 days'), findsOneWidget);
      for (var d = 1; d <= 7; d++) {
        expect(find.text('D$d'), findsOneWidget);
      }
      expect(
        find.textContaining('Missing a day resets the trial to 0'),
        findsOneWidget,
      );
      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await tester.pump();
      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await tester.pump();
      expect(find.byType(RarityBadgeEmblem), findsNWidgets(4));

      await tester.ensureVisible(find.text('Full Stack'));
      await tester.tap(find.text('Full Stack'));
      await tester.pump();
      expect(
        find.textContaining('Unlock all 6 Stones and complete Deploy'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Singularity Architect unlocks Title in Collection > Titles and Avatar Frame on Dashboard',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final undoService = UndoService(db);
      await undoService.ensureTombstonesTable();

      final snap = _snapshotWithTrial(consecutiveDays: 7, trialCompleted: true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
            allActivitiesStreamProvider.overrideWith((_) => Stream.value([])),
            stonesSnapshotProvider.overrideWith((_) async => snap),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()
                ..updateDisplayName('Kamal')
                ..updateReduceMotion(value: false),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const DashboardScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      final frameFinder = find.byType(SingularityAvatarFrame);
      expect(frameFinder, findsOneWidget);
      final frameWidget = tester.widget<SingularityAvatarFrame>(frameFinder);
      expect(frameWidget.active, isTrue);

      // Navigate / render Collection > Titles and verify Singularity Architect can be equipped
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
            allActivitiesStreamProvider.overrideWith((_) => Stream.value([])),
            stonesSnapshotProvider.overrideWith((_) async => snap),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: true),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CollectionScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Titles'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      await tester.drag(find.text('Honorary Titles'), const Offset(0, -500));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final titleFinder = find.text('Singularity Architect');
      expect(titleFinder, findsOneWidget);
      expect(find.text('Equip'), findsWidgets);
    });
  });
}
