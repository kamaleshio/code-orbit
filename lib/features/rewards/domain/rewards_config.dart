import 'package:flutter/material.dart';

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

/// Progression difficulty tiers for honorary titles.
enum TitleTier {
  beginner('Beginner', 0xFF22C55E),
  intermediate('Intermediate', 0xFF38BDF8),
  advanced('Advanced', 0xFFA855F7),
  expert('Expert', 0xFFF59E0B),
  elite('Elite', 0xFFEC4899),
  legendary('Legendary', 0xFFFFD75F);

  const TitleTier(this.label, this.colorHex);
  final String label;
  final int colorHex;

  Color get color => Color(colorHex);
}

/// Title badges earned through specific accomplishments
class OrbitTitle {
  const OrbitTitle({
    required this.id,
    required this.title,
    required this.criteria,
    required this.icon,
    this.tier = TitleTier.beginner,
    this.targetCount = 1,
  });

  final String id;
  final String title;
  final String criteria;
  final IconData icon;
  final TitleTier tier;
  final int targetCount;
}
