import 'dart:convert';
import 'dart:math' as math;

import 'package:codeorbit/core/database/app_database.dart';

/// Editable recommendation preferences persisted in `user_preferences`.
class RecommendationPreferences {
  const RecommendationPreferences({
    this.preferredDifficulty = 'Any',
    this.preferredTopics = const [],
    this.skillLevel = 'auto',
    this.goal = 'interview',
    this.platform = 'All',
    this.allowRevision = false,
  });

  factory RecommendationPreferences.fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return const RecommendationPreferences();
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final rawTopics = map['preferredTopics'] as List<dynamic>? ?? const [];
      return RecommendationPreferences(
        preferredDifficulty:
            (map['preferredDifficulty'] as String? ?? 'Any').trim(),
        preferredTopics: [
          for (final t in rawTopics)
            if (t is String && t.trim().isNotEmpty) t.trim(),
        ],
        skillLevel: (map['skillLevel'] as String? ?? 'auto').trim(),
        goal: (map['goal'] as String? ?? 'interview').trim(),
        platform: (map['platform'] as String? ?? 'All').trim(),
        allowRevision: map['allowRevision'] as bool? ?? false,
      );
    } catch (_) {
      return const RecommendationPreferences();
    }
  }

  final String preferredDifficulty; // Any | Easy | Medium | Hard
  final List<String> preferredTopics;
  final String skillLevel; // auto | beginner | intermediate | advanced
  final String goal; // consistency | interview | speed
  final String platform; // All | LeetCode
  final bool allowRevision;

  RecommendationPreferences copyWith({
    String? preferredDifficulty,
    List<String>? preferredTopics,
    String? skillLevel,
    String? goal,
    String? platform,
    bool? allowRevision,
  }) {
    return RecommendationPreferences(
      preferredDifficulty: preferredDifficulty ?? this.preferredDifficulty,
      preferredTopics: preferredTopics ?? this.preferredTopics,
      skillLevel: skillLevel ?? this.skillLevel,
      goal: goal ?? this.goal,
      platform: platform ?? this.platform,
      allowRevision: allowRevision ?? this.allowRevision,
    );
  }

  String toJsonString() => jsonEncode({
        'preferredDifficulty': preferredDifficulty,
        'preferredTopics': preferredTopics,
        'skillLevel': skillLevel,
        'goal': goal,
        'platform': platform,
        'allowRevision': allowRevision,
      });
}

/// Transparent factor-by-factor breakdown for the selected recommendation.
class RecommendationScoreBreakdown {
  const RecommendationScoreBreakdown({
    required this.unsolved,
    required this.weakTopicMatch,
    required this.difficultyFit,
    required this.preferredTopic,
    required this.progression,
    required this.variety,
    required this.unseen,
    required this.penalty,
    required this.totalScore,
    required this.reason,
  });

  final double unsolved;
  final double weakTopicMatch;
  final double difficultyFit;
  final double preferredTopic;
  final double progression;
  final double variety;
  final double unseen;
  final double penalty;
  final double totalScore;
  final String reason;
}

class DailyRecommendationPick {
  const DailyRecommendationPick({
    required this.item,
    required this.topics,
    required this.breakdown,
    required this.dateKey,
    required this.alreadySolved,
  });

  final ProblemCatalogEntry item;
  final List<String> topics;
  final RecommendationScoreBreakdown breakdown;
  final String dateKey;
  final bool alreadySolved;
}

/// Deterministic daily recommendation engine using cached real problem metadata
/// and user solve/recommendation history from SQLite.
///
/// Scoring formula:
/// `score = w1*unsolved + w2*weakTopicMatch + w3*difficultyFit`
/// `      + w4*preferredTopic + w5*progression + w6*variety + w7*unseen`
/// `      - penalty(recentlyRecommended/skipped)` + tiny date-seeded tiebreak
class DailyRecommendationEngine {
  const DailyRecommendationEngine();

  static const double wUnsolved = 3.0;
  static const double wWeakTopicMatch = 2.5;
  static const double wDifficultyFit = 2.0;
  static const double wPreferredTopic = 2.0;
  static const double wProgression = 1.5;
  static const double wVariety = 1.2;
  static const double wUnseen = 1.0;

