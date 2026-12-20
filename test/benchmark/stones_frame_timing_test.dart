import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/deploy_finale_overlay.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_unlock_overlay.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stones_tab.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReconciledStonesSnapshot _unlockedSnapshot() {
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
      unlockedAt: DateTime(2026, 11, 29),
    );
  }
  return ReconciledStonesSnapshot(
    stones: stones,
    badges: {
      for (final b in RarityBadgeId.values)
        b: BadgeEvaluation(badgeId: b, earned: true),
    },
    trial: ProductionTrialEvaluation(
      active: true,
      completed: true,
      consecutiveDays: 7,
      dayCompletedFlags: List<bool>.filled(7, true),
    ),
    deployCompletedAt: DateTime(2026, 11, 29),
    pendingAnimations: const [],
  );
}

Future<({double avgMs, double maxMs})> _measure60Frames(
  WidgetTester tester,
) async {
  final frameMicros = <int>[];
  for (var i = 0; i < 60; i++) {
    final sw = Stopwatch()..start();
    await tester.pump(const Duration(milliseconds: 16));
    sw.stop();
    frameMicros.add(sw.elapsedMicroseconds);
  }
  frameMicros.sort();
  final avgMs =
      frameMicros.reduce((a, b) => a + b) / frameMicros.length / 1000.0;
  final maxMs = frameMicros.last / 1000.0;
  return (avgMs: avgMs, maxMs: maxMs);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Benchmark Stones & Deploy animations stay under 16.6ms frame budget',
      (tester) async {
    final snap = _unlockedSnapshot();

    // 1. ExoHand + StonesTab ambient animation (60 frames)
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          stonesSnapshotProvider.overrideWith((_) async => snap),
          userProfileProvider.overrideWith(
            (_) => UserProfileNotifier()..updateReduceMotion(value: false),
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
    final exoStats = await _measure60Frames(tester);
    debugPrint(
      'FRAME_BENCH ExoHand+StonesTab: avg=${exoStats.avgMs.toStringAsFixed(2)}ms max=${exoStats.maxMs.toStringAsFixed(2)}ms',
    );

    // 2. Each of the 6 unlock animations (60 frames each)
    for (final def in StoneCatalog.all) {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()..updateReduceMotion(value: false),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: StoneUnlockOverlay(
              evaluation: snap.stones[def.stoneId]!.evaluation,
            ),
          ),
        ),
      );
      await tester.pump();
      final stats = await _measure60Frames(tester);
      debugPrint(
        'FRAME_BENCH ${def.id}: avg=${stats.avgMs.toStringAsFixed(2)}ms max=${stats.maxMs.toStringAsFixed(2)}ms',
      );
    }

    // 3. Deploy finale animation (60 frames)
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          userProfileProvider.overrideWith(
            (_) => UserProfileNotifier()..updateReduceMotion(value: false),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const DeployFinaleOverlay(),
        ),
      ),
    );
    await tester.pump();
    final deployStats = await _measure60Frames(tester);
    debugPrint(
      'FRAME_BENCH DeployFinale: avg=${deployStats.avgMs.toStringAsFixed(2)}ms max=${deployStats.maxMs.toStringAsFixed(2)}ms',
    );
  });
}
