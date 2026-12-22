import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';

/// Strategy for handling imported activity vs. existing database records.
enum DeduplicationAction {
  /// Exact submission already exists by unique `(platform, externalId)`. Skip idempotently.
  skipDuplicate,

  /// Matches an existing manual entry on the same platform and problem on the same local calendar day.
  mergeWithManual,

  /// Problem (`titleSlug` / canonical key) already exists on the same platform; update earliest/latest
  /// timestamps and metadata without creating a duplicate solve entry.
  updateSynced,

  /// Completely new problem record to insert.
  insertNew,
}

/// Evaluates incoming submissions against existing database records to prevent
/// duplicate problem counts, ghost entries, and timezone mismatches.
class ActivityDeduplicator {
  const ActivityDeduplicator();

  static String normalizeSlug(String value) {
    return CanonicalProblemIdentity.normalizeSlug(value);
  }

  /// Evaluates an incoming submission against existing records using:
  /// 1. Exact `(platform, externalId)` submission match (`skipDuplicate`).
  /// 2. Centralized canonical problem key match (`<platform>::<slug|id>`).
  /// 3. Normalized slug / stripped numeric-prefix title fallback.
  static ({
    DeduplicationAction action,
    ActivityEntry? matchedEntry,
  }) evaluate({
    required List<ActivityEntry> existingActivities,
    required String platform,
    required String externalId,
    required String? slug,
    required DateTime solvedAt,
    String? language,
    String? title,
    String? problemNumber,
    String? url,
  }) {
    final targetPlatform =
        CanonicalProblemIdentity.normalizePlatformId(platform);
    final incomingCanonicalKey = CanonicalProblemIdentity.computeKey(
      platform: targetPlatform,
      slug: slug,
      problemNumber: problemNumber,
      url: url,
      title: title,
      externalId: externalId,
    );
    final targetSlug = CanonicalProblemIdentity.resolveSlug(
      platform: targetPlatform,
      slug: slug,
      url: url,
      title: title,
      externalId: externalId,
      problemNumber: problemNumber,
    );
    final solvedLocal = solvedAt.toLocal();

    // 1. Check exact match by platform + externalId (Idempotent replay)
    final trimmedExtId = externalId.trim();
    if (trimmedExtId.isNotEmpty) {
      for (final entry in existingActivities) {
        if (CanonicalProblemIdentity.normalizePlatformId(entry.platform) ==
                targetPlatform &&
            entry.externalId != null &&
            entry.externalId!.trim() == trimmedExtId) {
          return (
            action: DeduplicationAction.skipDuplicate,
            matchedEntry: entry,
          );
        }
      }
    }

    // 2. Match by centralized canonical key, slug, or problemNumber on the same platform
    for (final entry in existingActivities) {
      if (CanonicalProblemIdentity.normalizePlatformId(entry.platform) !=
          targetPlatform) {
        continue;
      }

      final entryKey = CanonicalProblemIdentity.computeKeyForEntry(entry);
      final entrySlug = CanonicalProblemIdentity.resolveSlug(
        platform: targetPlatform,
        slug: entry.slug,
        url: entry.problemUrl,
        title: entry.title,
        externalId: entry.externalId,
        problemNumber: entry.problemNumber,
      );

      final matchesKey = entryKey == incomingCanonicalKey;
      final matchesSlug = targetSlug.isNotEmpty &&
          (entrySlug == targetSlug ||
              CanonicalProblemIdentity.normalizeSlug(entry.title) ==
                  targetSlug);
      final matchesProblemNum = problemNumber != null &&
          problemNumber.trim().isNotEmpty &&
          entry.problemNumber != null &&
          entry.problemNumber!.trim() == problemNumber.trim();

      if (!matchesKey && !matchesSlug && !matchesProblemNum) {
        continue;
      }

      final completionLocal = entry.completionDate.toLocal();
      final isSameLocalDate = completionLocal.year == solvedLocal.year &&
          completionLocal.month == solvedLocal.month &&
          completionLocal.day == solvedLocal.day;

      if (entry.source.toLowerCase() == 'manual' && isSameLocalDate) {
        return (
          action: DeduplicationAction.mergeWithManual,
          matchedEntry: entry,
        );
      }

      return (
        action: DeduplicationAction.updateSynced,
        matchedEntry: entry,
      );
    }

    // 3. Brand new canonical problem entry
    return (
      action: DeduplicationAction.insertNew,
      matchedEntry: null,
    );
  }
}
