import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGitDataClient extends Mock implements GitDataClient {}

class MockSecureStore extends Mock implements SecureStore {}

class MockGitHubAuthClient extends Mock implements GitHubAuthClient {}

void main() {
  late AppDatabase db;
  late MockGitDataClient mockGitClient;
  late MockSecureStore mockSecureStore;
  late MockGitHubAuthClient mockAuthClient;
  late GitHubSyncPipeline pipeline;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    mockGitClient = MockGitDataClient();
    mockSecureStore = MockSecureStore();
    mockAuthClient = MockGitHubAuthClient();

    when(() => mockAuthClient.fetchAuthenticatedUser(any())).thenAnswer(
      (_) async => const GitHubUser(
        login: 'octocat',
        name: 'Octo Cat',
        email: 'octo@example.com',
      ),
    );

    pipeline = GitHubSyncPipeline(
      db: db,
      gitDataClient: mockGitClient,
      secureStore: mockSecureStore,
      authClient: mockAuthClient,
      delayFn: (_) async {},
    );

    await db.repoSettingsDao.updateSettings(
      const RepoSettingsCompanion(
        repoOwner: Value('octocat'),
        repoName: Value('code-orbit-solutions'),
        defaultBranch: Value('main'),
        syncFolder: Value('solutions'),
        useDifficultyFolders: Value(true),
        syncReadme: Value(true),
        syncNotesAndSketches: Value(true),
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('GitHubSyncPipeline Contents API & Retry Queue', () {
    test('pushActivity commits via Contents API with Add commit message',
        () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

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
          commitSha: 'commit_sha_999',
          commitUrl:
              'https://github.com/octocat/code-orbit-solutions/commit/commit_sha_999',
          contentSha: 'blob_sha_1',
        ),
      );

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'act-101',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 20),
          problemNumber: const Value('1'),
          slug: const Value('two-sum'),
          language: const Value('python3'),
          solutionCode: const Value('class Solution:\n    pass'),
          githubSyncState: const Value('pending'),
        ),
      );

      final act = (await db.activityDao.getActivityById('act-101'))!;
      final result = await pipeline.pushActivity(act);

      expect(result.success, isTrue);
      expect(result.skipped, isFalse);
      expect(result.commitSha, 'commit_sha_999');
      expect(
        result.commitUrl,
        'https://github.com/octocat/code-orbit-solutions/commit/commit_sha_999',
      );

      final updated = (await db.activityDao.getActivityById('act-101'))!;
      expect(updated.githubSyncState, 'synced');
      expect(updated.githubCommitSha, 'commit_sha_999');
      expect(
        updated.githubCommitUrl,
        'https://github.com/octocat/code-orbit-solutions/commit/commit_sha_999',
      );
      expect(updated.githubPath, 'solutions/Easy/0001-two-sum/');

      verify(
        () => mockGitClient.putFileContent(
          owner: 'octocat',
          repo: 'code-orbit-solutions',
          branch: 'main',
          path: 'solutions/Easy/0001-two-sum/0001-two-sum.py',
          content: any(named: 'content'),
          message: 'Add: 1. Two Sum [Easy] (python3)',
          authorName: 'Octo Cat',
          authorEmail: 'octo@example.com',
          sha: null,
        ),
      ).called(1);
    });

    test('pushActivity skips push when content hash is unchanged', () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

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
          commitSha: 'commit_sha_initial',
          commitUrl:
              'https://github.com/octocat/code-orbit-solutions/commit/commit_sha_initial',
          contentSha: 'blob_sha_2',
        ),
      );

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'act-102',
          title: 'Valid Palindrome',
          platform: 'LeetCode',
          topic: 'String',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 20),
          problemNumber: const Value('125'),
          slug: const Value('valid-palindrome'),
          language: const Value('cpp'),
          solutionCode: const Value('bool isPalindrome() { return true; }'),
          githubSyncState: const Value('pending'),
        ),
      );

      var act = (await db.activityDao.getActivityById('act-102'))!;
      final firstResult = await pipeline.pushActivity(act);
      expect(firstResult.success, isTrue);
      expect(firstResult.skipped, isFalse);

      act = (await db.activityDao.getActivityById('act-102'))!;
      final secondResult = await pipeline.pushActivity(act);
      expect(secondResult.success, isTrue);
      expect(secondResult.skipped, isTrue);
      expect(secondResult.commitSha, 'commit_sha_initial');

      // 3 files pushed once (solution + problem README + root README), zero on 2nd call
      verify(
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
      ).called(3);
    });

    test('pushActivity marks pending_push when offline and retry pushes once',
        () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

      var isOffline = true;
      var pushCalls = 0;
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
      ).thenAnswer((_) async {
        if (isOffline) {
          throw Exception('SocketException: Network is unreachable');
        }
        pushCalls++;
        return (
          commitSha: 'recovered_sha',
          commitUrl:
              'https://github.com/octocat/code-orbit-solutions/commit/recovered_sha',
          contentSha: 'blob_ok',
        );
      });

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'act-offline-1',
          title: 'Merge Two Sorted Lists',
          platform: 'LeetCode',
          topic: 'Linked List',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 20),
          problemNumber: const Value('21'),
          slug: const Value('merge-two-sorted-lists'),
          language: const Value('dart'),
          solutionCode: const Value('void merge() {}'),
          githubSyncState: const Value('pending'),
        ),
      );

      final initialAct =
          (await db.activityDao.getActivityById('act-offline-1'))!;
      final firstFail = await pipeline.pushActivity(initialAct);
      expect(firstFail.success, isFalse);

      final queued = (await db.activityDao.getActivityById('act-offline-1'))!;
      expect(queued.githubSyncState, 'pending_push');

      // Simulate connectivity restored before retry runs
      isOffline = false;
      await pipeline.retryPendingWithBackoff(maxAttempts: 2);

      final recovered =
          (await db.activityDao.getActivityById('act-offline-1'))!;
      expect(recovered.githubSyncState, 'synced');
      expect(recovered.githubCommitSha, 'recovered_sha');
      expect(pushCalls, 3); // 1 problem + 1 problem README + 1 root README once

      // Calling retry again should push nothing because pending queue is empty
      await pipeline.retryPendingWithBackoff(maxAttempts: 2);
      expect(pushCalls, 3);
    });

    test('pushAllPending pushes pending_push and pending items together',
        () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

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
          commitSha: 'sha_batch',
          commitUrl:
              'https://github.com/octocat/code-orbit-solutions/commit/sha_batch',
          contentSha: 'blob_batch',
        ),
      );

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'pending-1',
          title: 'Problem 1',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 20),
          githubSyncState: const Value('pending_push'),
        ),
      );
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'pending-2',
          title: 'Problem 2',
          platform: 'LeetCode',
          topic: 'Math',
          difficulty: 'Medium',
          completionDate: DateTime(2026, 11, 20),
          githubSyncState: const Value('pending'),
        ),
      );

      final summary = await pipeline.pushAllPending();
      expect(summary.pushed, 2);
      expect(summary.failed, 0);
      expect(summary.skipped, 0);
    });
  });
}
