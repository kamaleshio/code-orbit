import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/presentation/connected_accounts_screen.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/presentation/github_repo_screen.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_manual_cookie_dialog.dart';
import 'package:codeorbit/features/study_workspace/presentation/study_workspace_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLeetCodeAuthClient extends Mock implements LeetCodeAuthClient {}

class FakeDeviceFlowNotifier extends StateNotifier<GitHubDeviceFlowState>
    implements GitHubDeviceFlowNotifier {
  FakeDeviceFlowNotifier(super.state);

  @override
  late final Ref ref;

  @override
  void cancel() {
    state = const GitHubDeviceFlowState();
  }

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> switchAccount() async {}

  @override
  Future<void> skipRepoSelection() async {}

  @override
  void pollNowOnResume() {}

  @override
  Future<void> startFlow({
    String? clientId,
    bool allowPrivateRepos = false,
  }) async {}
}

void main() {
  group(
      'Screen Responsiveness Tests at 320, 360, 412 widths @ 1.3x text scale (Bug-proofing 12)',
      () {
    late AppDatabase db;
    late MockLeetCodeAuthClient mockAuthClient;

    setUp(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase.forTesting(NativeDatabase.memory());
      mockAuthClient = MockLeetCodeAuthClient();
    });

    tearDown(() async {
      await db.close();
    });

    const screenWidths = [320.0, 360.0, 412.0];
    const textScale = 1.3;

    for (final width in screenWidths) {
      testWidgets(
          'ConnectedAccountsScreen renders cleanly at ${width}px @ 1.3x scale without overflow',
          (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              connectedAccountsStreamProvider.overrideWith(
                (ref) => Stream.value([
                  ConnectedAccountEntry(
                    id: 'leetcode-1',
                    platform: 'leetcode',
                    username: 'code_warrior',
                    status: 'connected',
                    mode: 'authenticated',
                    importedCount: 42,
                    lastSyncAddedCount: 0,
                    lastSyncAt: DateTime(2026, 11, 21),
                    createdAt: DateTime(2026, 11, 20),
                    updatedAt: DateTime(2026, 11, 21),
                  ),
                ]),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(
                  textScaler: TextScaler.linear(textScale),
                ),
                child: ConnectedAccountsScreen(),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Connected Accounts'), findsOneWidget);
        expect(find.text('LeetCode'), findsOneWidget);
        await tester.scrollUntilVisible(find.text('Codeforces'), 200);
        expect(find.text('Codeforces'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Scroll down to Tier B section to verify responsiveness and absence of overflow
        await tester.scrollUntilVisible(find.text('HackerRank'), 200);
        expect(find.text('HackerRank'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      });

      testWidgets(
          'GitHubRepoScreen renders cleanly at ${width}px @ 1.3x scale without overflow',
          (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              gitHubUserFutureProvider
                  .overrideWith((ref) => Future.value(null)),
              githubDeviceFlowProvider.overrideWith(
                (ref) => FakeDeviceFlowNotifier(const GitHubDeviceFlowState()),
              ),
              repoSettingsStreamProvider.overrideWith(
                (ref) => Stream.value(RepoSettingsEntry(
                  id: 'default',
                  repoOwner: 'octocat',
                  repoName: 'leetcode-solutions',
                  defaultBranch: 'main',
                  syncFolder: 'LeetCode',
                  useDifficultyFolders: true,
                  useLanguageFolders: false,
                  useTimestampFilenames: false,
                  commitMessageTemplate: '{platform} {number} {problem}',
                  repeatSolvePolicy: 'update_all',
                  syncReadme: true,
                  syncNotesAndSketches: true,
                  updatedAt: DateTime(2026, 11, 20),
                )),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(
                  textScaler: TextScaler.linear(textScale),
                ),
                child: GitHubRepoScreen(),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Connect GitHub'), findsOneWidget);
        expect(find.text('Sign in with GitHub'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      });

      testWidgets(
          'StudyWorkspaceScreen renders cleanly at ${width}px @ 1.3x scale without overflow',
          (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(
                  textScaler: TextScaler.linear(textScale),
                ),
                child: StudyWorkspaceScreen(activityId: 'dummy-id'),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Study Workspace'), findsOneWidget);
        expect(find.text('Problem'), findsOneWidget);
        expect(find.text('Scratchpad'), findsOneWidget);
        expect(find.text('Topics'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      });

      testWidgets(
          'LeetCodeManualCookieDialog renders cleanly at ${width}px @ 1.3x scale without overflow',
          (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              leetCodeAuthClientProvider.overrideWithValue(mockAuthClient),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const MediaQuery(
                data: MediaQueryData(
                  textScaler: TextScaler.linear(textScale),
                ),
                child: Scaffold(
                  body: LeetCodeManualCookieDialog(),
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Connect LeetCode (Auth Mode)'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      });
    }
  });
}
