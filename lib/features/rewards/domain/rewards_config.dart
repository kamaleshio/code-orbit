import 'package:flutter/material.dart';

/// Values and formulas for Stardust currency rewards.
class StardustRules {
  const StardustRules._();

  static const int easyProblem = 10;
  static const int mediumProblem = 25;
  static const int hardProblem = 50;
  static const int dailyFirstSolveBonus = 15;
  static const int weeklyGoalBonus = 50;
  static const int githubPushBonus = 30;

  /// Streak bonus: 5 * streak, capped at 50 per day
  static int streakBonus(int streak) {
    if (streak <= 0) return 0;
    final bonus = streak * 5;
    return bonus > 50 ? 50 : bonus;
  }
}

/// Streak milestone tiers for the Orbital Fleet
enum StreakFleetTier {
  scoutProbe(
    id: 'fleet_3d',
    title: 'Scout Probe',
    subtitle: 'Orbit Initiate',
    requiredStreak: 3,
    description: 'A nimble explorer sent ahead to map orbital trajectories.',
    icon: Icons.explore_rounded,
  ),
  orbitalShuttle(
    id: 'fleet_7d',
    title: 'Orbital Shuttle',
    subtitle: '1-Week Orbit',
    requiredStreak: 7,
    description:
        'Capable of sustained weekly maneuvers in low planetary orbit.',
    icon: Icons.rocket_launch_rounded,
  ),
  solarCruiser(
    id: 'fleet_14d',
    title: 'Solar Cruiser',
    subtitle: 'Fortnight Orbit',
    requiredStreak: 14,
    description: 'Harnesses solar radiation to maintain deep orbital burns.',
    icon: Icons.sailing_rounded,
  ),
  spaceStationAlpha(
    id: 'fleet_30d',
    title: 'Station Alpha',
    subtitle: 'Orbital Master',
    requiredStreak: 30,
    description:
        'A permanent habitat in space with laboratories and observatories.',
    icon: Icons.satellite_alt_rounded,
  ),
  interplanetaryVoyager(
    id: 'fleet_60d',
    title: 'Interplanetary Voyager',
    subtitle: 'Deep Space',
    requiredStreak: 60,
    description: 'Crosses the solar system barrier with plasma ion propulsion.',
    icon: Icons.all_out_rounded,
  ),
  dreadnoughtStarship(
    id: 'fleet_100d',
    title: 'Centurion Dreadnought',
    subtitle: 'Centurion',
    requiredStreak: 100,
    description:
        'A legendary flagship commanding a hundred days of disciplined coding.',
    icon: Icons.shield_rounded,
  ),
  generationShip(
    id: 'fleet_365d',
    title: 'Solar Voyager',
    subtitle: 'Solar Voyager',
    requiredStreak: 365,
    description: 'Carries human knowledge across star systems for generations.',
    icon: Icons.stars_rounded,
  );

  const StreakFleetTier({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.requiredStreak,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final int requiredStreak;
  final String description;
  final IconData icon;

  /// Shared milestone tiers across Fleet, Insights, Titles, and Next Milestone
  /// (3 / 7 / 14 / 30 / 60 / 100 days).
  static List<StreakFleetTier> get sharedMilestones => const [
        StreakFleetTier.scoutProbe,
        StreakFleetTier.orbitalShuttle,
        StreakFleetTier.solarCruiser,
        StreakFleetTier.spaceStationAlpha,
        StreakFleetTier.interplanetaryVoyager,
        StreakFleetTier.dreadnoughtStarship,
      ];

  /// Alias used by Insights.
  static List<StreakFleetTier> get insightsMilestones => sharedMilestones;

  /// Set of all streak day thresholds from the shared milestone list.
  static Set<int> get milestoneDays => {
        for (final tier in sharedMilestones) tier.requiredStreak,
      };
}

/// Constellation Star levels for coding topics
enum ConstellationTier {
  novice('Novice', 5),
  apprentice('Apprentice', 10),
  adept('Adept', 25),
  master('Master', 50);

  const ConstellationTier(this.displayName, this.requiredCount);
  final String displayName;
  final int requiredCount;
}

/// Standard topics that form constellations in the sky
class TopicConstellation {
  const TopicConstellation({
    required this.topicKey,
    required this.displayName,
    required this.mythology,
    required this.primaryColor,
    required this.coordinates,
  });

  final String topicKey;
  final String displayName;
  final String mythology;
  final Color primaryColor;
  // Normalized 0.0 - 1.0 positions for star nodes in the constellation
  final List<Offset> coordinates;

  ConstellationTier? currentTier(int count) {
    if (count >= ConstellationTier.master.requiredCount) {
      return ConstellationTier.master;
    }
    if (count >= ConstellationTier.adept.requiredCount) {
      return ConstellationTier.adept;
    }
    if (count >= ConstellationTier.apprentice.requiredCount) {
      return ConstellationTier.apprentice;
    }
    if (count >= ConstellationTier.novice.requiredCount) {
      return ConstellationTier.novice;
    }
    return null;
  }

  ConstellationTier nextTier(int count) {
    if (count < ConstellationTier.novice.requiredCount) {
      return ConstellationTier.novice;
    }
    if (count < ConstellationTier.apprentice.requiredCount) {
      return ConstellationTier.apprentice;
    }
    if (count < ConstellationTier.adept.requiredCount) {
      return ConstellationTier.adept;
    }
    return ConstellationTier.master;
  }

  int problemsUntilNextTier(int count) {
    if (count >= ConstellationTier.master.requiredCount) {
      return 0;
    }
    return nextTier(count).requiredCount - count;
  }
}

/// Definition of companion creatures living in the orbital habitat
class OrbitCompanion {
  const OrbitCompanion({
    required this.id,
    required this.name,
    required this.species,
    required this.tagline,
    required this.unlockCriteria,
    required this.checkUnlocked,
  });

  final String id;
  final String name;
  final String species;
  final String tagline;
  final String unlockCriteria;
  final bool Function({
    required int totalSolved,
    required int bestStreak,
    required Map<String, int> topicCounts,
    required bool hasPerfectWeek,
  }) checkUnlocked;
}

/// Title badges earned through specific accomplishments
class OrbitTitle {
  const OrbitTitle({
    required this.id,
    required this.title,
    required this.criteria,
    required this.icon,
  });

  final String id;
  final String title;
  final String criteria;
  final IconData icon;
}

/// Cosmetic skins for the dashboard orbital ring
class RingSkinItem {
  const RingSkinItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.gradientColors,
  });

  final String id;
  final String name;
  final String description;
  final int price;
  final List<Color> gradientColors;
}