  static String formatDateKey(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static List<String> decodeTopics(String topicsJson) {
    try {
      final raw = jsonDecode(topicsJson) as List<dynamic>;
      return [
        for (final t in raw)
          if (t is String && t.trim().isNotEmpty) t.trim(),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Evaluates and picks today's deterministic recommendation.
  /// Returns `null` if [catalog] has no eligible problems matching filters.
  DailyRecommendationPick? pickDaily({
    required List<ProblemCatalogEntry> catalog,
    required List<ActivityEntry> solveHistory,
    required List<RecommendationHistoryEntry> recommendationHistory,
    required RecommendationPreferences prefs,
    DateTime? now,
    Set<String> extraExcludeSlugs = const {},
  }) {
    final clock = (now ?? DateTime.now()).toLocal();
    final dateKey = formatDateKey(clock);

    final platformFilter = prefs.platform.toLowerCase();
    final eligibleCatalog = catalog.where((c) {
      if (extraExcludeSlugs.contains(c.slug)) return false;
      if (platformFilter != 'all' &&
          c.platform.toLowerCase() != platformFilter) {
        return false;
      }
      return true;
    }).toList();
    if (eligibleCatalog.isEmpty) return null;

    // Build solved slug lookup and topic solve stats strictly from real history.
    final solvedSlugs = <String>{};
    final topicCount = <String, int>{};
    final topicLastSolved = <String, DateTime>{};
    final sortedSolves = List<ActivityEntry>.from(solveHistory)
      ..sort((a, b) => b.completionDate.compareTo(a.completionDate));

    for (final a in sortedSolves) {
      final slug = (a.slug ?? '').trim().toLowerCase();
      if (slug.isNotEmpty) solvedSlugs.add(slug);
      final titleSlug =
          a.title.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-');
      if (titleSlug.isNotEmpty) solvedSlugs.add(titleSlug);

      final topics = <String>{
        if (a.topic.trim().isNotEmpty) a.topic.trim().toLowerCase(),
        for (final t in (a.tags ?? '').split(','))
          if (t.trim().isNotEmpty) t.trim().toLowerCase(),
      };
      for (final t in topics) {
        topicCount[t] = (topicCount[t] ?? 0) + 1;
        final prev = topicLastSolved[t];
        final dt = a.solvedAt ?? a.completionDate;
        if (prev == null || dt.isAfter(prev)) {
          topicLastSolved[t] = dt;
        }
      }
    }

    // Filter out solved problems unless allowRevision is enabled.
    final candidates = eligibleCatalog.where((c) {
      if (!prefs.allowRevision && solvedSlugs.contains(c.slug.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
    if (candidates.isEmpty) return null;

    // Most recent 3 solves' topics -> used to encourage topic variety.
    final recentSolvedTopics = <String>{};
    for (final a in sortedSolves.take(3)) {
      if (a.topic.trim().isNotEmpty) {
        recentSolvedTopics.add(a.topic.trim().toLowerCase());
      }
    }

    final maxTopicCount =
        topicCount.values.isEmpty ? 1 : topicCount.values.reduce(math.max);

    // Infer skill level cleanly (Beginner default when history is thin < 8).
    final effectiveSkill = switch (prefs.skillLevel.toLowerCase()) {
      'beginner' ||
      'intermediate' ||
      'advanced' =>
        prefs.skillLevel.toLowerCase(),
      _ => solveHistory.length < 8
          ? 'beginner'
          : (solveHistory.length < 40 ? 'intermediate' : 'advanced'),
    };

    // Index recommendation history by slug for repeat / skip penalties & date stickiness.
    final skippedToday = <String>{};
    final shownTodayOrder = <String>[];
    final recentSkipDates = <String, int>{}; // days ago
    final recentShownDates = <String, int>{}; // days ago
    final everShown = <String>{};

    for (final r in recommendationHistory) {
      final slug = r.problemSlug;
      everShown.add(slug);
      if (r.dateKey == dateKey) {
        if (r.action == 'skipped') {
          skippedToday.add(slug);
        } else if (r.action == 'shown' || r.action == 'started') {
          shownTodayOrder.add(slug);
        }
      }
      final ageDays = _daysBetweenKeys(r.dateKey, dateKey);
      if (ageDays >= 0 && ageDays <= 14) {
        if (r.action == 'skipped') {
          final prev = recentSkipDates[slug];
          if (prev == null || ageDays < prev) recentSkipDates[slug] = ageDays;
        }
        if (r.action == 'shown' || r.action == 'started') {
          final prev = recentShownDates[slug];
          if (prev == null || ageDays < prev) recentShownDates[slug] = ageDays;
        }
      }
    }

    // If a valid candidate was already recorded as `shown` today and NOT skipped/solved
    // today, preserve stable daily pick across app restarts on the same day.
    final candidateBySlug = {for (final c in candidates) c.slug: c};
    for (final stickySlug in shownTodayOrder) {
      if (skippedToday.contains(stickySlug)) continue;
      final stickyItem = candidateBySlug[stickySlug];
      if (stickyItem != null &&
          (prefs.allowRevision ||
              !solvedSlugs.contains(stickyItem.slug.toLowerCase()))) {
        final topics = decodeTopics(stickyItem.topicsJson);
        final breakdown = _scoreCandidate(
          item: stickyItem,
          topics: topics,
          dateKey: dateKey,
          clock: clock,
          isSolved: solvedSlugs.contains(stickyItem.slug.toLowerCase()),
          topicCount: topicCount,
          topicLastSolved: topicLastSolved,
          maxTopicCount: maxTopicCount,
          recentSolvedTopics: recentSolvedTopics,
          effectiveSkill: effectiveSkill,
          prefs: prefs,
          everShown: everShown,
          skippedToday: skippedToday,
          recentSkipDates: recentSkipDates,
          recentShownDates: recentShownDates,
        );
        return DailyRecommendationPick(
          item: stickyItem,
          topics: topics,
          breakdown: breakdown,
          dateKey: dateKey,
          alreadySolved: solvedSlugs.contains(stickyItem.slug.toLowerCase()),
        );
      }
    }

    // Score all non-skipped-today candidates deterministically (fallback to all if all skipped).
    final pool =
        candidates.where((c) => !skippedToday.contains(c.slug)).toList();
    final activePool = pool.isNotEmpty ? pool : candidates;

    DailyRecommendationPick? best;
    for (final item in activePool) {
      final topics = decodeTopics(item.topicsJson);
      final isSolved = solvedSlugs.contains(item.slug.toLowerCase());
      final breakdown = _scoreCandidate(
        item: item,
        topics: topics,
        dateKey: dateKey,
        clock: clock,
        isSolved: isSolved,
        topicCount: topicCount,
        topicLastSolved: topicLastSolved,
        maxTopicCount: maxTopicCount,
        recentSolvedTopics: recentSolvedTopics,
        effectiveSkill: effectiveSkill,
        prefs: prefs,
        everShown: everShown,
        skippedToday: skippedToday,
        recentSkipDates: recentSkipDates,
        recentShownDates: recentShownDates,
      );
      if (best == null || breakdown.totalScore > best.breakdown.totalScore) {
        best = DailyRecommendationPick(
          item: item,
          topics: topics,
          breakdown: breakdown,
          dateKey: dateKey,
          alreadySolved: isSolved,
        );
      }
    }
    return best;
  }

  RecommendationScoreBreakdown _scoreCandidate({
    required ProblemCatalogEntry item,
    required List<String> topics,
    required String dateKey,
    required DateTime clock,
    required bool isSolved,
    required Map<String, int> topicCount,
    required Map<String, DateTime> topicLastSolved,
    required int maxTopicCount,
    required Set<String> recentSolvedTopics,
    required String effectiveSkill,
    required RecommendationPreferences prefs,
    required Set<String> everShown,
    required Set<String> skippedToday,
    required Map<String, int> recentSkipDates,
    required Map<String, int> recentShownDates,
  }) {
    final normTopics = [for (final t in topics) t.toLowerCase()];

    // 1. unsolved
    final fUnsolved = isSolved ? 0.15 : 1.0;

    // 2. weakTopicMatch (from DB solve counts + recency)
    double fWeakTopic = 0.5;
    String? weakestMatchedTopic;
    if (normTopics.isNotEmpty) {
      var bestTopicWeakness = 0.0;
      for (var i = 0; i < normTopics.length; i++) {
        final t = normTopics[i];
        final c = topicCount[t] ?? 0;
        final countScore = 1.0 - (c / (maxTopicCount + 1)).clamp(0.0, 1.0);
        final lastDt = topicLastSolved[t];
        final recencyScore = lastDt == null
            ? 1.0
            : (clock.difference(lastDt).inDays / 30.0).clamp(0.0, 1.0);
        final w = (0.65 * countScore + 0.35 * recencyScore).clamp(0.0, 1.0);
        if (w > bestTopicWeakness) {
          bestTopicWeakness = w;
          weakestMatchedTopic = topics[i];
        }
      }
      fWeakTopic = bestTopicWeakness;
    }

    // 3. difficultyFit
    final diffLower = item.difficulty.toLowerCase();
    final prefDiff = prefs.preferredDifficulty.toLowerCase();
    final double fDiffFit;
    if (prefDiff == 'easy' || prefDiff == 'medium' || prefDiff == 'hard') {
      if (diffLower == prefDiff) {
        fDiffFit = 1.0;
      } else if ((prefDiff == 'easy' && diffLower == 'medium') ||
          (prefDiff == 'hard' && diffLower == 'medium') ||
          (prefDiff == 'medium' &&
              (diffLower == 'easy' || diffLower == 'hard'))) {
        fDiffFit = 0.4;
      } else {
        fDiffFit = 0.05;
      }
    } else {
      fDiffFit = switch (effectiveSkill) {
        'beginner' =>
          diffLower == 'easy' ? 1.0 : (diffLower == 'medium' ? 0.45 : 0.1),
        'intermediate' =>
          diffLower == 'medium' ? 1.0 : (diffLower == 'easy' ? 0.65 : 0.55),
        _ => diffLower == 'hard' ? 1.0 : (diffLower == 'medium' ? 0.75 : 0.3),
      };
    }

    // 4. preferredTopic
    final prefTopicSet = {
      for (final t in prefs.preferredTopics) t.trim().toLowerCase(),
    };
    final double fPrefTopic;
    if (prefTopicSet.isEmpty) {
      fPrefTopic = 0.5;
    } else if (normTopics.isEmpty) {
      fPrefTopic = 0.0;
    } else {
      final hits = normTopics.where(prefTopicSet.contains).length;
      fPrefTopic = (hits / normTopics.length).clamp(0.0, 1.0);
    }

    // 5. progression (goal alignment)
    final double fProgression = switch (prefs.goal.toLowerCase()) {
      'consistency' ||
      'speed' =>
        diffLower == 'easy' ? 0.95 : (diffLower == 'medium' ? 0.7 : 0.2),
      _ => diffLower == 'medium'
          ? 1.0
          : (effectiveSkill == 'beginner' && diffLower == 'easy' ? 0.9 : 0.6),
    };

    // 6. variety (encourage topic rotation relative to most recent 3 solves)
    final overlapsRecent =
        normTopics.any((t) => recentSolvedTopics.contains(t));
    final fVariety = overlapsRecent ? 0.1 : 1.0;

    // 7. unseen (not yet shown/recommended in recommendation_history)
    final fUnseen = everShown.contains(item.slug) ? 0.1 : 1.0;

    // Penalty for recent recommendations & skips
    var penalty = 0.0;
    if (skippedToday.contains(item.slug)) {
      penalty += 8.0;
    } else {
      final skipAge = recentSkipDates[item.slug];
      if (skipAge != null) {
        penalty += (4.5 - skipAge * 0.3).clamp(0.5, 4.5);
      }
      final shownAge = recentShownDates[item.slug];
      if (shownAge != null && shownAge > 0) {
        penalty += (3.0 - shownAge * 0.35).clamp(0.3, 3.0);
      }
    }

    // Deterministic date-seeded tie-breaker: stable all day for the same date,
    // shifts pick order cleanly across different days.
    final seed = _fnv1a('$dateKey::${item.slug}');
    final tieBreak = (seed % 10000) / 100000.0; // strictly < 0.10

    final total = wUnsolved * fUnsolved +
        wWeakTopicMatch * fWeakTopic +
        wDifficultyFit * fDiffFit +
        wPreferredTopic * fPrefTopic +
        wProgression * fProgression +
        wVariety * fVariety +
        wUnseen * fUnseen -
        penalty +
        tieBreak;

    final reasonParts = <String>[
      if (weakestMatchedTopic != null && fWeakTopic >= 0.7)
        'Weak topic: $weakestMatchedTopic'
      else if (fPrefTopic >= 0.7 && prefTopicSet.isNotEmpty)
        'Matches preferred topic'
      else if (topics.isNotEmpty)
        'Topic focus: ${topics.first}',
      'Fits ${effectiveSkill[0].toUpperCase()}${effectiveSkill.substring(1)} level',
      if (!isSolved) 'Unsolved' else 'Revision practice',
    ];

    return RecommendationScoreBreakdown(
      unsolved: fUnsolved,
      weakTopicMatch: fWeakTopic,
      difficultyFit: fDiffFit,
      preferredTopic: fPrefTopic,
      progression: fProgression,
      variety: fVariety,
      unseen: fUnseen,
      penalty: penalty,
      totalScore: total,
      reason: reasonParts.join(' · '),
    );
  }

  static int _daysBetweenKeys(String olderKey, String newerKey) {
    final a = DateTime.tryParse(olderKey);
    final b = DateTime.tryParse(newerKey);
    if (a == null || b == null) return -1;
    return b.difference(a).inDays;
  }

  static int _fnv1a(String input) {
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}
