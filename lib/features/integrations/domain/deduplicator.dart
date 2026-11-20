import 'package:codeorbit/core/database/app_database.dart';

/// Strategy for handling imported activity vs. existing database records.
enum DeduplicationAction {
  /// Submission already exists by unique (platform, externalId). Skip idempotently.
  skipDuplicate,

  /// Matches an existing manual entry on the same platform and problem on the same calendar day.
  /// Merges remote metadata into the existing record without creating a duplicate.
  mergeWithManual,

  /// Completely new record to insert.
  insertNew,
}

/// Evaluates incoming submissions against existing database records to prevent
/// double-counting, ghost entries, and conflicting duplicates.
/// Fulfills Bug-proofing Requirement 1 (Idempotency) and Requirement 8 (Merge logic).
class ActivityDeduplicator {
  const ActivityDeduplicator();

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
  }) {
    // 1. Check exact match by platform + externalId (Idempotent replay)
    for (final entry in existingActivities) {
      if (entry.platform.toLowerCase() == platform.toLowerCase() &&
          entry.externalId == externalId) {
        return (
          action: DeduplicationAction.skipDuplicate,
          matchedEntry: entry,
        );
      }
    }

    // 2. Check collision with manual entries (same platform, same slug, same calendar date)
    if (slug != null && slug.isNotEmpty) {
      for (final entry in existingActivities) {
        if (entry.source == 'manual' &&
            entry.platform.toLowerCase() == platform.toLowerCase()) {
          final isSameDate = entry.completionDate.year == solvedAt.year &&
              entry.completionDate.month == solvedAt.month &&
              entry.completionDate.day == solvedAt.day;

          final matchesSlug = entry.slug != null &&
                  entry.slug!.toLowerCase() == slug.toLowerCase() ||
              entry.title.toLowerCase().replaceAll(' ', '-') ==
                  slug.toLowerCase();

          if (isSameDate && matchesSlug) {
            return (
              action: DeduplicationAction.mergeWithManual,
              matchedEntry: entry,
            );
          }
        }
      }
    }

    // 3. Brand new entry
    return (
      action: DeduplicationAction.insertNew,
      matchedEntry: null,
    );
  }
}
