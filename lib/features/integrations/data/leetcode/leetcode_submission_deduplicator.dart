import 'package:codeorbit/features/integrations/domain/platform_provider.dart';

/// Pure deterministic deduplication helpers for LeetCode accepted submissions.
class LeetCodeSubmissionDeduplicator {
  const LeetCodeSubmissionDeduplicator._();

  /// Keeps the latest Accepted submission per `(problemSlug, language)` pair,
  /// ordered chronologically (earliest-first) while tracking earliest accepted
  /// dates per `problemSlug`.
  static ({
    List<PlatformSubmission> latestPerProblemAndLang,
    Map<String, DateTime> earliestSolvedAtBySlug,
  }) deduplicateByProblemAndLanguage(List<PlatformSubmission> submissions) {
    final bySlugAndLang = <String, PlatformSubmission>{};
    final earliestBySlug = <String, DateTime>{};

    for (final sub in submissions) {
      final slug = sub.problemSlug.trim().toLowerCase();
      if (slug.isEmpty) continue;
      final langKey = (sub.language ?? 'unknown').trim().toLowerCase();
      final compositeKey = '$slug::$langKey';

      if (sub.solvedAt.millisecondsSinceEpoch > 86400000) {
        final prevEarliest = earliestBySlug[slug];
        if (prevEarliest == null || sub.solvedAt.isBefore(prevEarliest)) {
          earliestBySlug[slug] = sub.solvedAt;
        }
      }

      final existing = bySlugAndLang[compositeKey];
      if (existing == null || sub.solvedAt.isAfter(existing.solvedAt)) {
        bySlugAndLang[compositeKey] = sub;
      }
    }

    final list = bySlugAndLang.values.toList()
      ..sort((a, b) => a.solvedAt.compareTo(b.solvedAt));
    return (
      latestPerProblemAndLang: list,
      earliestSolvedAtBySlug: earliestBySlug,
    );
  }
}
