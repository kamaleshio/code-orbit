import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/features/onboarding/presentation/widgets/onboarding_illustrations.dart';
import 'package:codeorbit/features/recommendations/presentation/widgets/daily_recommendation_card.dart';
import 'package:codeorbit/features/reminders/data/reminder_preferences_repository.dart';
import 'package:codeorbit/features/settings/presentation/reminders_screen.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/collection_preview_screen.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_showcase.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SilentNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<String> refreshLocalTimezone() async => 'UTC';

  @override
  Future<bool> areNotificationsEnabled() async => true;

  @override
  Future<void> cancelNotificationId(int id) async {}

  @override
  Future<void> cancelNotificationRange(int startId, int count) async {}

  @override
  Future<void> scheduleDailySlot({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required String payload,
    String channelId = 'daily_focus_channel',
    String channelName = 'Daily Focus Reminders',
    String channelDescription = '',
  }) async {}

  @override
  Future<void> scheduleOneShotSlot({
    required int id,
    required DateTime scheduledLocalTime,
    required String title,
    required String body,
    required String payload,
    String channelId = 'motivation_channel',
    String channelName = 'Motivation Reminders',
    String channelDescription = '',
  }) async {}
}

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
      'DailyRecommendationCard header icon buttons meet 48x48dp touch targets',
      (tester) async {
        await db.foundationDao.upsertCatalogBatch([
          ProblemCatalogItemsCompanion.insert(
            slug: 'two-sum',
            frontendId: const drift.Value('1'),
            title: 'Two Sum',
            difficulty: const drift.Value('Easy'),
            topicsJson: const drift.Value('["Array"]'),
            url: 'https://leetcode.com/problems/two-sum/',
            cachedAt: DateTime(2026, 12, 24),
          ),
        ]);

        tester.view.physicalSize = const Size(360, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              undoServiceProvider.overrideWithValue(undoService),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const Scaffold(
                body: SingleChildScrollView(
                  child: DailyRecommendationCard(),
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));

        final prefsSize = tester.getSize(
          find.byTooltip('Recommendation preferences'),
        );
        final syncSize = tester.getSize(
          find.byTooltip('Sync problem catalog'),
        );
        expect(prefsSize.width, greaterThanOrEqualTo(48));
        expect(prefsSize.height, greaterThanOrEqualTo(48));
        expect(syncSize.width, greaterThanOrEqualTo(48));
        expect(syncSize.height, greaterThanOrEqualTo(48));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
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
      'RemindersScreen quiet hours use AppButton instead of raw OutlinedButton and Onboarding vector illustrations render cleanly',
      (tester) async {
        await ReminderPreferencesRepository(db).savePreferences(
          const ReminderPreferencesModel(
            motivationEnabled: true,
            quietHoursEnabled: true,
          ),
          recordAudit: false,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              notificationServiceProvider
                  .overrideWithValue(_SilentNotificationService()),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const RemindersScreen(),
            ),
          ),
        );

        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(OutlinedButton), findsNothing);
        expect(
            find.widgetWithText(AppButton, 'Start: 10:00 PM'), findsOneWidget);
        expect(find.widgetWithText(AppButton, 'End: 7:00 AM'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: Column(
                children: [
                  OnboardingOrbitSatellitesIllustration(animationValue: 0.25),
                  OnboardingStreakRingsIllustration(animationValue: 0.25),
                  OnboardingReminderIllustration(animationValue: 0.25),
                ],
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
