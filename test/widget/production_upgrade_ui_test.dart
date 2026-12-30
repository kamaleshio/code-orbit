import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/dashboard_screen.dart';
import 'package:codeorbit/features/insights/presentation/insights_screen.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/rewards/presentation/collection_screen.dart';
import 'package:codeorbit/features/settings/presentation/settings_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestProfileNotifier extends UserProfileNotifier {
  _TestProfileNotifier(UserProfile initial) {
    state = initial;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Dashboard shows Coding Streak header and removes Daily Focus & Stardust',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime.now();
    await db.activityDao.insertActivity(
      ActivitiesCompanion.insert(
        id: 'd1',
        title: 'Two Sum',
        platform: 'LeetCode',
        topic: 'Array',
        difficulty: 'Easy',
        completionDate: now,
      ),
    );
    await db.activityDao.insertActivity(
      ActivitiesCompanion.insert(
        id: 'd2',
        title: '3Sum',
        platform: 'LeetCode',
        topic: 'Array',
        difficulty: 'Medium',
        completionDate: now.subtract(const Duration(days: 1)),
      ),
    );

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          userProfileProvider.overrideWith(
            (_) => _TestProfileNotifier(const UserProfile(displayName: 'Alex')),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const DashboardScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
    expect(find.text('2 Days'), findsWidgets);
    expect(find.textContaining('Stardust'), findsNothing);
    expect(find.text('Daily Focus'), findsNothing);
    expect(find.text('Start Practicing'), findsNothing);
    expect(find.text('Log a solve'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets(
      'Insights displays Current, Longest, Active Days and Milestones without duplicate streak card',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime.now();
    await db.activityDao.insertActivity(
      ActivitiesCompanion.insert(
        id: 'i1',
        title: 'Binary Search',
        platform: 'LeetCode',
        topic: 'Binary Search',
        difficulty: 'Easy',
        completionDate: now,
      ),
    );

    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const InsightsScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Coding streak'), findsOneWidget);
    expect(find.text('Current'), findsOneWidget);
    expect(find.text('Longest'), findsOneWidget);
    expect(find.text('Active days'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets(
      'CollectionScreen hides Stardust and scales cleanly on narrow mobile and tablet',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    for (final size in const [Size(320, 640), Size(720, 900)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CollectionScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Stellar Collection'), findsOneWidget);
      expect(find.textContaining('Stardust'), findsNothing);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets(
      'SettingsScreen places Connected Platforms near top and About the Developer at absolute bottom',
      (tester) async {
    tester.view.physicalSize = const Size(412, 3400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProfileProvider.overrideWith(
            (_) => _TestProfileNotifier(
              const UserProfile(displayName: 'Alex', weeklyGoal: 5),
            ),
          ),
          connectedAccountsStreamProvider.overrideWith((_) => Stream.value([])),
          dashboardStatsProvider.overrideWith((_) => StreakStats.empty),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final profileTop = tester.getTopLeft(find.text('Profile')).dy;
    final accountsTop =
        tester.getTopLeft(find.text('Account & Integrations')).dy;
    final platformAccountsTop =
        tester.getTopLeft(find.text('Platform Accounts')).dy;
    final resetTop = tester.getTopLeft(find.text('Reset & disconnect')).dy;
    final privacyTop = tester.getTopLeft(find.text('Privacy Policy')).dy;
    final devTop = tester.getTopLeft(find.text('About the Developer')).dy;

    expect(find.text('Platforms & Accounts'), findsNothing);
    expect(profileTop, lessThan(accountsTop));
    expect(accountsTop, lessThan(platformAccountsTop));
    expect(devTop, greaterThan(resetTop));
    expect(devTop, greaterThan(privacyTop));

    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('LinkedIn'), findsOneWidget);
    expect(find.text('View Repository'), findsOneWidget);
    expect(find.text('Fork & Contribute'), findsOneWidget);
    expect(find.text('Kamalesh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
