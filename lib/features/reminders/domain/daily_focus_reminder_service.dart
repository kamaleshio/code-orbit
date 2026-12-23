import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/recommendations/domain/daily_recommendation_engine.dart';
import 'package:codeorbit/features/reminders/data/reminder_preferences_repository.dart';

class DailyFocusReminderMessage {
  const DailyFocusReminderMessage({
    required this.title,
    required this.body,
    this.problemTitle,
    this.difficulty,
  });

  final String title;
  final String body;
  final String? problemTitle;
  final String? difficulty;
}

/// Builds personalized, non-fabricated Daily Focus reminder content using real
/// local practice state (cached Daily Focus pick, difficulty, streak, and time).
class DailyFocusReminderService {
  const DailyFocusReminderService({
    DailyRecommendationEngine engine = const DailyRecommendationEngine(),
  }) : _engine = engine;

  static const String notificationTitle = 'CodeOrbit — Your Daily Focus';

  final DailyRecommendationEngine _engine;

  /// Computes the next local occurrence of [hour]:[minute] strictly after [now].
  DateTime nextOccurrence({
    required DateTime now,
    required int hour,
    required int minute,
  }) {
    final safeHour = hour.clamp(0, 23);
    final safeMin = minute.clamp(0, 59);
    var scheduled = DateTime(now.year, now.month, now.day, safeHour, safeMin);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  /// Resolves real Daily Focus content from the SQLite database without fabricating
  /// unsolved problems or artificial streaks.
  Future<DailyFocusReminderMessage> buildPersonalizedMessage({
    required AppDatabase db,
    required ReminderPreferencesModel prefs,
    DateTime? now,
  }) async {
    final clockNow = now ?? DateTime.now();
    final repo = CodeOrbitRepository(db);
    final activities = await db.activityDao.getAllActivities();
    final catalog = await repo.getProblemCatalog();
    final recHistory = await repo.getRecentRecommendations(limit: 80);
    final recPrefsRaw = await repo.getPreference('daily_rec_prefs_v1');
    final recPrefs = RecommendationPreferences.fromJsonString(recPrefsRaw);

    final dates = <DateTime>[
      for (final a in activities)
        if (a.source != 'failed')
          if (StreakCalculator.effectiveSolveDate(
            completionDate: a.completionDate,
            solvedAt: a.solvedAt,
          )
              case final DateTime dt)
            dt,
    ];
    final streak = StreakCalculator.calculateStreak(
      dates: dates,
      now: clockNow,
    ).currentStreak;

    final pick = _engine.pickDaily(
      catalog: catalog,
      solveHistory: activities,
      recommendationHistory: recHistory,
      prefs: recPrefs,
      now: clockNow,
    );

    return composeMessage(
      hour: prefs.dailyFocusHour,
      problemTitle: pick?.item.title,
      difficulty: pick?.item.difficulty,
      currentStreak: streak,
    );
  }

  /// Formats a dynamic Daily Focus notification body using only real inputs.
  DailyFocusReminderMessage composeMessage({
    required int hour,
    String? problemTitle,
    String? difficulty,
    int currentStreak = 0,
  }) {
    final salutation = hour < 12
        ? 'Good morning!'
        : (hour < 17 ? 'Good afternoon!' : 'Good evening!');

    final cleanTitle = problemTitle?.trim();
    final cleanDifficulty = difficulty?.trim();
    if (cleanTitle != null && cleanTitle.isNotEmpty) {
      final diffTag = (cleanDifficulty != null &&
              cleanDifficulty.isNotEmpty &&
              cleanDifficulty != 'Unknown')
          ? ' ($cleanDifficulty)'
          : '';
      final streakPhrase = currentStreak > 0
          ? ' and keep your $currentStreak-day coding streak alive!'
          : " and build today's momentum!";
      return DailyFocusReminderMessage(
        title: notificationTitle,
        body:
            'Your CodeOrbit Daily Focus is ready: $cleanTitle$diffTag. Spend 20 minutes practising today$streakPhrase',
        problemTitle: cleanTitle,
        difficulty: cleanDifficulty,
      );
    }

    if (currentStreak > 0) {
      return DailyFocusReminderMessage(
        title: notificationTitle,
        body:
            '$salutation Your Daily Focus is waiting. Solve one problem today to extend your $currentStreak-day streak.',
      );
    }

    return DailyFocusReminderMessage(
      title: notificationTitle,
      body:
          '$salutation Your Daily Focus is waiting. Take one step towards becoming a better developer today. Open CodeOrbit and start your practice.',
    );
  }
}
