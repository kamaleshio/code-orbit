import 'package:codeorbit/core/database/app_database.dart';

/// Centralized canonical problem identity system across LeetCode, Codeforces,
/// GitHub repository imports, manual entries, and database migrations.
///
/// Separates canonical problem identity (`canonicalKey = "<platform>::<slug|id>"`)
/// from individual submission/practice attempts so duplicate rows cannot inflate
/// unique solved totals.
class CanonicalProblemIdentity {
  const CanonicalProblemIdentity._();

  static final RegExp _leadingNumberPrefixRe =
      RegExp(r'^\s*#?\d+\s*[.)\-:]\s+');
  static final RegExp _githubPaddedSlugRe =
      RegExp(r'^\d{1,6}-([a-z][a-z0-9-]*)$');
  static final RegExp _leetCodeProblemUrlRe = RegExp(
    r'leetcode\.(?:com|cn)/problems/([a-z0-9-]+)',
    caseSensitive: false,
  );
  static final RegExp _codeforcesUrlRe = RegExp(
    r'codeforces\.com/(?:contest|problemset/problem)/(\d+)/([A-Za-z]\d*)',
    caseSensitive: false,
  );
  static final RegExp _codeforcesIdRe = RegExp(r'^(\d+)[-_]?([A-Za-z]\d*)$');

  /// Lowercase canonical platform identifier (e.g. `'leetcode'`, `'codeforces'`).
  static String normalizePlatformId(String? raw) {
    final trimmed = (raw ?? '').trim().toLowerCase();
    if (trimmed.isEmpty) return 'manual';
    if (trimmed.contains('leetcode')) return 'leetcode';
    if (trimmed.contains('codeforces')) return 'codeforces';
    if (trimmed.contains('hackerrank')) return 'hackerrank';
    if (trimmed.contains('codechef')) return 'codechef';
    if (trimmed.contains('geeksforgeeks') || trimmed == 'gfg') {
      return 'geeksforgeeks';
    }
    return trimmed;
  }

  /// Consistent UI display casing for platform names so `'leetcode'` and
  /// `'LeetCode'` never split into distinct dashboard buckets.
  static String displayPlatformName(String? raw) {
    return switch (normalizePlatformId(raw)) {
      'leetcode' => 'LeetCode',
      'codeforces' => 'Codeforces',
      'hackerrank' => 'HackerRank',
      'codechef' => 'CodeChef',
      'geeksforgeeks' => 'GeeksforGeeks',
      'manual' => 'Manual',
      _ => (raw ?? '').trim().isNotEmpty ? raw!.trim() : 'Manual',
    };
  }

