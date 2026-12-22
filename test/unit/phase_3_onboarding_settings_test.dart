import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/onboarding/presentation/onboarding_screen.dart';
import 'package:codeorbit/features/settings/presentation/reminders_screen.dart';
import 'package:codeorbit/features/settings/presentation/settings_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class TestUserProfileNotifier extends UserProfileNotifier {
  TestUserProfileNotifier(UserProfile initial) {
    state = initial;
  }
}

void main() {
  group('WP1: UserProfile Domain & Logic Tests', () {
    test('Validates display name constraints (1 to 30 chars, trimmed)', () {
      expect(UserProfile.validateName('Kamalesh'), isNull);
      expect(UserProfile.validateName('A'), isNull);
      expect(UserProfile.validateName('   '), isNotNull);
      expect(UserProfile.validateName(''), isNotNull);
      expect(
        UserProfile.validateName(
            'This is a name that exceeds thirty characters in length'),
        isNotNull,
      );
    });

    test('Generates correct initials from various name formats', () {
      expect(
        const UserProfile(displayName: 'Kamalesh S').initials,
        'KS',
      );
      expect(
        const UserProfile(displayName: 'Kamalesh').initials,
        'K',
      );
      expect(
        const UserProfile(displayName: 'John Robert Doe').initials,
        'JD',
      );
      expect(
        const UserProfile(displayName: '').initials,
        'CO',
      );
      expect(
        const UserProfile(displayName: '   ').initials,
        'CO',
      );
    });

    test('Produces human greetings by time of day with display name', () {
      const user = UserProfile(displayName: 'Kamalesh');

      expect(user.greetingForHour(6), 'Good morning, Kamalesh');
      expect(user.greetingForHour(11), 'Good morning, Kamalesh');
      expect(user.greetingForHour(12), 'Good afternoon, Kamalesh');
      expect(user.greetingForHour(16), 'Good afternoon, Kamalesh');
      expect(user.greetingForHour(17), 'Good evening, Kamalesh');
      expect(user.greetingForHour(21), 'Good evening, Kamalesh');
      expect(user.greetingForHour(22), 'Good night, Kamalesh');
      expect(user.greetingForHour(3), 'Good night, Kamalesh');
    });

    test('Produces fallback greetings when display name is empty', () {
      const anonymous = UserProfile(displayName: '');

      expect(anonymous.greetingForHour(8), 'Good morning');
      expect(anonymous.greetingForHour(14), 'Good afternoon');
      expect(anonymous.greetingForHour(18), 'Good evening');
      expect(anonymous.greetingForHour(23), 'Good night');
    });

    test(
        'UserProfileNotifier correctly updates fields and clamps weekly goal (1-14)',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(userProfileProvider.notifier);

      notifier.saveDisplayName('  Dev Explorer  ');
      expect(container.read(userProfileProvider).displayName, 'Dev Explorer');

      // Weekly goal clamping
      notifier.setWeeklyGoal(5);
      expect(container.read(userProfileProvider).weeklyGoal, 5);

      notifier.setWeeklyGoal(0);
      expect(container.read(userProfileProvider).weeklyGoal, 1);

      notifier.setWeeklyGoal(14);
      expect(container.read(userProfileProvider).weeklyGoal, 14);

      notifier.setWeeklyGoal(20);
      expect(container.read(userProfileProvider).weeklyGoal, 14);

      // Theme mode
      notifier.setThemeMode('light');
      expect(container.read(userProfileProvider).themeMode, 'light');

      // Banner dismissal
      expect(
          container.read(userProfileProvider).profileBannerDismissed, isFalse);
      notifier.dismissProfileBanner();
      expect(
          container.read(userProfileProvider).profileBannerDismissed, isTrue);

      // Replay onboarding reset
      notifier.resetOnboarding();
      expect(container.read(userProfileProvider).onboardingStep, 0);
      expect(container.read(userProfileProvider).onboardingCompleted, isFalse);
    });
  });

  group('WP11: RemindersScreen Widget Tests', () {
    testWidgets(
        'Renders Reminders screen with timezone, permission controls, and multi-reminder card',
        (tester) async {
      tester.view.physicalSize = const Size(412, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const RemindersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Practice Reminders'), findsOneWidget);
      expect(find.text('Configured Reminders (0)'), findsOneWidget);
      expect(
        find.text('Battery-Friendly Delivery & Quiet Hours'),
        findsOneWidget,
      );
      expect(find.text('Send Test Notification'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
  });

  group('WP3: SettingsScreen Redesign (Apple-Style Grouped Lists) Tests', () {
    testWidgets(
        'Renders Apple-style grouped sections and initials profile card',
        (tester) async {
      tester.view.physicalSize = const Size(412, 3400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProfileProvider.overrideWith((ref) => TestUserProfileNotifier(
                  const UserProfile(
                    displayName: 'Kamalesh',
                    weeklyGoal: 3,
                  ),
                )),
            connectedAccountsStreamProvider
                .overrideWith((ref) => Stream.value([])),
            dashboardStatsProvider.overrideWith((ref) => const StreakStats(
                  currentStreak: 5,
                  bestStreak: 9,
                  totalSolved: 45,
                  totalMinutes: 120,
                  easyCount: 35,
                  mediumCount: 9,
                  hardCount: 1,
                  solvedToday: true,
                  solvedThisWeek: 3,
                  datesWithSolves: <String>{},
                  weekDaySolves: [false, true, true, false, true, false, false],
                )),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Profile Header card
      expect(find.text('Kamalesh'), findsOneWidget);
      expect(find.text('K'), findsOneWidget); // Initials
      expect(find.text('Profile'), findsOneWidget);

      // Section titles
      expect(find.text('Practice'), findsOneWidget);
      expect(find.text('Accounts & sync'), findsOneWidget);
      expect(find.text('Appearance & feedback'), findsOneWidget);
      expect(find.text('Data & privacy'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);

      // Practice elements
      expect(find.text('Weekly goal'), findsOneWidget);
      expect(find.text('Daily reminders'), findsOneWidget);

      // Appearance elements
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Orbit Ring Style'), findsNothing);
      expect(find.text('Reduce motion'), findsOneWidget);
      expect(find.text('Haptic feedback'), findsNothing);

      // Data elements (App Health & Diagnostics hidden behind 7-tap developer menu)
      expect(find.text('Export Practice History'), findsOneWidget);
      expect(find.text('App Health & Diagnostics'), findsNothing);
      expect(find.text('Disconnect All Accounts'), findsOneWidget);

      // Help & About elements
      expect(find.text('Replay Setup'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);

      // Tapping version 7 times reveals Developer -> App Health & Diagnostics
      final versionTile = find.text('v1.0.0 · Local-first practice orbit');
      await tester.ensureVisible(versionTile);
      for (int i = 0; i < 7; i++) {
        await tester.tap(versionTile);
        await tester.pump();
      }
      await tester.pump();
      expect(find.text('Developer'), findsOneWidget);
      expect(find.text('App Health & Diagnostics'), findsOneWidget);
    });
  });

  group('WP1: OnboardingScreen Multi-Step Flow Tests', () {
    testWidgets(
        'Step 1 Welcome and Step 2 Profile Setup validate name and goal stepper cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(412, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1 Welcome
      expect(find.text('Welcome to Code Orbit'), findsOneWidget);
      expect(find.text('STEP 1 OF 5'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      await tester.ensureVisible(find.text('Get Started'));
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      // Step 2 Profile inputs
      expect(find.text('Set up your profile'), findsOneWidget);
      expect(find.text('Your name or handle'), findsOneWidget);
      expect(find.text('Weekly practice target'), findsOneWidget);
      expect(find.text('Orbit ring style'), findsNothing);
      expect(find.text('Continue to Platforms'), findsOneWidget);
    });
  });
}
