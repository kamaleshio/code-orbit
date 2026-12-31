import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';

/// Truthful, database-derived summary of LeetCode synchronization state.
///
/// Reflects what is actually stored locally via official GitHub OAuth
/// repository sync, offline JSON/CSV export import, or manual solve logging.
class LeetCodeSyncSummary {
  const LeetCodeSyncSummary({
    required this.detectedTotal,
    required this.importedUniqueCount,
    required this.withSourceCodeCount,
    required this.needManualCodeCount,
    required this.failedCount,
    required this.missingCodeActivities,
    this.mode = 'none',
    this.practiceEventCount = 0,
  });

  factory LeetCodeSyncSummary.fromDatabaseRows({
    required List<ActivityEntry> activities,
    ConnectedAccountEntry? account,
    SyncStateEntry? syncState,
    int practiceEventCount = 0,
    int? failedCountOverride,
  }) {
    final leetCodeRows = activities
        .where((a) => a.platform.trim().toLowerCase() == 'leetcode')
        .toList();

    final seenProblemKeys = <String>{};
    final withCodeKeys = <String>{};
    final missingCode = <ActivityEntry>[];

    for (final row in leetCodeRows) {
      final stableKey = CanonicalProblemIdentity.computeKeyForEntry(row);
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
    final errCode = account?.lastErrorCode?.toUpperCase() ?? '';
    final hasError = (errCode.isNotEmpty &&
            errCode != 'PRIVATE_PROFILE' &&
            errCode != 'PARTIAL_SYNC' &&
            errCode != 'MANUAL_ONLY') ||
        (syncState?.status == 'error');

    return LeetCodeSyncSummary(
      detectedTotal: account?.platformTotalSolved,
      importedUniqueCount: seenProblemKeys.length,
      withSourceCodeCount: withCodeKeys.length,
      needManualCodeCount: uniqueMissingCount,
      failedCount: failedCountOverride ?? (hasError ? 1 : 0),
      missingCodeActivities: missingCode,
      mode: account?.mode.trim().toLowerCase() ?? 'none',
      practiceEventCount: practiceEventCount,
    );
  }

  final int? detectedTotal;
  final int importedUniqueCount;
  final int withSourceCodeCount;
  final int needManualCodeCount;
  final int failedCount;
  final List<ActivityEntry> missingCodeActivities;
  final String mode;
  final int practiceEventCount;

  bool get isGitHubSyncMode => mode == 'github_oauth' || mode == 'github';

  bool get isLocalExportMode => mode == 'local_export';

  bool get isManualMode => mode == 'manual_only';

  int get remainingUnfetchedCount {
    final detected = detectedTotal;
    if (detected == null || detected <= importedUniqueCount) return 0;
    return detected - importedUniqueCount;
  }

  double? get syncProgressFraction {
    final detected = detectedTotal;
    if (detected == null || detected <= 0) return null;
    return (importedUniqueCount / detected).clamp(0.0, 1.0);
  }

  /// Always states the exact observed state from local storage and sync metadata.
  String buildTruthfulStatusMessage() {
    final detected = detectedTotal;
    if (isGitHubSyncMode && detected != null && remainingUnfetchedCount > 0) {
      return '$importedUniqueCount of $detected unique solves synced via GitHub '
          '($withSourceCodeCount with code, $needManualCodeCount need source code).';
    }
    if (needManualCodeCount > 0) {
      return '$importedUniqueCount unique solves stored '
          '($withSourceCodeCount with code, $needManualCodeCount need source code).';
    }
    if (importedUniqueCount > 0) {
      return 'All $importedUniqueCount imported solves include source code.';
    }
    if (isGitHubSyncMode) {
      return 'Connected via GitHub OAuth. Sync your repository to import LeetCode solutions.';
    }
    if (isManualMode) {
      return 'Manual tracking active. Log solves directly or import a JSON/CSV export.';
    }
    return 'No LeetCode solves imported yet.';
  }
}
