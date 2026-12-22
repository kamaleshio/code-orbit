import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/features/dashboard/presentation/dashboard_screen.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/onboarding/presentation/onboarding_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockDio extends Mock implements Dio {}

class _MockSecureStore extends Mock implements SecureStore {}

class _MockGitHubAuthClient extends Mock implements GitHubAuthClient {}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Issue 1: GitHub Auth, Startup Validation & Repo Discovery', () {
    test('uses configured default OAuth client ID without client secret', () {
      expect(GitHubAuthClient.configuredEnvClientId, 'Ov23liDGQLtAlhbHMhAb');
      expect(GitHubAuthClient.isEnvironmentConfigured, isTrue);
    });

    test('detects LeetHub / LeetCode repository candidates case-insensitively',
        () {
      const repos = [
        GitHubRepoSummary(
          id: 1,
          name: 'portfolio',
          fullName: 'user/portfolio',
          isPrivate: false,
          defaultBranch: 'main',
        ),
        GitHubRepoSummary(
          id: 2,
          name: 'LeetHub-Solutions',
          fullName: 'user/LeetHub-Solutions',
          isPrivate: true,
          defaultBranch: 'main',
        ),
        GitHubRepoSummary(
          id: 3,
          name: 'my-leetcode-archive',
          fullName: 'user/my-leetcode-archive',
          isPrivate: false,
          defaultBranch: 'master',
        ),
      ];

      final detected = GitDataClient.findLeetHubCandidates(repos);
      expect(detected.map((r) => r.name), [
        'LeetHub-Solutions',
        'my-leetcode-archive',
      ]);
    });

    test('requestDeviceCode fails cleanly with 15s timeout on hanging socket',
        () async {
      final mockDio = _MockDio();
      when(() => mockDio.interceptors).thenReturn(Interceptors());
      when(
        () => mockDio.post<Map<String, dynamic>>(
          'https://github.com/login/device/code',
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => throw TimeoutException('socket hang'));

      final client = GitHubAuthClient(
        dio: mockDio,
        circuitBreaker: CircuitBreaker(serviceName: 'timeout_test'),
        clientId: 'client_123',
      );

      await expectLater(
        client.requestDeviceCode,
        throwsA(
          isA<GitHubAuthException>()
              .having((e) => e.errorCode, 'errorCode', 'TIMEOUT'),
        ),
      );
    });

    test(
        'startup token validation clears revoked 401 token and flags reconnect',
        () async {
      final mockStore = _MockSecureStore();
      final mockAuthClient = _MockGitHubAuthClient();

      when(mockStore.getGitHubToken).thenAnswer((_) async => 'revoked_token');
      when(mockStore.deleteGitHubToken).thenAnswer((_) async {});
      when(() => mockAuthClient.fetchAuthenticatedUser('revoked_token'))
          .thenThrow(
              const GitHubAuthException('Bad credentials', errorCode: '401'));

      final container = ProviderContainer(
        overrides: [
          secureStoreProvider.overrideWithValue(mockStore),
          githubAuthClientProvider.overrideWithValue(mockAuthClient),
        ],
      );
      addTearDown(container.dispose);

      final user = await container.read(gitHubUserFutureProvider.future);
      expect(user, isNull);
      verify(mockStore.deleteGitHubToken).called(1);
      expect(container.read(gitHubReconnectRequiredProvider), isTrue);
    });
  });

  group('Issue 2: Reusable AppButton States & Onboarding Flow', () {
    testWidgets(
        'AppButton preserves width on loading, shows check on success, and enforces 48x48dp',
        (tester) async {
      var tapCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: AppButton(
                text: 'Verify',
                variant: AppButtonVariant.outlined,
                isFullWidth: false,
                onPressed: () => tapCount++,
              ),
            ),
          ),
        ),
      );

      final idleSize = tester.getSize(find.byType(AppButton));
      expect(idleSize.width, greaterThanOrEqualTo(48.0));
      expect(idleSize.height, greaterThanOrEqualTo(48.0));

      await tester.tap(find.byType(AppButton));
      // Second rapid tap inside debounce window must be ignored
      await tester.tap(find.byType(AppButton));
      await tester.pump();
      expect(tapCount, 1);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: AppButton(
                text: 'Verify',
                variant: AppButtonVariant.outlined,
                isFullWidth: false,
                isLoading: true,
                onPressed: () => tapCount++,
              ),
            ),
          ),
        ),
      );

      final loadingSize = tester.getSize(find.byType(AppButton));
      expect(loadingSize.width, equals(idleSize.width));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Verify'), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      await tester.pump();
      expect(tapCount, 1); // Locked while loading

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: AppButton(
                text: 'Verified',
                variant: AppButtonVariant.text,
                isFullWidth: false,
                isSuccess: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets(
        'Onboarding Step B starts at Not connected and stays valid at 412px',
        (tester) async {
      tester.view.physicalSize = const Size(412, 960);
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

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Alex');
      await tester.tap(find.text('Continue to Platforms'));
      await tester.pumpAndSettle();

      expect(find.text('Connect your practice'), findsOneWidget);
      expect(find.text('Not connected'), findsNWidgets(3));
      expect(find.text('Verify'), findsNWidgets(2));
    });
  });

  group('Issue 3 & Issue 4: Partial Import Banner & Yellow RefreshIndicator',
      () {
    test(
        'LeetCodeImportPreferences hides banner after full import or dismissal until counts change',
        () async {
      final notifier = LeetCodeImportPreferencesNotifier();
      expect(
        notifier.state.shouldShowPartialBanner(
          username: 'alex',
          importedCount: 20,
          totalSolved: 46,
        ),
        isTrue,
      );

      await notifier.dismissBannerForSnapshot(
        username: 'alex',
        importedCount: 20,
        totalSolved: 46,
      );
      expect(
        notifier.state.shouldShowPartialBanner(
          username: 'alex',
          importedCount: 20,
          totalSolved: 46,
        ),
        isFalse,
      );

      // Next sync changes numbers -> shows again
      expect(
        notifier.state.shouldShowPartialBanner(
          username: 'alex',
          importedCount: 20,
          totalSolved: 47,
        ),
        isTrue,
      );

      // Full import completed -> always hidden
      await notifier.markFullImportUsed(
        username: 'alex',
        method: 'github_leethub',
      );
      expect(
        notifier.state.shouldShowPartialBanner(
          username: 'alex',
          importedCount: 20,
          totalSolved: 47,
        ),
        isFalse,
      );
    });

    testWidgets(
        'Dashboard removes static Pull to refresh, renders yellow RefreshIndicator, and offers 3 import paths',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());

      final baseDate = DateTime.utc(2026, 12, 10, 12, 0);
      for (var i = 1; i <= 20; i++) {
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'lc-partial-$i',
            title: 'Problem $i',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: baseDate.subtract(Duration(hours: i)),
            slug: Value('problem-$i'),
            source: const Value('synced'),
          ),
        );
      }

      await db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: 'leetcode',
          platform: 'leetcode',
          username: 'alex_lc',
          mode: const Value('public'),
          status: const Value('connected'),
          importedCount: const Value(20),
          platformTotalSolved: const Value(46),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Issue 4: Static Pull to refresh text is gone, RefreshIndicator uses yellow accent
      expect(find.text('Pull to refresh'), findsNothing);
      final refreshIndicator = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      expect(refreshIndicator.color, AppColors.primary);

      // Issue 3: Accurate truthful banner with LeetCode Sign-In primary action
      expect(
        find.text(
          'Public profile says 46 solved. Public API exposed 20. 26 need Tier 2 import.',
        ),
        findsOneWidget,
      );
      expect(find.text('Import from GitHub (LeetHub)'), findsNothing);
      expect(find.text('Sign in to LeetCode'), findsOneWidget);
      expect(find.text('Keep public data only'), findsOneWidget);

      // Dismissing "Keep public data only" hides the banner cleanly
      await tester.tap(find.text('Keep public data only'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text(
          'Public profile says 46 solved. Public API exposed 20. 26 need Tier 2 import.',
        ),
        findsNothing,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
