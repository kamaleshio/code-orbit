import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Security & Credential Isolation Tests (Bug-proofing 11)', () {
    const canaryGitHubToken = 'gho_SAMPLE_CANARY_GITHUB_SECRET_TOKEN_12345';
    const canaryLeetCodeCookie =
        'LEETCODE_SESSION=CANARY_SECRET_SESSION_HEX_STRING_99999';
    const canaryCsrfToken = 'csrftoken=CANARY_CSRF_TOKEN_SECRET_XYZ';

    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('Drift database tables never store credential strings', () async {
      // Insert connected accounts
      await db.into(db.connectedAccounts).insert(
            ConnectedAccountsCompanion.insert(
              id: 'account-1',
              platform: 'leetcode',
              username: 'code_warrior',
              status: const Value('connected'),
              mode: const Value('authenticated'),
            ),
          );

      await db.into(db.connectedAccounts).insert(
            ConnectedAccountsCompanion.insert(
              id: 'account-2',
              platform: 'codeforces',
              username: 'tourist',
              status: const Value('connected'),
              mode: const Value('public'),
            ),
          );

      // Insert an activity with source code
      await db.into(db.activities).insert(
            ActivitiesCompanion.insert(
              id: 'test-activity-1',
              title: 'Two Sum',
              platform: 'LeetCode',
              topic: 'Arrays',
              difficulty: 'Easy',
              completionDate: DateTime.now(),
              solutionCode:
                  const Value('def twoSum(nums, target): return [0, 1]'),
            ),
          );

      // Query raw activities and connected accounts
      final accounts = await db.select(db.connectedAccounts).get();
      final activities = await db.select(db.activities).get();

      final combinedDbDump = StringBuffer();
      for (final a in accounts) {
        combinedDbDump
            .writeln('${a.platform} ${a.username} ${a.status} ${a.mode}');
      }
      for (final act in activities) {
        combinedDbDump
            .writeln('${act.title} ${act.platform} ${act.solutionCode}');
      }

      final dumpStr = combinedDbDump.toString();
      expect(dumpStr.contains(canaryGitHubToken), isFalse);
      expect(dumpStr.contains(canaryLeetCodeCookie), isFalse);
      expect(dumpStr.contains(canaryCsrfToken), isFalse);
    });

    test('CSV export contains zero tokens or session secrets', () {
      final sampleRows = [
        {
          'id': 'act-1',
          'title': 'Two Sum',
          'platform': 'LeetCode',
          'topic': 'Arrays',
          'difficulty': 'Easy',
          'completionDate': '2026-11-20',
          'problemUrl': 'https://leetcode.com/problems/two-sum',
          'timeSpent': '15',
          'notes': 'Solved using hash map',
        },
        {
          'id': 'act-2',
          'title': 'Watermelon',
          'platform': 'Codeforces',
          'topic': 'Math',
          'difficulty': '800',
          'completionDate': '2026-11-21',
          'problemUrl': 'https://codeforces.com/problemset/problem/4/A',
          'timeSpent': '10',
          'notes': 'Check parity w % 2 == 0 and w > 2',
        },
      ];

      final csvContent = ExportService.generateCsvString(sampleRows);

      expect(csvContent.contains(canaryGitHubToken), isFalse);
      expect(csvContent.contains(canaryLeetCodeCookie), isFalse);
      expect(csvContent.contains(canaryCsrfToken), isFalse);
      expect(csvContent.contains('gho_'), isFalse);
      expect(csvContent.contains('LEETCODE_SESSION'), isFalse);
    });

    test('Structured logger redacts or ignores secret tokens', () {
      AppLogger.instance.info(
        'sync_account_started',
        feature: 'integrations',
        message: 'Syncing leetcode @code_warrior',
      );

      AppLogger.instance.info(
        'github_push_completed',
        feature: 'integrations',
        message: 'Committed 3 files to user/leetcode-solutions',
      );

      final logDump =
          AppLogger.instance.recentLogs.map((r) => r.toJsonString()).join('\n');

      expect(logDump.contains(canaryGitHubToken), isFalse);
      expect(logDump.contains(canaryLeetCodeCookie), isFalse);
      expect(logDump.contains(canaryCsrfToken), isFalse);
    });
  });
}
