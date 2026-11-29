import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/leetcode_submission_detector.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGitDataClient extends Mock implements GitDataClient {}

class _MockSecureStore extends Mock implements SecureStore {}

class _MockAuthClient extends Mock implements GitHubAuthClient {}

void main() {
  late AppDatabase db;
  late _MockGitDataClient mockGitClient;
  late _MockSecureStore mockSecureStore;
  late _MockAuthClient mockAuthClient;
  late LeetCodeSolveRecorder recorder;

  const twoSum = PlatformProblemDetail(
    platform: 'LeetCode',
    problemNumber: '1',
    title: 'Two Sum',
    titleSlug: 'two-sum',
    difficulty: 'Easy',
    tags: ['Array', 'Hash Table'],
    problemUrl: 'https://leetcode.com/problems/two-sum/',
    statementHtml: '<p>Find indices.</p>',
  );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    mockGitClient = _MockGitDataClient();
    mockSecureStore = _MockSecureStore();
    mockAuthClient = _MockAuthClient();

    when(() => mockAuthClient.fetchAuthenticatedUser(any())).thenAnswer(
      (_) async => const GitHubUser(
        login: 'octocat',
        name: 'Octocat',
        email: 'octocat@users.noreply.github.com',
      ),
    );
    when(() => mockSecureStore.getGitHubToken())
        .thenAnswer((_) async => 'gho_token');

    await db.repoSettingsDao.updateSettings(
      const RepoSettingsCompanion(
        repoOwner: Value('octocat'),
        repoName: Value('code-orbit-solutions'),
        defaultBranch: Value('main'),
        syncFolder: Value('solutions'),
      ),
    );

    final pipeline = GitHubSyncPipeline(
      db: db,
      gitDataClient: mockGitClient,
      secureStore: mockSecureStore,
      authClient: mockAuthClient,
      delayFn: (_) async {},
    );
    recorder = LeetCodeSolveRecorder(db: db, githubPipeline: pipeline);
  });

  tearDown(() async => db.close());

  test('Wrong Answer and TLE never pass Accepted check or trigger GitHub push',
      () async {
    final wrongAnswer = LeetCodeSubmissionCheckEvent.fromJson({
      'state': 'SUCCESS',
      'status_code': 11,
      'status_msg': 'Wrong Answer',
      'submission_id': '9001',
    });
    final tle = LeetCodeSubmissionCheckEvent.fromJson({
      'state': 'SUCCESS',
      'status_code': 14,
      'status_msg': 'Time Limit Exceeded',
      'submission_id': '9002',
    });

    expect(wrongAnswer.isCompleted, isTrue);
    expect(wrongAnswer.isAccepted, isFalse);
    expect(tle.isAccepted, isFalse);

    await expectLater(
      () => recorder.recordAcceptedAndPush(
        problem: twoSum,
        submission: wrongAnswer,
        attemptNumber: 1,
        autoPushToGitHub: true,
      ),
      throwsStateError,
    );

    verifyNever(
      () => mockGitClient.putFileContent(
        owner: any(named: 'owner'),
        repo: any(named: 'repo'),
        branch: any(named: 'branch'),
        path: any(named: 'path'),
        content: any(named: 'content'),
        message: any(named: 'message'),
        authorName: any(named: 'authorName'),
        authorEmail: any(named: 'authorEmail'),
        sha: any(named: 'sha'),
      ),
    );
    expect(await db.activityDao.getAllActivities(), isEmpty);
  });

  test('Accepted submit saves once and re-solve updates the same row (dedup)',
      () async {
    when(
      () => mockGitClient.putFileContent(
        owner: any(named: 'owner'),
        repo: any(named: 'repo'),
        branch: any(named: 'branch'),
        path: any(named: 'path'),
        content: any(named: 'content'),
        message: any(named: 'message'),
        authorName: any(named: 'authorName'),
        authorEmail: any(named: 'authorEmail'),
        sha: any(named: 'sha'),
      ),
    ).thenAnswer(
      (_) async => (
        commitSha: 'sha_first',
        commitUrl:
            'https://github.com/octocat/code-orbit-solutions/commit/sha_first',
        contentSha: 'blob_1',
      ),
    );

    final firstAccepted = LeetCodeSubmissionCheckEvent.fromJson({
      'state': 'SUCCESS',
      'status_code': 10,
      'status_msg': 'Accepted',
      'submission_id': '1001',
      'lang': 'python3',
      'code': 'class Solution:\n    pass',
      'status_runtime': '24 ms',
      'status_memory': '16.5 MB',
    });

    final out1 = await recorder.recordAcceptedAndPush(
      problem: twoSum,
      submission: firstAccepted,
      attemptNumber: 2,
      autoPushToGitHub: true,
    );

    expect(out1.pushed, isTrue);
    expect(out1.pendingPush, isFalse);
    expect(out1.activity.notes, 'Accepted on attempt #2');

    final secondAccepted = LeetCodeSubmissionCheckEvent.fromJson({
      'state': 'SUCCESS',
      'status_code': 10,
      'status_msg': 'Accepted',
      'submission_id': '1002',
      'lang': 'cpp',
      'code': 'class Solution {};',
      'status_runtime': '4 ms',
      'status_memory': '11.2 MB',
    });

    final out2 = await recorder.recordAcceptedAndPush(
      problem: twoSum,
      submission: secondAccepted,
      attemptNumber: 1,
      autoPushToGitHub: true,
    );

    expect(out2.pushed, isTrue);
    final allRows = await db.activityDao.getAllActivities();
    expect(allRows.length, 1);
    expect(allRows.first.id, out1.activity.id);
    expect(allRows.first.language, 'cpp');
  });
}
