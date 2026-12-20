import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_file_formatter.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    mockGitClient = MockGitDataClient();
    mockSecureStore = MockSecureStore();
    mockAuthClient = MockGitHubAuthClient();

    when(() => mockSecureStore.getGitHubScope())
        .thenAnswer((_) async => 'repo');

    when(() => mockAuthClient.fetchAuthenticatedUser(any())).thenAnswer(
      (_) async => const GitHubUser(
        id: 4242,
        login: 'kamaleshio',
        name: 'Kamalesh',
        email: null,
        grantedScopes: ['repo'],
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
        repoOwner: Value('kamaleshio'),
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

  group('GitHubSyncPipeline Git Data API, Batching & Code Missing (Step A1)',
      () {
    test(
        'pushActivity commits atomically in 1 commit with author date, noreply email, and layout',
        () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

      Map<String, String>? capturedFiles;
      String? capturedMessage;
      String? capturedAuthorEmail;
      DateTime? capturedAuthorDate;

      when(
        () => mockGitClient.commitFilesAtomically(
          owner: any(named: 'owner'),
          repo: any(named: 'repo'),
          branch: any(named: 'branch'),
          commitMessage: any(named: 'commitMessage'),
          textFiles: any(named: 'textFiles'),
          binaryBase64Files: any(named: 'binaryBase64Files'),
          authorName: any(named: 'authorName'),
          authorEmail: any(named: 'authorEmail'),
          authorDate: any(named: 'authorDate'),
          operationId: any(named: 'operationId'),
        ),
      ).thenAnswer((inv) async {
        capturedFiles = inv.namedArguments[#textFiles] as Map<String, String>;
        capturedMessage = inv.namedArguments[#commitMessage] as String;
        capturedAuthorEmail = inv.namedArguments[#authorEmail] as String?;
        capturedAuthorDate = inv.namedArguments[#authorDate] as DateTime?;
        return const GitAtomicCommitResult(
          commitSha: 'commit_sha_999',
          commitUrl:
              'https://github.com/kamaleshio/code-orbit-solutions/commit/commit_sha_999',
        );
      });

      final solveTime = DateTime(2026, 11, 20, 19, 4);
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'act-101',
          title: 'Same Tree',
          platform: 'LeetCode',
          topic: 'Tree',
          difficulty: 'Easy',
          completionDate: solveTime,
          solvedAt: Value(solveTime),
          problemNumber: const Value('100'),
          slug: const Value('same-tree'),
          problemUrl: const Value('https://leetcode.com/problems/same-tree/'),
          language: const Value('python3'),
          solutionCode: const Value('class Solution:\n    pass'),
          githubSyncState: const Value('pending_push'),
        ),
      );

      final act = (await db.activityDao.getActivityById('act-101'))!;
      final result = await pipeline.pushActivity(act);

      expect(result.success, isTrue);
      expect(result.skipped, isFalse);
      expect(result.commitSha, 'commit_sha_999');
      expect(capturedMessage, 'Add: 100. Same Tree [Easy] (python3)');
      expect(
        capturedAuthorEmail,
        '4242+kamaleshio@users.noreply.github.com',
      );
      expect(capturedAuthorDate, solveTime);
      expect(
        capturedFiles!.keys,
        containsAll([
          'solutions/Easy/0100-same-tree/0100-same-tree.py',
          'solutions/Easy/0100-same-tree/README.md',
          'README.md',
        ]),
      );

      final updated = (await db.activityDao.getActivityById('act-101'))!;
      expect(updated.githubSyncState, 'synced');
      expect(updated.githubPath, 'solutions/Easy/0100-same-tree/');
    });

    test('pushActivity skips push when content hash is unchanged', () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

      when(
        () => mockGitClient.commitFilesAtomically(
          owner: any(named: 'owner'),
          repo: any(named: 'repo'),
          branch: any(named: 'branch'),
          commitMessage: any(named: 'commitMessage'),
          textFiles: any(named: 'textFiles'),
          binaryBase64Files: any(named: 'binaryBase64Files'),
          authorName: any(named: 'authorName'),
          authorEmail: any(named: 'authorEmail'),
          authorDate: any(named: 'authorDate'),
          operationId: any(named: 'operationId'),
        ),
      ).thenAnswer(
        (_) async => const GitAtomicCommitResult(
          commitSha: 'commit_sha_initial',
          commitUrl:
              'https://github.com/kamaleshio/code-orbit-solutions/commit/commit_sha_initial',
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
          githubSyncState: const Value('pending_push'),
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

      verify(
        () => mockGitClient.commitFilesAtomically(
          owner: any(named: 'owner'),
          repo: any(named: 'repo'),
          branch: any(named: 'branch'),
          commitMessage: any(named: 'commitMessage'),
          textFiles: any(named: 'textFiles'),
          binaryBase64Files: any(named: 'binaryBase64Files'),
          authorName: any(named: 'authorName'),
          authorEmail: any(named: 'authorEmail'),
          authorDate: any(named: 'authorDate'),
          operationId: any(named: 'operationId'),
        ),
      ).called(1);
    });

    test('marks code_missing and NEVER pushes placeholder code', () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'cf-1',
          title: 'Watermelon',
          platform: 'Codeforces',
          topic: 'Math',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 11, 20),
          githubSyncState: const Value('pending_push'),
        ),
      );

      final summary = await pipeline.pushAllPending();
      expect(summary.pushed, 0);
      expect(summary.codeMissingCount, 1);
      expect(summary.codeMissingTitles, ['Watermelon']);

      final row = (await db.activityDao.getActivityById('cf-1'))!;
      expect(row.githubSyncState, 'code_missing');
      verifyNever(
        () => mockGitClient.commitFilesAtomically(
          owner: any(named: 'owner'),
          repo: any(named: 'repo'),
          branch: any(named: 'branch'),
          commitMessage: any(named: 'commitMessage'),
          textFiles: any(named: 'textFiles'),
          binaryBase64Files: any(named: 'binaryBase64Files'),
          authorName: any(named: 'authorName'),
          authorEmail: any(named: 'authorEmail'),
          authorDate: any(named: 'authorDate'),
          operationId: any(named: 'operationId'),
        ),
      );
    });

    test('batches > 5 pending solutions in chunks of up to 20 per commit',
        () async {
      when(() => mockSecureStore.getGitHubToken())
          .thenAnswer((_) async => 'gho_valid_token');

      final commitMessages = <String>[];
      when(
        () => mockGitClient.commitFilesAtomically(
          owner: any(named: 'owner'),
          repo: any(named: 'repo'),
          branch: any(named: 'branch'),
          commitMessage: any(named: 'commitMessage'),
          textFiles: any(named: 'textFiles'),
          binaryBase64Files: any(named: 'binaryBase64Files'),
          authorName: any(named: 'authorName'),
          authorEmail: any(named: 'authorEmail'),
          authorDate: any(named: 'authorDate'),
          operationId: any(named: 'operationId'),
        ),
      ).thenAnswer((inv) async {
        commitMessages.add(inv.namedArguments[#commitMessage] as String);
        return const GitAtomicCommitResult(
          commitSha: 'batch_sha',
          commitUrl:
              'https://github.com/kamaleshio/code-orbit-solutions/commit/batch_sha',
        );
      });

      for (var i = 1; i <= 7; i++) {
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'lc-$i',
            title: 'Problem $i',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: DateTime(2026, 11, i),
            problemNumber: Value('$i'),
            slug: Value('problem-$i'),
            language: const Value('dart'),
            solutionCode: Value('void f$i() {}'),
            githubSyncState: const Value('pending_push'),
          ),
        );
      }

      final summary = await pipeline.pushAllPending();
      expect(summary.pushed, 7);
      expect(summary.failed, 0);
      expect(commitMessages, ['Sync: add 7 solutions from LeetCode']);
    });

    test('buildRootReadme sorts entries numerically by problem ID ascending',
        () {
      final readme = GitHubFileFormatter.buildRootReadme(
        solvedActivities: [
          ActivityEntry(
            id: 'a2',
            title: 'Happy Number',
            platform: 'LeetCode',
            topic: 'Math',
            difficulty: 'Easy',
            completionDate: DateTime(2026, 11, 17),
            problemNumber: '202',
            language: 'python3',
            problemUrl: 'https://leetcode.com/problems/happy-number/',
            createdAt: DateTime(2026, 11, 17),
            source: 'synced',
            githubSyncState: 'synced',
          ),
          ActivityEntry(
            id: 'a1',
            title: 'Same Tree',
            platform: 'LeetCode',
            topic: 'Tree',
            difficulty: 'Easy',
            completionDate: DateTime(2026, 11, 29),
            problemNumber: '100',
            language: 'python3',
            problemUrl: 'https://leetcode.com/problems/same-tree/',
            createdAt: DateTime(2026, 11, 29),
            source: 'synced',
            githubSyncState: 'synced',
          ),
        ],
      );
      final idx100 = readme.indexOf('| 100 | Same Tree');
      final idx202 = readme.indexOf('| 202 | Happy Number');
      expect(idx100, greaterThan(0));
      expect(idx202, greaterThan(idx100));
    });
  });
}
