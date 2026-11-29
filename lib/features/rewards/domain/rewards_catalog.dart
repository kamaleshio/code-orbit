import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';

class RewardsCatalog {
  const RewardsCatalog._();

  static final List<TopicConstellation> constellations = [
    const TopicConstellation(
      topicKey: 'Array',
      displayName: 'The Great Matrix',
      mythology:
          'The foundational grid upon which memory and sequences are cast.',
      primaryColor: Color(0xFF6366F1), // Indigo
      coordinates: [
        Offset(0.2, 0.3),
        Offset(0.4, 0.25),
        Offset(0.6, 0.35),
        Offset(0.8, 0.2),
        Offset(0.5, 0.55),
        Offset(0.3, 0.75),
        Offset(0.7, 0.75),
      ],
    ),
    const TopicConstellation(
      topicKey: 'String',
      displayName: 'The Loom of Runes',
      mythology:
          'Woven alphabets linking human language to planetary transmissions.',
      primaryColor: Color(0xFFEC4899), // Pink
      coordinates: [
        Offset(0.15, 0.5),
        Offset(0.35, 0.3),
        Offset(0.55, 0.65),
        Offset(0.75, 0.4),
        Offset(0.9, 0.7),
      ],
    ),
    const TopicConstellation(
      topicKey: 'Two Pointers',
      displayName: 'Twin Pulsars',
      mythology:
          'Two dancing stars converging from opposing edges toward harmony.',
      primaryColor: Color(0xFF06B6D4), // Cyan
      coordinates: [
        Offset(0.25, 0.2),
        Offset(0.35, 0.5),
        Offset(0.65, 0.5),
        Offset(0.75, 0.8),
        Offset(0.5, 0.35),
      ],
    ),
    const TopicConstellation(
      topicKey: 'Math',
      displayName: 'The Orbital Kepler',
      mythology:
          'Geometric laws determining orbital mechanics and prime curves.',
      primaryColor: Color(0xFFF59E0B), // Amber
      coordinates: [
        Offset(0.5, 0.15),
        Offset(0.2, 0.75),
        Offset(0.8, 0.75),
        Offset(0.35, 0.45),
        Offset(0.65, 0.45),
      ],
    ),
    const TopicConstellation(
      topicKey: 'Hash Table',
      displayName: 'The Quantum Atlas',
      mythology:
          'Direct constant-time gateways across scattered cosmic coordinates.',
      primaryColor: Color(0xFF10B981), // Emerald
      coordinates: [
        Offset(0.3, 0.3),
        Offset(0.7, 0.3),
        Offset(0.7, 0.7),
        Offset(0.3, 0.7),
        Offset(0.5, 0.5),
      ],
    ),
    const TopicConstellation(
      topicKey: 'Sorting',
      displayName: 'The Prism Scales',
      mythology:
          'Entropy reversed: chaotic starlight arranged by ascending wavelength.',
      primaryColor: Color(0xFF8B5CF6), // Purple
      coordinates: [
        Offset(0.2, 0.8),
        Offset(0.4, 0.6),
        Offset(0.6, 0.4),
        Offset(0.8, 0.2),
        Offset(0.5, 0.8),
      ],
    ),
    const TopicConstellation(
      topicKey: 'Dynamic Programming',
      displayName: 'The Temporal Arch',
      mythology:
          'Remembering each past solution so no cosmic path is walked twice in vain.',
      primaryColor: Color(0xFF3B82F6), // Blue
      coordinates: [
        Offset(0.2, 0.6),
        Offset(0.35, 0.35),
        Offset(0.5, 0.2),
        Offset(0.65, 0.35),
        Offset(0.8, 0.6),
        Offset(0.5, 0.75),
      ],
    ),
    const TopicConstellation(
      topicKey: 'Greedy',
      displayName: 'The Falcon’s Dive',
      mythology:
          'Seizing the immediate local optimum to conquer global summits.',
      primaryColor: Color(0xFFEF4444), // Red
      coordinates: [
        Offset(0.5, 0.15),
        Offset(0.3, 0.4),
        Offset(0.7, 0.4),
        Offset(0.5, 0.85),
      ],
    ),
    const TopicConstellation(
      topicKey: 'Bit Manipulation',
      displayName: 'The Logic Gate',
      mythology:
          'Binary pulses: switches of pure light toggling cosmic states.',
      primaryColor: Color(0xFF14B8A6), // Teal
      coordinates: [
        Offset(0.3, 0.2),
        Offset(0.3, 0.8),
        Offset(0.6, 0.4),
        Offset(0.6, 0.6),
        Offset(0.85, 0.5),
      ],
    ),
    const TopicConstellation(
      topicKey: 'Divide and Conquer',
      displayName: 'The Split Comet',
      mythology:
          'Fracturing monolith challenges into harmless dust, then fusing truth.',
      primaryColor: Color(0xFFA855F7), // Violet
      coordinates: [
        Offset(0.5, 0.2),
        Offset(0.25, 0.5),
        Offset(0.75, 0.5),
        Offset(0.15, 0.8),
        Offset(0.35, 0.8),
        Offset(0.65, 0.8),
        Offset(0.85, 0.8),
      ],
    ),
  ];

