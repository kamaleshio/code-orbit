import 'package:codeorbit/core/database/app_database.dart';

/// Strategy for handling imported activity vs. existing database records.
enum DeduplicationAction {
  /// Exact submission already exists by unique `(platform, externalId)`. Skip idempotently.
  skipDuplicate,

  /// Matches an existing manual entry on the same platform and problem on the same local calendar day.
  mergeWithManual,

  /// Problem (`titleSlug`) already exists on the same platform; update earliest/latest timestamps
  /// and metadata without creating a duplicate solve entry.
  updateSynced,

  /// Completely new problem record to insert.
  insertNew,
}

/// Evaluates incoming submissions against existing database records to prevent
/// duplicate problem counts, ghost entries, and timezone mismatches.
class ActivityDeduplicator {
  const ActivityDeduplicator();

  static String normalizeSlug(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  /// Evaluates an incoming submission against existing records.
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
  }) {
    final targetPlatform = platform.trim().toLowerCase();
    final targetSlug = slug != null && slug.trim().isNotEmpty
        ? slug.trim().toLowerCase()
        : null;
    final solvedLocal = solvedAt.toLocal();

    // 1. Check exact match by platform + externalId (Idempotent replay)
    for (final entry in existingActivities) {
      if (entry.platform.trim().toLowerCase() == targetPlatform &&
          entry.externalId != null &&
          entry.externalId == externalId) {
        return (
          action: DeduplicationAction.skipDuplicate,
          matchedEntry: entry,
        );
      }
    }

    // 2. Deduplicate by problem (titleSlug) across the same platform
    if (targetSlug != null) {
      for (final entry in existingActivities) {
        if (entry.platform.trim().toLowerCase() != targetPlatform) {
          continue;
        }

        final existingSlug = entry.slug?.trim().toLowerCase();
        final matchesSlug =
            (existingSlug != null && existingSlug == targetSlug) ||
                normalizeSlug(entry.title) == targetSlug;

        if (!matchesSlug) {
          continue;
        }

        final completionLocal = entry.completionDate.toLocal();
        final isSameLocalDate = completionLocal.year == solvedLocal.year &&
            completionLocal.month == solvedLocal.month &&
            completionLocal.day == solvedLocal.day;

        if (entry.source == 'manual' && isSameLocalDate) {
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
    }

    // 3. Brand new problem entry
    return (
      action: DeduplicationAction.insertNew,
      matchedEntry: null,
    );
  }
}
