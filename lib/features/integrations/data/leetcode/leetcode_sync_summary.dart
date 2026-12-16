import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/domain/deduplicator.dart';

/// Truthful, DB-derived summary of LeetCode synchronization state.
/// Distinguishes profile-detected solves from locally stored problems,
/// solves with source code, solves missing code, and failed imports.
class LeetCodeSyncSummary {
  const LeetCodeSyncSummary({
    required this.detectedTotal,
    required this.importedUniqueCount,
    required this.withSourceCodeCount,
    required this.needManualCodeCount,
    required this.failedCount,
    required this.missingCodeActivities,
    required this.isAuthenticatedMode,
    required this.publicCapDetected,
  });

  factory LeetCodeSyncSummary.fromDatabaseRows({
    required List<ActivityEntry> activities,
    ConnectedAccountEntry? account,
    SyncStateEntry? syncState,
    bool publicCapDetected = false,
  }) {
    final leetCodeRows = activities
        .where((a) => a.platform.trim().toLowerCase() == 'leetcode')
        .toList();

    final seenProblemKeys = <String>{};
    final withCodeKeys = <String>{};
    final missingCode = <ActivityEntry>[];

    for (final row in leetCodeRows) {
      final rawSlug = row.slug?.trim();
      final slug = (rawSlug != null && rawSlug.isNotEmpty)
          ? ActivityDeduplicator.normalizeSlug(rawSlug)
          : ActivityDeduplicator.normalizeSlug(row.title);
      final stableKey = slug.isNotEmpty ? slug : row.id;
      seenProblemKeys.add(stableKey);

      final hasCode =
          row.solutionCode != null && row.solutionCode!.trim().isNotEmpty;
      if (hasCode) {
        withCodeKeys.add(stableKey);
      } else {
        missingCode.add(row);
      }
    }

    missingCode.sort((a, b) => b.completionDate.compareTo(a.completionDate));

    final uniqueMissingCount = seenProblemKeys.difference(withCodeKeys).length;
    final hasError = (account?.lastErrorCode != null &&
            account!.lastErrorCode!.isNotEmpty &&
            account.lastErrorCode != 'PRIVATE_PROFILE') ||
        (syncState?.status == 'error');

    return LeetCodeSyncSummary(
      detectedTotal: account?.platformTotalSolved,
      importedUniqueCount: seenProblemKeys.length,
      withSourceCodeCount: withCodeKeys.length,
      needManualCodeCount: uniqueMissingCount,
      failedCount: hasError ? 1 : 0,
      missingCodeActivities: missingCode,
      isAuthenticatedMode: account?.mode == 'authenticated',
      publicCapDetected: publicCapDetected,
    );
  }

  final int? detectedTotal;
  final int importedUniqueCount;
  final int withSourceCodeCount;
  final int needManualCodeCount;
  final int failedCount;
  final List<ActivityEntry> missingCodeActivities;
  final bool isAuthenticatedMode;
  final bool publicCapDetected;

  int get remainingUnfetchedCount {
    final detected = detectedTotal;
    if (detected == null || detected <= importedUniqueCount) return 0;
    return detected - importedUniqueCount;
  }

  /// Always states the exact observed truth about API limits vs DB rows.
  String buildTruthfulStatusMessage() {
    final detected = detectedTotal;
    if (detected != null && remainingUnfetchedCount > 0) {
      return 'Public profile says $detected solved. '
          'Public API exposed $importedUniqueCount. '
          '$remainingUnfetchedCount need Tier 2 import.';
    }
    if (needManualCodeCount > 0) {
      return 'All $importedUniqueCount solves imported ($withSourceCodeCount with code, $needManualCodeCount need source code).';
    }
    if (importedUniqueCount > 0) {
      return 'All $importedUniqueCount imported solves have source code.';
    }
    return 'No LeetCode solves imported yet.';
  }
}