  static final List<OrbitCompanion> companions = [
    OrbitCompanion(
      id: 'companion_fox',
      name: 'Fennec V',
      species: 'Astro Fox',
      tagline:
          'Perceptive scout with oversized antenna-ears tuned to radio anomalies.',
      unlockCriteria: 'Solve 25 coding problems',
      checkUnlocked: ({
        required int totalSolved,
        required int bestStreak,
        required Map<String, int> topicCounts,
        required bool hasPerfectWeek,
      }) =>
          totalSolved >= 25,
    ),
    OrbitCompanion(
      id: 'companion_owl',
      name: 'Athena IV',
      species: 'Cyber Owl',
      tagline:
          'Analytical nocturnal guardian who thrives on algorithmic depth.',
      unlockCriteria: 'Reach Apprentice tier (10 solves) in any topic',
      checkUnlocked: ({
        required int totalSolved,
        required int bestStreak,
        required Map<String, int> topicCounts,
        required bool hasPerfectWeek,
      }) {
        for (final count in topicCounts.values) {
          if (count >= 10) return true;
        }
        return false;
      },
    ),
    OrbitCompanion(
      id: 'companion_bear',
      name: 'Ursa Majoris',
      species: 'Stellar Bear',
      tagline:
          'Mighty cosmic protector of rhythm, endurance and unbroken routines.',
      unlockCriteria: 'Achieve weekly practice goal or 7-day streak',
      checkUnlocked: ({
        required int totalSolved,
        required int bestStreak,
        required Map<String, int> topicCounts,
        required bool hasPerfectWeek,
      }) =>
          hasPerfectWeek || bestStreak >= 7,
    ),
    OrbitCompanion(
      id: 'companion_dragon',
      name: 'Bahamut',
      species: 'Void Dragon',
      tagline:
          'Ancient entity born from stellar nurseries, commanding centurion code.',
      unlockCriteria: 'Solve 100 coding problems',
      checkUnlocked: ({
        required int totalSolved,
        required int bestStreak,
        required Map<String, int> topicCounts,
        required bool hasPerfectWeek,
      }) =>
          totalSolved >= 100,
    ),
  ];

  static final List<OrbitTitle> titles = [
    const OrbitTitle(
      id: 'title_pioneer',
      title: 'Orbital Pioneer',
      criteria: 'Log your very first problem solve',
      icon: Icons.flag_rounded,
    ),
    const OrbitTitle(
      id: 'title_ascending',
      title: 'Ascending Orbit',
      criteria: 'Conquer your first Medium problem',
      icon: Icons.trending_up_rounded,
    ),
    const OrbitTitle(
      id: 'title_gravity',
      title: 'Gravity Defier',
      criteria: 'Master your first Hard problem',
      icon: Icons.military_tech_rounded,
    ),
    const OrbitTitle(
      id: 'title_weaver',
      title: 'Constellation Weaver',
      criteria: 'Reach Apprentice tier (10 solves) in any topic',
      icon: Icons.hub_rounded,
    ),
    OrbitTitle(
      id: 'title_solar_flare',
      title: 'Solar Flare',
      criteria:
          'Maintain a consecutive ${StreakFleetTier.orbitalShuttle.requiredStreak}-day practice streak',
      icon: Icons.local_fire_department_rounded,
    ),
    const OrbitTitle(
      id: 'title_night_owl',
      title: 'Night Owl',
      criteria: 'Complete a problem between 11:00 PM and 4:00 AM',
      icon: Icons.bedtime_rounded,
    ),
    const OrbitTitle(
      id: 'title_early_bird',
      title: 'Early Bird',
      criteria: 'Complete a problem between 5:00 AM and 7:00 AM',
      icon: Icons.wb_sunny_rounded,
    ),
    const OrbitTitle(
      id: 'title_singularity_architect',
      title: 'Singularity Architect',
      criteria: 'Complete Full Stack and the 7-day Production Trial',
      icon: Icons.blur_circular_rounded,
    ),
  ];

  static const List<RingSkinItem> ringSkins = [
    RingSkinItem(
      id: 'classic_orbit',
      name: 'Classic Orbit',
      description:
          'The signature radiant yellow-gold ring that sparked Code Orbit.',
      price: 0,
      gradientColors: [AppColors.primary, Color(0xFFFBBF24)],
    ),
    RingSkinItem(
      id: 'solar_gold',
      name: 'Solar Flare Gold',
      description: 'Intense thermonuclear radiance forged in stellar coronas.',
      price: 150,
      gradientColors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
    ),
    RingSkinItem(
      id: 'cyan_aurora',
      name: 'Cyan Aurora',
      description:
          'Atmospheric ionization glowing across polar magnetospheres.',
      price: 250,
      gradientColors: [Color(0xFF06B6D4), Color(0xFF10B981)],
    ),
    RingSkinItem(
      id: 'obsidian_minimal',
      name: 'Obsidian Minimal',
      description:
          'Matte titanium and stealth composites for focused night coders.',
      price: 400,
      gradientColors: [Color(0xFF94A3B8), Color(0xFF475569)],
    ),
    RingSkinItem(
      id: 'neon_pulse',
      name: 'Neon Pulse',
      description: 'Cyberpunk synthwave glow pulsing in sync with keystrokes.',
      price: 600,
      gradientColors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
    ),
    RingSkinItem(
      id: 'cosmic_violet',
      name: 'Cosmic Violet',
      description:
          'Nebular deep space ultraviolet visible only to true stargazers.',
      price: 800,
      gradientColors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
    ),
  ];
}
