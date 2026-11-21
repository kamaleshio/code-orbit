import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGitDataClient extends Mock implements GitDataClient {}

class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late AppDatabase db;
  late MockGitDataClient mockGitClient;
  late MockSecureStore mockSecureStore;
  late GitHubSyncPipeline pipeline;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    mockGitClient = MockGitDataClient();
    mockSecureStore = MockSecureStore();

    pipeline = GitHubSyncPipeline(
      db: db,
      gitDataClient: mockGitClient,
      secureStore: mockSecureStore,
    );

    // Setup default repo settings in database
    await db.repoSettingsDao.updateSettings(
      const RepoSettingsCompanion(
        repoOwner: Value('octocat'),
        repoName: Value('leetcode-solutions'),
        defaultBranch: Value('main'),
        syncFolder: Value('LeetCode'),
        useDifficultyFolders: Value(true),
        syncReadme: Value(true),
        syncNotesAndSketches: Value(true),
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('GitHubSyncPipeline Tests (Bug-proofing 4, 5, 6)', () {
    test(
        'pushActivity performs full atomic commit and updates activity sync state',
        () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

      when(() => mockGitClient.commitFilesAtomically(
            owner: any(named: 'owner'),
            repo: any(named: 'repo'),
            branch: any(named: 'branch'),
            commitMessage: any(named: 'commitMessage'),
            textFiles: any(named: 'textFiles'),
            binaryBase64Files: any(named: 'binaryBase64Files'),
            operationId: any(named: 'operationId'),
          )).thenAnswer((_) async => 'commit_sha_999');

      // Insert problem activity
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

      // Verify activity was updated in DB
      final updated = (await db.activityDao.getActivityById('act-101'))!;
      expect(updated.githubSyncState, 'synced');
      expect(updated.githubCommitSha, 'commit_sha_999');
      expect(updated.lastPushedContentHash, isNotNull);
      expect(updated.githubPath, contains('LeetCode/Easy/0001-two-sum/'));
    });

    test(
        'pushActivity skips push when content hash is unchanged (Bug-proofing 5)',
        () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

      when(() => mockGitClient.commitFilesAtomically(
            owner: any(named: 'owner'),
            repo: any(named: 'repo'),
            branch: any(named: 'branch'),
            commitMessage: any(named: 'commitMessage'),
            textFiles: any(named: 'textFiles'),
            binaryBase64Files: any(named: 'binaryBase64Files'),
            operationId: any(named: 'operationId'),
          )).thenAnswer((_) async => 'commit_sha_initial');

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

      // First push
      var act = (await db.activityDao.getActivityById('act-102'))!;
      final firstResult = await pipeline.pushActivity(act);
      expect(firstResult.success, isTrue);
      expect(firstResult.skipped, isFalse);

      // Second push with unchanged content
      act = (await db.activityDao.getActivityById('act-102'))!;
      final secondResult = await pipeline.pushActivity(act);

      expect(secondResult.success, isTrue);
      expect(secondResult.skipped, isTrue);
      expect(secondResult.commitSha, 'commit_sha_initial');

      // Verify GitDataClient was only called ONCE across both attempts
      verify(() => mockGitClient.commitFilesAtomically(
            owner: any(named: 'owner'),
            repo: any(named: 'repo'),
            branch: any(named: 'branch'),
            commitMessage: any(named: 'commitMessage'),
            textFiles: any(named: 'textFiles'),
            binaryBase64Files: any(named: 'binaryBase64Files'),
            operationId: any(named: 'operationId'),
          )).called(1);
    });

    test('pushActivity fails gracefully when GitHub is not connected',
        () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => null);

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'act-103',
          title: 'Reverse String',
          platform: 'LeetCode',
          topic: 'String',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 20),
          githubSyncState: const Value('pending'),
        ),
      );

      final act = (await db.activityDao.getActivityById('act-103'))!;
      final result = await pipeline.pushActivity(act);

      expect(result.success, isFalse);
      expect(result.error, contains('not connected'));

      final updated = (await db.activityDao.getActivityById('act-103'))!;
      expect(updated.githubSyncState, 'failed');
    });

    test('pushAllPending pushes all pending activities', () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

      when(() => mockGitClient.commitFilesAtomically(
            owner: any(named: 'owner'),
            repo: any(named: 'repo'),
            branch: any(named: 'branch'),
            commitMessage: any(named: 'commitMessage'),
            textFiles: any(named: 'textFiles'),
            binaryBase64Files: any(named: 'binaryBase64Files'),
            operationId: any(named: 'operationId'),
          )).thenAnswer((_) async => 'sha_all_pending');

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'pending-1',
          title: 'Problem 1',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 20),
          githubSyncState: const Value('pending'),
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
