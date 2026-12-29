import 'dart:async';
import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/services/cloud_sync_service.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_file_formatter.dart';
import 'package:codeorbit/features/integrations/data/github/github_http_logger.dart';
import 'package:codeorbit/features/integrations/data/github/path_builder.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/data/secure_store/session_wipe_service.dart';
import 'package:codeorbit/features/integrations/domain/webview_security_policy.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/study_workspace/data/study_workspace_repository.dart';
import 'package:codeorbit/main.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockDio extends Mock implements Dio {}

class _MockSecureStore extends Mock implements SecureStore {}

class _MockGitHubAuthClient extends Mock implements GitHubAuthClient {}

void main() {
  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/'));
    registerFallbackValue(Options());
    registerFallbackValue(CancelToken());
  });

  group('F-09 & F-10: Android Release Signing & Backup Hardening', () {
    test('build.gradle enforces release signing and fails when missing', () {
      final gradle = File('android/app/build.gradle').readAsStringSync();
      expect(gradle, contains('signingConfigs {'));
      expect(gradle, contains('release {'));
      expect(gradle, contains('signingConfig signingConfigs.release'));
      expect(gradle, contains('signingConfig signingConfigs.debug'));
      expect(gradle, contains('CODEORBIT_KEYSTORE_PATH'));
      expect(gradle, contains('key.properties'));
      expect(gradle, contains('throw new GradleException'));
      expect(
        RegExp(r'buildTypes\s*\{[\s\S]*release\s*\{[\s\S]*signingConfig\s+signingConfigs\.debug')
            .hasMatch(gradle),
        isFalse,
      );

      final gitignore = File('.gitignore').readAsStringSync();
      expect(gitignore, contains('key.properties'));
      expect(gitignore, contains('*.keystore'));
      expect(gitignore, contains('*.jks'));
    });

    test(
        'AndroidManifest and data_extraction_rules.xml disable cloud/D2D backup',
        () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, contains('android:fullBackupContent="false"'));
      expect(
        manifest,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );

      final rulesFile =
          File('android/app/src/main/res/xml/data_extraction_rules.xml');
      expect(rulesFile.existsSync(), isTrue);
      final rules = rulesFile.readAsStringSync();
      expect(rules, contains('<cloud-backup>'));
      expect(rules, contains('<device-transfer>'));
      expect(rules, contains('<exclude domain="database" path="." />'));
      expect(rules, contains('<exclude domain="sharedpref" path="." />'));
    });
  });

  group('F-04: WebView Navigation Allowlist & JS Bridge Validation', () {
    test(
        'login WebView allows leetcode, required OAuth/captcha, blocks untrusted',
        () {
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://leetcode.com/accounts/login/'),
        ),
        isTrue,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://www.leetcode.com/problems/two-sum/'),
        ),
        isTrue,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://github.com/login/oauth/authorize'),
        ),
        isTrue,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://accounts.google.com/o/oauth2/v2/auth'),
        ),
        isTrue,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://challenges.cloudflare.com/turnstile'),
        ),
        isTrue,
      );

      // Unsafe / spoofed schemes & hosts
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('http://leetcode.com/accounts/login/'),
        ),
        isFalse,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('javascript:alert(1)'),
        ),
        isFalse,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('file:///etc/passwd'),
        ),
        isFalse,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('intent://scan/#Intent;end'),
        ),
        isFalse,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://leetcode.com.evil.example/login'),
        ),
        isFalse,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://evil.example/phish'),
        ),
        isFalse,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://leetcode.com:8443/'),
        ),
        isFalse,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://user:pass@leetcode.com/'),
        ),
        isFalse,
      );
    });

    test(
        'solve WebView strictly restricts navigation & authenticates JS bridge',
        () {
      expect(
        WebViewSecurityPolicy.isAllowedSolveNavigationUri(
          Uri.parse('https://leetcode.com/problems/two-sum/'),
        ),
        isTrue,
      );
      expect(
        WebViewSecurityPolicy.isAllowedSolveNavigationUri(
          Uri.parse('https://github.com/evil/repo'),
        ),
        isFalse,
      );
      expect(
        WebViewSecurityPolicy.isAllowedSolveNavigationUri(
          Uri.parse('https://attacker.com/'),
        ),
        isFalse,
      );

      final safeInitial = WebViewSecurityPolicy.resolveSafeProblemInitialUri(
        'https://evil.com/steal',
        'two-sum',
      );
      expect(safeInitial.toString(), 'https://leetcode.com/problems/two-sum/');

      final nonce = WebViewSecurityPolicy.generateBridgeNonce();
      // Reject off-origin bridge call
      expect(
        WebViewSecurityPolicy.validateSubmissionBridgePayload(
          currentPageUri: Uri.parse('https://evil.example/'),
          expectedNonce: nonce,
          rawArg: {
            'state': 'SUCCESS',
            'status_code': 10,
            '__coBridgeNonce': nonce,
          },
        ),
        isNull,
      );
      // Reject wrong nonce on trusted origin
      expect(
        WebViewSecurityPolicy.validateSubmissionBridgePayload(
          currentPageUri: Uri.parse('https://leetcode.com/problems/two-sum/'),
          expectedNonce: nonce,
          rawArg: {
            'state': 'SUCCESS',
            'status_code': 10,
            '__coBridgeNonce': 'forged',
          },
        ),
        isNull,
      );
      // Reject malformed submission_id
      expect(
        WebViewSecurityPolicy.validateSubmissionBridgePayload(
          currentPageUri: Uri.parse('https://leetcode.com/problems/two-sum/'),
          expectedNonce: nonce,
          rawArg: {
            'state': 'SUCCESS',
            'status_code': 10,
            'submission_id': '../../bad',
            '__coBridgeNonce': nonce,
          },
        ),
        isNull,
      );
      // Accept valid trusted call and strip internal nonce
      final valid = WebViewSecurityPolicy.validateSubmissionBridgePayload(
        currentPageUri: Uri.parse('https://leetcode.com/problems/two-sum/'),
        expectedNonce: nonce,
        rawArg: {
          'state': 'SUCCESS',
          'status_code': 10,
          'status_msg': 'Accepted',
          'submission_id': '123456',
          '__coBridgeNonce': nonce,
        },
      );
      expect(valid, isNotNull);
      expect(valid!.containsKey('__coBridgeNonce'), isFalse);
      expect(valid['status_code'], 10);
    });
  });

  group('F-01 & F-02: GitHub Sketch, syncFolder, and Tree Path Validation', () {
    late AppDatabase db;
    late StudyWorkspaceRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = StudyWorkspaceRepository(db: db);
    });

    tearDown(() async {
      await db.close();
    });

    test('StudyWorkspaceRepository validates sketch names and duplicates',
        () async {
      const slug = 'two-sum';

      // Legitimate .svg and Unicode filenames succeed
      final s1 = await repo.createSketch(
        problemSlug: slug,
        name: 'hash-map-flow.svg',
      );
      expect(s1.name, 'hash-map-flow.svg');

      final sUnicode = await repo.createSketch(
        problemSlug: slug,
        name: 'படம்-图解.svg',
      );
      expect(sUnicode.name, 'படம்-图解.svg');

      // Malicious / unsafe sketch names throw ArgumentError
      const unsafeNames = [
        '../README.md',
        '../../.github/workflows/test.yml',
        '/etc/passwd',
        r'C:\evil\sketch.svg',
        r'sub\sketch.svg',
        'sub/sketch.svg',
        '',
        '   ',
        '.hidden.svg',
        'README.md',
        'memo.txt',
        'Solution.md',
        'CON.svg',
        'bad\u0000name.svg',
        '%2e%2e/README.md',
      ];
      for (final bad in unsafeNames) {
        await expectLater(
          () => repo.createSketch(problemSlug: slug, name: bad),
          throwsArgumentError,
          reason: 'Expected createSketch to reject "$bad"',
        );
        await expectLater(
          () => repo.renameSketch(s1.id, bad),
          throwsArgumentError,
          reason: 'Expected renameSketch to reject "$bad"',
        );
      }

      // Duplicate filename (including case-insensitive) throws ArgumentError
      await expectLater(
        () => repo.createSketch(problemSlug: slug, name: 'HASH-MAP-FLOW.svg'),
        throwsArgumentError,
      );
      await expectLater(
        () => repo.renameSketch(sUnicode.id, 'hash-map-flow.svg'),
        throwsArgumentError,
      );
    });

    test('GitHubFileFormatter & GitDataClient block traversal and overwrites',
        () async {
      final now = DateTime(2026, 12, 15);
      final activity = ActivityEntry(
        id: 'act-1',
        title: 'Two Sum',
        platform: 'LeetCode',
        topic: 'Array',
        difficulty: 'Easy',
        completionDate: now,
        createdAt: now,
        source: 'synced',
        slug: 'two-sum',
        problemNumber: '1',
        language: 'Python3',
        solutionCode: 'class Solution: pass',
        githubSyncState: 'pending',
      );
      final settings = RepoSettingsEntry(
        id: 'default',
        repoOwner: 'octocat',
        repoName: 'solutions',
        defaultBranch: 'main',
        syncFolder: 'solutions',
        useDifficultyFolders: true,
        useLanguageFolders: false,
        useTimestampFilenames: false,
        commitMessageTemplate: '{platform} {number} {problem}',
        repeatSolvePolicy: 'update_all',
        syncReadme: true,
        syncNotesAndSketches: true,
        updatedAt: now,
      );

      for (final badSketch in [
        '../README.md',
        '../../.github/workflows/test.yml',
        'README.md',
        'memo.txt',
        '0001-two-sum.py',
        r'a\b.svg',
      ]) {
        expect(
          () => GitHubFileFormatter.formatProblem(
            activity: activity,
            settings: settings,
            sketchesByName: {badSketch: '<svg/>'},
          ),
          throwsArgumentError,
          reason: 'Expected formatProblem to reject "$badSketch"',
        );
      }

      // Mock GitDataClient refuses unsafe paths before touching Dio
      final mockDio = _MockDio();
      final gitClient = GitDataClient(
        dio: mockDio,
        circuitBreaker: CircuitBreaker(serviceName: 'test_path_guard'),
        tokenProvider: () async => 'mock-token',
      );

      for (final badTreePath in [
        '../README.md',
        '../../.github/workflows/test.yml',
        '.github/workflows/ci.yml',
        '.git/config',
        '/etc/passwd',
        r'solutions\Easy\two-sum.py',
      ]) {
        await expectLater(
          () => gitClient.createTree(
            'octocat',
            'solutions',
            [GitTreeEntry(path: badTreePath, sha: 'abc123')],
          ),
          throwsA(isA<GitDataException>()),
          reason: 'Expected createTree to reject "$badTreePath"',
        );
      }
      verifyNever(
        () => mockDio.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
          cancelToken: any(named: 'cancelToken'),
        ),
      );
    });

    test('GitHubPathBuilder rejects unsafe syncFolder values and accepts valid',
        () {
      expect(GitHubPathBuilder.normalizeSyncFolder('solutions'), 'solutions');
      expect(
        GitHubPathBuilder.normalizeSyncFolder('dsa/leetcode-2026'),
        'dsa/leetcode-2026',
      );
      expect(GitHubPathBuilder.normalizeSyncFolder('root'), '');

      for (final badFolder in [
        '..',
        '../escape',
        'solutions/../.github',
        '.github',
        '.github/workflows',
        '.git',
        '/solutions',
        'solutions/',
        r'solutions\easy',
        'solutions//nested',
        'CON',
        '%2e%2e/workflows',
      ]) {
        expect(
          () => GitHubPathBuilder.buildProblemDirectory(
            syncFolder: badFolder,
            rawNumber: '1',
            rawSlug: 'two-sum',
          ),
          throwsArgumentError,
          reason: 'Expected buildProblemDirectory to reject "$badFolder"',
        );
      }
    });
  });

  group('F-03: GitHub OAuth Device Flow Cancellation Race', () {
    test('does not issue HTTP poll if cancelled before polling', () async {
      final mockDio = _MockDio();
      when(() => mockDio.interceptors).thenReturn(Interceptors());
      final client = GitHubAuthClient(
        dio: mockDio,
        clientId: 'Iv_test_client',
        delayFn: (_) async {},
      );

      await expectLater(
        () => client.pollForAccessTokenWithScope(
          deviceCode: 'dev_123',
          isCancelled: () => true,
        ),
        throwsA(
          isA<GitHubAuthException>()
              .having((e) => e.errorCode, 'errorCode', 'CANCELLED'),
        ),
      );
      verifyNever(
        () => mockDio.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
          cancelToken: any(named: 'cancelToken'),
        ),
      );
    });

    test('rejects token returned by in-flight HTTP call cancelled mid-request',
        () async {
      final mockDio = _MockDio();
      when(() => mockDio.interceptors).thenReturn(Interceptors());
      final completer = Completer<Response<Map<String, dynamic>>>();
      var cancelled = false;

      when(() => mockDio.post<Map<String, dynamic>>(
            'https://github.com/login/oauth/access_token',
            data: any(named: 'data'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
          )).thenAnswer((_) => completer.future);

      final client = GitHubAuthClient(
        dio: mockDio,
        clientId: 'Iv_test_client',
        delayFn: (_) async {},
      );

      final future = client.pollForAccessTokenWithScope(
        deviceCode: 'dev_123',
        isCancelled: () => cancelled,
      );

      await Future<void>.delayed(const Duration(milliseconds: 10));
      cancelled = true;
      completer.complete(
        Response<Map<String, dynamic>>(
          data: {
            'access_token': 'mock_token_after_cancel',
            'scope': 'public_repo',
          },
          statusCode: 200,
          requestOptions: RequestOptions(path: '/login/oauth/access_token'),
        ),
      );

      await expectLater(
        future,
        throwsA(
          isA<GitHubAuthException>()
              .having((e) => e.errorCode, 'errorCode', 'CANCELLED'),
        ),
      );
    });

    test('controller never saves token if cancelled right before persistence',
        () async {
      final mockAuth = _MockGitHubAuthClient();
      final mockStore = _MockSecureStore();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      when(() => mockAuth.requestDeviceCode(
            clientId: any(named: 'clientId'),
            allowPrivateRepos: any(named: 'allowPrivateRepos'),
          )).thenAnswer(
        (_) async => const DeviceCodeResponse(
          deviceCode: 'dev_code',
          userCode: 'ABCD-EFGH',
          verificationUri: 'https://github.com/login/device',
          expiresIn: 900,
          interval: 1,
        ),
      );

      final pollCompleter = Completer<GitHubTokenResult>();
      when(() => mockAuth.pollForAccessTokenWithScope(
            deviceCode: any(named: 'deviceCode'),
            interval: any(named: 'interval'),
            expiresIn: any(named: 'expiresIn'),
            clientId: any(named: 'clientId'),
            isCancelled: any(named: 'isCancelled'),
            pollSignal: any(named: 'pollSignal'),
            cancelToken: any(named: 'cancelToken'),
            onStatus: any(named: 'onStatus'),
          )).thenAnswer((_) => pollCompleter.future);

      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          githubAuthClientProvider.overrideWithValue(mockAuth),
          secureStoreProvider.overrideWithValue(mockStore),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(githubDeviceFlowProvider.notifier);
      await notifier.startFlow();
      notifier.cancel();

      // Even if mock poll completes with a token after cancel(), never persist it.
      pollCompleter.complete(
        const GitHubTokenResult(
          accessToken: 'stale_token_value',
          scope: 'public_repo',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      verifyNever(() => mockStore.saveGitHubToken(any()));
      verifyNever(() => mockStore.saveGitHubScope(any()));
      expect(
        container.read(githubDeviceFlowProvider).status,
        DeviceFlowStatus.idle,
      );
    });
  });

  group('F-06: Credential & WebView Cleanup Error Reporting', () {
    test('reports partial and complete failures without swallowing or leaking',
        () async {
      AppLogger.instance.clearBuffer();
      final failingStore = _MockSecureStore();
      const canarySecret = 'sentinel_secret_value_do_not_log';
      when(failingStore.deleteAllCredentials)
          .thenThrow(Exception('Keystore failure: $canarySecret'));

      final service = SessionWipeService(
        secureStore: failingStore,
        deleteCookiesOverride: () async =>
            throw StateError('Cookie clear failure'),
        deleteStorageOverride: () async {},
      );

      final result = await service.wipeAllSessionsAndCredentials();
      expect(result.isCompleteSuccess, isFalse);
      expect(result.secureStoreCleared, isFalse);
      expect(result.webViewCookiesCleared, isFalse);
      expect(result.webViewStorageCleared, isTrue);
      expect(
          result.failedSteps, containsAll(['secure_store', 'webview_cookies']));

      final logs =
          AppLogger.instance.recentLogs.map((e) => e.toJsonString()).join('\n');
      expect(logs, isNot(contains(canarySecret)));
    });
  });

  group('F-05, F-07, F-11, F-12, F-13, F-14: Low & Hardening Regressions', () {
    test('F-05: LeetCodePublicClient validates exact hostnames, schemes, ports',
        () {
      expect(
        LeetCodePublicClient.extractSlugFromInput(
          'https://leetcode.com/problems/two-sum/',
        ),
        'two-sum',
      );
      expect(
        LeetCodePublicClient.extractSlugFromInput(
          'https://www.leetcode.com/problems/two-sum/description/',
        ),
        'two-sum',
      );
      expect(
        LeetCodePublicClient.extractSlugFromInput(
          'https://leetcode.com.evil.example/problems/two-sum/',
        ),
        isNull,
      );
      expect(
        LeetCodePublicClient.extractSlugFromInput(
          'https://fakeleetcode.com/problems/two-sum/',
        ),
        isNull,
      );
      expect(
        LeetCodePublicClient.extractSlugFromInput(
          'ftp://leetcode.com/problems/two-sum/',
        ),
        isNull,
      );
      expect(
        LeetCodePublicClient.extractSlugFromInput(
          'https://leetcode.com:8443/problems/two-sum/',
        ),
        isNull,
      );
      expect(LeetCodePublicClient.extractSlugFromInput('two-sum'), 'two-sum');
    });

    test('F-07 & F-11: Redacts query params, emails in logs, uses SecureStore',
        () async {
      final cleanedUri = GitHubRedactingLogInterceptor.redactUri(
        Uri.parse(
            'https://api.github.com/user/repos?access_token=abc&page=1#frag'),
      );
      expect(cleanedUri, 'https://api.github.com/user/repos');
      expect(cleanedUri, isNot(contains('access_token')));

      expect(
        LogRecord.sanitize('Signed in as developer@example.com on CodeOrbit'),
        'Signed in as [REDACTED] on CodeOrbit',
      );

      SharedPreferences.setMockInitialValues({});
      AppLogger.instance.clearBuffer();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final undoService = UndoService(db);
      final mockStore = _MockSecureStore();
      when(() => mockStore.saveCloudSyncIdentity(
            email: any(named: 'email'),
            accountId: any(named: 'accountId'),
          )).thenAnswer((_) async {});
      when(mockStore.deleteCloudSyncIdentity).thenAnswer((_) async {});

      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          undoServiceProvider.overrideWithValue(undoService),
          cloudSyncProvider.overrideWith(
            (ref) => CloudSyncNotifier(db, ref, secureStore: mockStore),
          ),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(cloudSyncProvider.notifier)
          .signInOrCreate('privacy@codeorbit.app');
      expect(ok, isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('cloud_sync_email'), isFalse);
      expect(prefs.containsKey('cloud_sync_account_id'), isFalse);

      verify(
        () => mockStore.saveCloudSyncIdentity(
          email: 'privacy@codeorbit.app',
          accountId: any(named: 'accountId'),
        ),
      ).called(1);

      final logDump =
          AppLogger.instance.recentLogs.map((r) => r.toJsonString()).join('\n');
      expect(logDump, isNot(contains('privacy@codeorbit.app')));
    });

    test('F-12: ExportService neutralizes CSV formula injection triggers', () {
      final csv = ExportService.generateCsvString([
        {
          'id': '1',
          'title': '=CMD("calc")',
          'platform': '+1+2',
          'topic': '-1+1',
          'difficulty': '@SUM(A1:A2)',
          'completionDate': '2026-12-15',
          'problemUrl': 'https://leetcode.com/problems/two-sum/',
          'timeSpent': '10',
          'notes': '  =HYPERLINK("https://evil.example","click")',
        },
        {
          'id': '2',
          'title': 'Normal Title',
          'platform': 'LeetCode',
          'topic': 'Array',
          'difficulty': 'Easy',
          'completionDate': '2026-12-15',
          'problemUrl': '',
          'timeSpent': '5',
          'notes': 'Two pointers approach',
        },
      ]);

      expect(csv, contains("\"'=CMD(\"\"calc\"\")\""));
      expect(csv, contains("'+1+2"));
      expect(csv, contains("'-1+1"));
      expect(csv, contains("'@SUM(A1:A2)"));
      expect(
          csv,
          contains(
              "\"'  =HYPERLINK(\"\"https://evil.example\"\",\"\"click\"\")\""));
      expect(csv, contains('Normal Title,LeetCode,Array,Easy'));
    });

    test('F-13 & F-14: CI workflows & Docker Nginx security posture checks',
        () {
      final ci = File('.github/workflows/ci.yml')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      final release = File('.github/workflows/release.yml')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      final releaseApk = File('.github/workflows/release-apk.yml')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');

      expect(ci, contains('permissions:\n  contents: read'));

      expect(release, contains('permissions:\n  contents: read'));
      expect(release, contains('workflow_dispatch:'));
      expect(release, contains('OVERRIDE_REASON:'));
      expect(
        release,
        isNot(
            contains(r'--reason="${{ github.event.inputs.override_reason }}"')),
      );
      expect(release, isNot(contains("tags:\n      - 'v*'")));

      expect(releaseApk, contains('permissions:\n  contents: read'));
      expect(releaseApk, contains("tags:\n      - 'v*'"));
      expect(releaseApk, contains("flutter-version: '3.27.3'"));
      expect(releaseApk, contains('apksigner'));
      expect(releaseApk, contains('aapt2'));
      expect(
          releaseApk, contains(r'rm -f "${RUNNER_TEMP}/release-keystore.jks"'));
      expect(
        releaseApk,
        contains(
          "if: github.event_name == 'push' && startsWith(github.ref, 'refs/tags/v')",
        ),
      );

      final compose = File('docker-compose.yml')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(compose, contains('127.0.0.1:8080:80'));
      expect(compose, contains('no-new-privileges:true'));

      final nginx =
          File('docker/nginx.conf').readAsStringSync().replaceAll('\r\n', '\n');
      expect(nginx, contains('server_tokens off;'));
      expect(nginx, contains('X-Content-Type-Options'));
      expect(nginx, contains('X-Frame-Options'));
    });

    test(
        'MobSF remediation: Android network security, v3/v4 signing, WebView & DAO hardening',
        () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(manifest, contains('android:usesCleartextTraffic="false"'));
      expect(
        manifest,
        contains(
            'android:networkSecurityConfig="@xml/network_security_config"'),
      );
      expect(manifest, contains('android:allowBackup="false"'));
      expect(
        manifest,
        contains('androidx.work.impl.diagnostics.DiagnosticsReceiver'),
      );
      expect(manifest, contains('tools:node="remove"'));

      final nsc =
          File('android/app/src/main/res/xml/network_security_config.xml')
              .readAsStringSync()
              .replaceAll('\r\n', '\n');
      expect(nsc, contains('<base-config cleartextTrafficPermitted="false">'));

      final buildGradle = File('android/app/build.gradle')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(buildGradle, contains('minSdk 29'));
      expect(buildGradle, contains('enableV1Signing false'));
      expect(buildGradle, contains('enableV2Signing true'));
      expect(buildGradle, contains('enableV3Signing true'));
      expect(buildGradle, contains('enableV4Signing true'));

      final secureStore =
          File('lib/features/integrations/data/secure_store/secure_store.dart')
              .readAsStringSync()
              .replaceAll('\r\n', '\n');
      expect(secureStore, contains('encryptedSharedPreferences: true'));
      expect(secureStore, contains('RSA_ECB_OAEPwithSHA_256andMGF1Padding'));
      expect(secureStore, contains('AES_GCM_NoPadding'));
      expect(secureStore, contains('SecureCipherBridge'));

      final loginWv = File(
              'lib/features/integrations/presentation/leetcode_login_webview.dart')
          .readAsStringSync();
      final solveWv = File(
              'lib/features/integrations/presentation/solve_on_leetcode_screen.dart')
          .readAsStringSync();
      for (final wv in [loginWv, solveWv]) {
        expect(wv, contains('MIXED_CONTENT_NEVER_ALLOW'));
        expect(wv, contains('safeBrowsingEnabled: true'));
        expect(wv, contains('isInspectable: kDebugMode'));
      }

      final activityDao =
          File('lib/core/database/daos/activity_dao.dart').readAsStringSync();
      expect(activityDao, contains('LIMIT ?;'));
      expect(activityDao, contains('Variable.withInt(safeLimit)'));
    });
  });
}
