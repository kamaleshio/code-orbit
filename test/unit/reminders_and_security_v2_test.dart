import 'dart:io';

import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/domain/webview_security_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Manifest Alarm & Notification Policy', () {
    test('AndroidManifest removes SCHEDULE_EXACT_ALARM and USE_EXACT_ALARM',
        () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, isNot(contains('SCHEDULE_EXACT_ALARM')));
      expect(manifest, isNot(contains('USE_EXACT_ALARM')));
    });
  });

  group('Phase 7-8 Security Hardening v2', () {
    test(
        'LogRecord.sanitize redacts x-csrftoken, Set-Cookie, and sensitive query parameters',
        () {
      const raw =
          'x-csrftoken: secret_csrf_abc123; Set-Cookie: session=xyz; GET https://example.com/cb?token=ghp_1234567890abcd';
      final sanitized = LogRecord.sanitize(raw);
      expect(sanitized, isNot(contains('secret_csrf_abc123')));
      expect(sanitized, isNot(contains('ghp_1234567890abcd')));
      expect(sanitized, contains('[REDACTED]'));
    });

    test('WebViewSecurityPolicy blocks lookalike LeetCode hosts', () {
      expect(
        WebViewSecurityPolicy.isTrustedLeetCodeUri(
          Uri.parse('https://leetcode.com/problems/two-sum/'),
        ),
        isTrue,
      );
      expect(
        WebViewSecurityPolicy.isTrustedLeetCodeUri(
          Uri.parse('https://notleetcode.com/problems/two-sum/'),
        ),
        isFalse,
      );
      expect(
        WebViewSecurityPolicy.isTrustedLeetCodeUri(
          Uri.parse('https://leetcode.com.evil.example/problems/two-sum/'),
        ),
        isFalse,
      );
    });

    test(
        'GitDataClient rejects traversal in repository owner/repo/ref arguments',
        () async {
      final client = GitDataClient(tokenProvider: () async => 'ghp_test_token');
      await expectLater(
        () => client.getRepository('../evil', 'repo'),
        throwsA(isA<GitDataException>()),
      );
      await expectLater(
        () => client.getRef('owner', 'repo', 'heads/../secrets'),
        throwsA(isA<GitDataException>()),
      );
    });

    test(
        'ExportService.generateCompleteUserDataJsonString never includes secrets',
        () {
      final jsonStr = ExportService.generateCompleteUserDataJsonString(
        displayName: 'Alex',
        weeklyGoal: 5,
        languageCode: 'en',
        activities: const [],
        accounts: const [],
        consents: const [],
        auditLogs: const [],
      );
      expect(jsonStr,
          contains('"storageModel": "local_only_sqlite_and_keystore"'));
      expect(jsonStr, isNot(contains('LEETCODE_SESSION')));
      expect(jsonStr, isNot(contains('github_pat_')));
    });
  });
}
