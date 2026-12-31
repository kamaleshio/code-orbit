import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/data/secure_store/session_wipe_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStore extends Mock implements SecureStore {}

void main() {
  setUp(AppLogger.instance.clearBuffer);

  group('Security & Privacy Guards', () {
    test(
        'AppLogger redacts GitHub tokens and LeetCode cookies in memory and JSON',
        () {
      AppLogger.instance.info(
        'auth_debug',
        feature: 'sync',
        message: 'Authorization: Bearer gho_secretTokenValue1234567890',
      );
      AppLogger.instance.error(
        'leetcode_header',
        feature: 'sync',
        message:
            'Cookie LEETCODE_SESSION=eyJhbGciOiJIUzI1NiJ9; csrftoken=csrfSecret123456; token=ghp_abc123456789xyz',
      );

      AppLogger.instance.warning(
        'sms_debug',
        feature: 'reminders',
        message: 'Failed dispatch to +15551234567',
      );

      final logs = AppLogger.instance.recentLogs;
      expect(logs.length, 3);

      for (final record in logs) {
        final msg = record.message ?? '';
        final jsonStr = record.toJsonString();
        expect(msg, isNot(contains('gho_secretTokenValue1234567890')));
        expect(msg, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
        expect(msg, isNot(contains('csrfSecret123456')));
        expect(msg, isNot(contains('ghp_abc123456789xyz')));
        expect(msg, isNot(contains('+15551234567')));
        expect(msg, contains('[REDACTED]'));
        expect(jsonStr, isNot(contains('gho_secretTokenValue1234567890')));
        expect(jsonStr, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
        expect(jsonStr, isNot(contains('+15551234567')));
      }
    });

    test('ExportService JSON and CSV never include tokens or cookies', () {
      final now = DateTime(2026, 11, 20);
      final activity = ActivityEntry(
        id: 'act-sec-1',
        title: 'Two Sum',
        platform: 'LeetCode',
        topic: 'Array',
        difficulty: 'Easy',
        completionDate: now,
        createdAt: now,
        source: 'synced',
        slug: 'two-sum',
        githubSyncState: 'synced',
        solutionCode: 'class Solution: pass',
      );

      final jsonOutput = ExportService.generateJsonString([activity]);
      final csvOutput = ExportService.generateCsvString([
        {
          'id': activity.id,
          'title': activity.title,
          'platform': activity.platform,
          'topic': activity.topic,
          'difficulty': activity.difficulty,
          'completionDate': '2026-11-20',
          'problemUrl': '',
          'timeSpent': '',
          'notes': '',
        },
      ]);

      expect(jsonOutput, contains('Two Sum'));
      expect(jsonOutput, isNot(contains('LEETCODE_SESSION')));
      expect(jsonOutput, isNot(contains('auth_github_token')));
      expect(csvOutput, contains('Two Sum'));
      expect(csvOutput, isNot(contains('LEETCODE_SESSION')));
      expect(csvOutput, isNot(contains('auth_github_token')));
    });

    test(
        'SessionWipeService deletes secure credentials and clears WebView data',
        () async {
      final mockStore = _MockSecureStore();
      when(mockStore.scrubLegacyLeetCodeSession).thenAnswer((_) async {});
      when(mockStore.deleteAllCredentials).thenAnswer((_) async {});
      var webViewCleared = false;

      final wiper = SessionWipeService(
        secureStore: mockStore,
        clearWebViewOverride: () async {
          webViewCleared = true;
        },
      );

      await wiper.wipeAllSessionsAndCredentials();

      verify(mockStore.deleteAllCredentials).called(1);
      expect(webViewCleared, isTrue);
    });
  });
}
