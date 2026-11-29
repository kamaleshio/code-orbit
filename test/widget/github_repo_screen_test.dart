import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/presentation/github_repo_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GitHubRepoScreen Widget Tests (Item 8, 9, 10)', () {
    late AppDatabase db;

    final defaultSettings = RepoSettingsEntry(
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
        ],
        child: const MaterialApp(
          home: GitHubRepoScreen(),
        ),
      );
    }

    testWidgets('renders unauthenticated pairing view initially',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createScreen(user: null));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Connect GitHub'), findsOneWidget);
      expect(find.text('Sign in to GitHub'), findsOneWidget);
      expect(find.text('GitHub OAuth Client ID'), findsNothing);
      expect(find.text('Sign in with GitHub'), findsOneWidget);
      expect(
          find.textContaining('Private repo is recommended'), findsOneWidget);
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
      expect(find.text('Open github.com/login/device'), findsOneWidget);
      expect(find.text('Waiting for authorization...'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets(
        'renders connected view with read-only username, existing/new repo tabs, and test/disconnect controls',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const user = GitHubUser(
        login: 'octocat',
        name: 'The Octocat',
      );

      await tester.pumpWidget(createScreen(user: user));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('The Octocat'), findsOneWidget);
      expect(find.text('GitHub Username (Detected)'), findsOneWidget);
      final usernameField = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('gh_user_octocat')),
          matching: find.byType(TextField),
        ),
      );
      expect(usernameField.readOnly, isTrue);

      expect(find.text('Connected'), findsOneWidget);
      expect(find.text('Test connection'), findsOneWidget);
      expect(find.text('Disconnect'), findsOneWidget);
      expect(find.text('Use existing repo'), findsOneWidget);
      expect(find.text('Create new repo'), findsOneWidget);

      await tester.tap(find.text('Create new repo'));
      await tester.pumpAndSettle();
      expect(find.text('New Repository Name'), findsOneWidget);
      expect(find.text('Private repository (Recommended)'), findsOneWidget);
      expect(find.text('Push Pending Solves Now'), findsOneWidget);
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
  Future<void> startFlow({String? clientId, bool publicOnly = false}) async {}
}
