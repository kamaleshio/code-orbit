import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/leetcode_sync_status_card.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_sync_summary.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'LeetCodeSyncStatusCard renders all 9 explicit states cleanly at 320dp @ 1.3x without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final now = DateTime(2026, 12, 20, 14, 30);
      ConnectedAccountEntry makeAcct(
        String status, {
        String? errCode,
        String? errMsg,
        DateTime? lastSync,
      }) =>
          ConnectedAccountEntry(
            id: 'leetcode',
            platform: 'leetcode',
            username: 'kamaleshio',
            mode: 'github_oauth',
            status: status,
            lastErrorCode: errCode,
            lastErrorMessage: errMsg,
            lastSyncAt: lastSync,
            importedCount: 20,
            platformTotalSolved: 46,
            lastSyncAddedCount: 2,
            createdAt: now,
            updatedAt: now,
          );

      final scenarios = <({
        String expectedLabel,
        ConnectedAccountEntry? account,
        BackgroundImportState bgImport,
      })>[
        (
          expectedLabel: 'Not connected',
          account: null,
          bgImport: const BackgroundImportState(),
        ),
        (
          expectedLabel: 'Authentication pending',
          account: makeAcct('authenticating'),
          bgImport: const BackgroundImportState(),
        ),
        (
          expectedLabel: 'Account connected',
          account: makeAcct('connected'),
          bgImport: const BackgroundImportState(),
        ),
        (
          expectedLabel: 'Initial synchronization running',
          account: makeAcct('syncing'),
          bgImport: const BackgroundImportState(
            isRunning: true,
            processed: 12,
            total: 46,
            message: 'Importing problems...',
          ),
        ),
        (
          expectedLabel: 'Synchronization completed',
          account: ConnectedAccountEntry(
            id: 'leetcode',
            platform: 'leetcode',
            username: 'kamaleshio',
            mode: 'github_oauth',
            status: 'synced',
            lastSyncAt: now,
            importedCount: 46,
            platformTotalSolved: 46,
            lastSyncAddedCount: 0,
            createdAt: now,
            updatedAt: now,
          ),
          bgImport: const BackgroundImportState(),
        ),
        (
          expectedLabel: 'Partially synchronized',
          account: makeAcct(
            'partial_sync',
            errCode: 'PARTIAL_SYNC',
            errMsg: 'Partial import saved',
          ),
          bgImport: const BackgroundImportState(),
        ),
        (
          expectedLabel: 'Authentication expired',
          account: makeAcct('session_expired', errCode: 'SESSION_EXPIRED'),
          bgImport: const BackgroundImportState(),
        ),
        (
          expectedLabel: 'Network error',
          account: makeAcct(
            'network_error',
            errCode: 'NETWORK_ERROR',
            errMsg: 'No internet',
          ),
          bgImport: const BackgroundImportState(),
        ),
        (
          expectedLabel: 'Synchronization failed',
          account: makeAcct(
            'sync_failed',
            errCode: 'SYNC_FAILED',
            errMsg: 'Sync interrupted',
          ),
          bgImport: const BackgroundImportState(),
        ),
      ];

      for (final s in scenarios) {
        final summary = s.expectedLabel == 'Synchronization completed'
            ? const LeetCodeSyncSummary(
                detectedTotal: 46,
                importedUniqueCount: 46,
                withSourceCodeCount: 46,
                needManualCodeCount: 0,
                failedCount: 0,
                missingCodeActivities: [],
                mode: 'github_oauth',
              )
            : LeetCodeSyncSummary.fromDatabaseRows(
                activities: const [],
                account: s.account,
              );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
              child: Scaffold(
                body: SingleChildScrollView(
                  child: LeetCodeSyncStatusCard(
                    account: s.account,
                    summary: summary,
                    bgImport: s.bgImport,
                    repoLabel: 'kamaleshio/lc',
                    onSyncNow: () {},
                    onReconnect: () {},
                    onCancelSync: () {},
                    onImportFile: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          find.text('LeetCode Sync • ${s.expectedLabel}'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
}