  /// Normalizes a raw title or slug into lowercase kebab-case without
  /// leading numeric problem prefixes like `"58. Length of Last Word"`.
  static String normalizeSlug(String value) {
    final stripped = value.replaceFirst(_leadingNumberPrefixRe, '').trim();
    final base = stripped.isNotEmpty ? stripped : value.trim();
    return base
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  /// Resolves the canonical slug or platform problem key from available fields.
  static String resolveSlug({
    required String platform,
    String? slug,
    String? url,
    String? title,
    String? externalId,
    String? problemNumber,
  }) {
    final normPlatform = normalizePlatformId(platform);

    if (normPlatform == 'codeforces') {
      for (final candidate in [externalId, slug, title]) {
        final raw = (candidate ?? '').trim();
        if (raw.isEmpty) continue;
        final m = _codeforcesIdRe.firstMatch(raw);
        if (m != null) {
          return '${m.group(1)}${m.group(2)!.toLowerCase()}';
        }
      }
      if (url != null) {
        final m = _codeforcesUrlRe.firstMatch(url);
        if (m != null) {
          return '${m.group(1)}${m.group(2)!.toLowerCase()}';
        }
      }
    }

    if (slug != null && slug.trim().isNotEmpty) {
      final rawSlug = slug.trim().toLowerCase();
      final paddedMatch = _githubPaddedSlugRe.firstMatch(rawSlug);
      if (paddedMatch != null) {
        return normalizeSlug(paddedMatch.group(1)!);
      }
      final normalized = normalizeSlug(rawSlug);
      if (normalized.isNotEmpty) return normalized;
    }

    if (url != null && url.trim().isNotEmpty) {
      final lcMatch = _leetCodeProblemUrlRe.firstMatch(url);
      if (lcMatch != null) {
        final fromUrl = normalizeSlug(lcMatch.group(1)!);
        if (fromUrl.isNotEmpty) return fromUrl;
      }
    }

    if (title != null && title.trim().isNotEmpty) {
      final fromTitle = normalizeSlug(title);
      if (fromTitle.isNotEmpty) return fromTitle;
    }

    if (problemNumber != null && problemNumber.trim().isNotEmpty) {
      return 'num-${problemNumber.trim().toLowerCase()}';
    }

    if (externalId != null && externalId.trim().isNotEmpty) {
      return normalizeSlug(externalId);
    }

    return '';
  }

  /// Computes a globally unique canonical problem key including platform.
  ///
  /// Priority:
  /// 1. `<platform>::<canonical_slug>` (LeetCode `titleSlug`, Codeforces `contestId+index`, or stripped title slug)
  /// 2. `<platform>::num::<problemNumber>` (when slug/title unavailable)
  /// 3. `<platform>::id::<fallbackId>` (last-resort deterministic key)
  static String computeKey({
    required String platform,
    String? slug,
    String? problemNumber,
    String? url,
    String? title,
    String? externalId,
    String? fallbackId,
  }) {
    final normPlatform = normalizePlatformId(platform);
    final resolvedSlug = resolveSlug(
      platform: normPlatform,
      slug: slug,
      url: url,
      title: title,
      externalId: externalId,
      problemNumber: problemNumber,
    );
    if (resolvedSlug.isNotEmpty) {
      return '$normPlatform::$resolvedSlug';
    }
    if (problemNumber != null && problemNumber.trim().isNotEmpty) {
      return '$normPlatform::num::${problemNumber.trim().toLowerCase()}';
    }
    final rawFallback = (fallbackId ?? externalId ?? '').trim().toLowerCase();
    return '$normPlatform::id::$rawFallback';
  }

  /// Computes canonical problem key for an existing [ActivityEntry].
  static String computeKeyForEntry(ActivityEntry entry) {
    final existing = entry.canonicalKey?.trim().toLowerCase();
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    return computeKey(
      platform: entry.platform,
      slug: entry.slug,
      problemNumber: entry.problemNumber,
      url: entry.problemUrl,
      title: entry.title,
      externalId: entry.externalId,
      fallbackId: entry.id,
    );
  }

  /// Computes canonical problem key from raw SQLite row map during migrations.
  static String computeKeyFromRow(Map<String, Object?> row) {
    final id = (row['id'] as String?) ?? '';
    final platform = (row['platform'] as String?) ?? 'manual';
    final slug = row['slug'] as String?;
    final problemNumber = row['problem_number'] as String?;
    final url =
        (row['problem_url'] as String?) ?? (row['problem_link'] as String?);
    final title = (row['title'] as String?) ?? (row['problem_name'] as String?);
    final externalId = row['external_id'] as String?;
    return computeKey(
      platform: platform,
      slug: slug,
      problemNumber: problemNumber,
      url: url,
      title: title,
      externalId: externalId,
      fallbackId: id,
    );
  }

  /// Computes the stable `platformProblemId` persisted in `problems` table.
  static String resolvePlatformProblemId({
    required String platform,
    String? problemNumber,
    String? slug,
    String? url,
    String? title,
    String? externalId,
    String? fallbackId,
  }) {
    final normPlatform = normalizePlatformId(platform);
    final resolvedSlug = resolveSlug(
      platform: normPlatform,
      slug: slug,
      url: url,
      title: title,
      externalId: externalId,
      problemNumber: problemNumber,
    );
    if (resolvedSlug.isNotEmpty) return resolvedSlug;
    final trimmedNum = problemNumber?.trim();
    if (trimmedNum != null && trimmedNum.isNotEmpty) return trimmedNum;
    final trimmedExt = externalId?.trim();
    if (trimmedExt != null && trimmedExt.isNotEmpty) return trimmedExt;
    return fallbackId ?? '';
  }
}
