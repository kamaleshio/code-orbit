import 'dart:typed_data';

import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_share_card.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stones_tab.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReconciledStonesSnapshot _fullSnapshot() {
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
        b: BadgeEvaluation(
          badgeId: b,
          earned: b != RarityBadgeId.singularityArchitect,
        ),
    },
    trial: ProductionTrialEvaluation(
      active: true,
      completed: false,
      consecutiveDays: 1,
      dayCompletedFlags: List<bool>.generate(7, (i) => i == 0),
    ),
    deployCompletedAt: DateTime(2026, 11, 29),
    pendingAnimations: const [],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Exo-Hand Share Image Card (Step 9)', () {
    testWidgets(
        'renders pure public showcase card and exports valid PNG via RepaintBoundary',
        (tester) async {
      final boundaryKey = GlobalKey();
      final snap = _fullSnapshot();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: StoneShareCard(
                  snapshot: snap,
                  achievementTitle: 'Full Stack',
                  achievedAt: DateTime(2026, 11, 29),
                  displayName: 'Kamal',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('CODE ORBIT'), findsOneWidget);
      expect(find.text('Full Stack'), findsOneWidget);
      expect(find.text('Kamal'), findsOneWidget);
      expect(find.text('6 / 6 Stones · Nov 29, 2026'), findsOneWidget);
      expect(find.textContaining('github'), findsNothing);
      expect(find.textContaining('leetcode'), findsNothing);

      final pngBytes = await tester.runAsync(
        () => StoneShareExporter.capturePngBytes(boundaryKey, pixelRatio: 1.5),
      );
      expect(pngBytes, isNotNull);
      expect(pngBytes!.length, greaterThan(1000));
      expect(pngBytes.sublist(0, 4), [137, 80, 78, 71]);
    });

    testWidgets(
        'StonesTab Share button opens StoneShareSheet without overflow at 320dp @ 1.3x and exports PNG',
        (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final snap = _fullSnapshot();
      Uint8List? exported;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            stonesSnapshotProvider.overrideWith((_) async => snap),
            userProfileProvider.overrideWith(
              (_) => UserProfileNotifier()
                ..updateDisplayName('Kamal')
                ..updateReduceMotion(value: true),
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

      final shareBtn = find.byTooltip('Share Exo-Hand');
      expect(shareBtn, findsOneWidget);
      await tester.tap(shareBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Share PNG Card'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Close'));
      await tester.pump();

      // Directly test StoneShareSheet capture flow via override callback
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  StoneShareSheet.show(
                    context,
                    snapshot: snap,
                    achievementTitle: 'Full Stack',
                    achievedAt: DateTime(2026, 11, 29),
                    onShareBytesOverride: (bytes) async {
                      exported = bytes;
                    },
                  );
                },
                child: const Text('OpenShare'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OpenShare'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('Share PNG Card'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();

      expect(exported, isNotNull);
      expect(exported!.sublist(0, 4), [137, 80, 78, 71]);
    });
  });
}
