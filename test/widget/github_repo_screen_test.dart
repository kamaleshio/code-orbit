import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/presentation/github_repo_screen.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockGitDataClient extends Mock implements GitDataClient {}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('GitHubRepoScreen Widget Tests (Step A1)', () {
    late AppDatabase db;

    final defaultSettings = RepoSettingsEntry(
      id: 'default',
      repoOwner: 'kamaleshio',
      repoName: 'code-orbit-solutions',
      defaultBranch: 'main',
      syncFolder: 'solutions',
      useDifficultyFolders: true,
      useLanguageFolders: false,
      useTimestampFilenames: false,
      commitMessageTemplate: '{platform} {number} {problem}',
      repeatSolvePolicy: 'update_all',
      syncReadme: true,
      syncNotesAndSketches: true,
      updatedAt: DateTime(2026, 11, 20),
    );

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    Widget createScreen({
      GitHubUser? user,
      GitHubDeviceFlowState flowState = const GitHubDeviceFlowState(),
      RepoSettingsEntry? settings,
      GitDataClient? gitDataClient,
      GitHubLastPushSummary lastPush = const GitHubLastPushSummary(),
    }) {
      return ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          gitHubUserFutureProvider.overrideWith((ref) => Future.value(user)),
          githubDeviceFlowProvider.overrideWith(
            (ref) => _FakeDeviceFlowNotifier(flowState),
          ),
          repoSettingsStreamProvider.overrideWith(
            (ref) => Stream.value(settings ?? defaultSettings),
          ),
          gitHubLastPushSummaryProvider.overrideWith((_) async => lastPush),
          pendingGitHubPushCountProvider.overrideWithValue(0),
          if (gitDataClient != null)
            gitDataClientProvider.overrideWithValue(gitDataClient),
        ],
        child: const MaterialApp(
          home: GitHubRepoScreen(),
        ),
      );
    }

    testWidgets(
        'renders Allow private repositories toggle cleanly when signed out',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createScreen(user: null));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Connect GitHub'), findsOneWidget);
      expect(find.text('Allow private repositories'), findsOneWidget);
      expect(find.text('Public repositories only'), findsNothing);
      expect(find.text('Sign in with GitHub'), findsOneWidget);
    });

    testWidgets('renders user code and copy button during device authorization',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const flowState = GitHubDeviceFlowState(
        status: DeviceFlowStatus.codeReceived,
        deviceCodeResponse: DeviceCodeResponse(
          deviceCode: 'dev-123',
          userCode: 'WDJB-MJHT',
          verificationUri: 'https://github.com/login/device',
          expiresIn: 900,
          interval: 5,
        ),
      );

      await tester.pumpWidget(createScreen(user: null, flowState: flowState));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Enter Code on GitHub'), findsOneWidget);
      expect(find.text('WDJB-MJHT'), findsOneWidget);
      expect(find.text('Copy Code'), findsOneWidget);
      expect(find.text('Open GitHub'), findsOneWidget);
      expect(find.textContaining('Expires in '), findsOneWidget);
    });

    testWidgets(
        'renders connected card with last push, Test connection 6-checks, Push all now, and scope reauth prompt',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockGit = MockGitDataClient();
      when(
        () => mockGit.testConnectionChecks(
          owner: 'kamaleshio',
          repo: 'code-orbit-solutions',
          branch: 'main',
        ),
      ).thenAnswer(
        (_) async => const [
          GitHubConnectionCheckItem(
            label: 'Token valid',
            passed: true,
            detail: 'Signed in as @kamaleshio',
          ),
          GitHubConnectionCheckItem(
            label: 'Scope',
            passed: true,
            detail: 'public_repo (public repositories only)',
          ),
          GitHubConnectionCheckItem(
            label: 'Repo reachable',
            passed: true,
            detail: 'kamaleshio/code-orbit-solutions (Public)',
          ),
          GitHubConnectionCheckItem(
            label: 'Push permission',
            passed: true,
            detail: 'Write access confirmed',
          ),
          GitHubConnectionCheckItem(
            label: 'Branch exists',
            passed: true,
            detail: 'main (abc1234)',
          ),
          GitHubConnectionCheckItem(
            label: 'Rate limit left',
            passed: true,
            detail: '4990 / 5000 remaining',
          ),
        ],
      );

      const user = GitHubUser(
        login: 'kamaleshio',
        name: 'Kamalesh',
        grantedScopes: ['public_repo'],
      );

      await tester.pumpWidget(
        createScreen(
          user: user,
          gitDataClient: mockGit,
          lastPush: GitHubLastPushSummary(
            pushedCount: 4,
            pushedAt: DateTime.now().subtract(const Duration(minutes: 2)),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('kamaleshio/code-orbit-solutions'),
          findsAtLeastNWidgets(1));
      expect(find.textContaining('Last push: 4 solutions, 2 min ago'),
          findsOneWidget);
      expect(find.text('Re-authorize with private access'), findsOneWidget);
      expect(find.text('Test connection'), findsOneWidget);
      expect(find.text('Push all now'), findsOneWidget);
      expect(find.text('Pick from my repos'), findsOneWidget);

      await tester.tap(find.text('Test connection'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('Token valid: Signed in as @kamaleshio'),
          findsOneWidget);
      expect(find.textContaining('Rate limit left: 4990 / 5000 remaining'),
          findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}

class _FakeDeviceFlowNotifier extends StateNotifier<GitHubDeviceFlowState>
    implements GitHubDeviceFlowNotifier {
  _FakeDeviceFlowNotifier(super.state);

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
