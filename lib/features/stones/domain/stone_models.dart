import 'package:flutter/material.dart';

/// Maximum time in minutes for a Medium solve to count as fast for Compiler Stone.
const int kTargetMediumMinutes = 30;

/// Optional streak-freeze protection: 1 missed day protected per 30 days.
/// Disabled by default per specification.
const bool kEnableCosmicShield = false;

/// Daily cap applied to count-based stones (Kernel, Pointer, Compiler, Runtime).
const int kDailyCountStoneCap = 3;

enum StoneId {
  kernelStone('kernel_stone'),
  pointerStone('pointer_stone'),
  uptimeStone('uptime_stone'),
  compilerStone('compiler_stone'),
  daemonStone('daemon_stone'),
  runtimeStone('runtime_stone');

  const StoneId(this.id);
  final String id;

  static StoneId? fromId(String id) {
    for (final value in values) {
      if (value.id == id) return value;
    }
    return null;
  }
}

enum StoneStage {
  locked(0, 'Locked'),
  draft(1, 'Draft'),
  beta(2, 'Beta'),
  release(3, 'Release');

  const StoneStage(this.order, this.label);
  final int order;
  final String label;

  static StoneStage fromOrder(int order) {
    if (order >= 3) return StoneStage.release;
    if (order == 2) return StoneStage.beta;
    if (order == 1) return StoneStage.draft;
    return StoneStage.locked;
  }
}

enum SolveSource {
  synced,
  manual,
}

/// Normalized solve record consumed by the pure `evaluateStones` function.
class StoneSolveRecord {
  const StoneSolveRecord({
    required this.problemId,
    required this.difficulty,
    required this.topics,
    required this.solvedAt,
    required this.source,
    this.timeMinutes,
  });

  final String problemId;
  final String difficulty;
  final List<String> topics;
  final DateTime solvedAt;
  final SolveSource source;
  final int? timeMinutes;
}

class StoneDefinition {
  const StoneDefinition({
    required this.stoneId,
    required this.name,
    required this.color,
    required this.glyph,
    required this.lore,
    required this.unlockMessage,
    required this.requirementSummary,
  });

  final StoneId stoneId;
  final String name;
  final Color color;
  final String glyph;
  final String lore;
  final String unlockMessage;
  final String requirementSummary;

  String get id => stoneId.id;
}

class StoneCatalog {
  const StoneCatalog._();

  static const StoneDefinition kernel = StoneDefinition(
    stoneId: StoneId.kernelStone,
    name: 'Kernel Stone',
    color: Color(0xFFA855F7),
    glyph: '{ }',
    lore: 'The core every system runs on. Only the hardest problems feed it.',
    unlockMessage: "Core loaded. You're running at full power.",
    requirementSummary:
        'Solve 25 unique synced Hard problems (max 3 solves/day).',
  );

  static const StoneDefinition pointer = StoneDefinition(
    stoneId: StoneId.pointerStone,
    name: 'Pointer Stone',
    color: Color(0xFF3B82F6),
    glyph: '*',
    lore: 'One address can lead anywhere. Point at every topic to light it.',
    unlockMessage: 'Pointer resolved. Every topic is within reach.',
    requirementSummary:
        'Reach Adept tier (25 unique synced solves) in 8 or more topics (max 3/day).',
  );

  static const StoneDefinition uptime = StoneDefinition(
    stoneId: StoneId.uptimeStone,
    name: 'Uptime Stone',
    color: Color(0xFF22C55E),
    glyph: '~',
    lore:
        'It stays lit only while you stay online. One missed day and it goes dark.',
    unlockMessage: '100 days. Zero downtime.',
    requirementSummary:
        'Maintain a 100-day consecutive streak with verified synced solves.',
  );

  static const StoneDefinition compiler = StoneDefinition(
    stoneId: StoneId.compilerStone,
    name: 'Compiler Stone',
    color: Color(0xFFFACC15),
    glyph: '</>',
    lore: 'It turns understanding into execution. Depth first, then speed.',
    unlockMessage: 'Build succeeded. Zero errors.',
    requirementSummary:
        'Reach Master tier (50 unique synced solves) in 3 topics AND 10 unique synced Medium solves in <= $kTargetMediumMinutes min.',
  );

  static const StoneDefinition daemon = StoneDefinition(
    stoneId: StoneId.daemonStone,
    name: 'Daemon Stone',
    color: Color(0xFFF97316),
    glyph: '&',
    lore:
        'It keeps running in the background. Return to old problems and it wakes.',
    unlockMessage: 'Process resumed. It never really stopped.',
    requirementSummary:
        'Re-solve 20 distinct problems with synced submissions 30+ days after an earlier solve.',
  );

  static const StoneDefinition runtime = StoneDefinition(
    stoneId: StoneId.runtimeStone,
    name: 'Runtime Stone',
    color: Color(0xFFEF4444),
    glyph: '>_',
    lore: 'Nothing is real until it runs. Only verified solves count.',
    unlockMessage: 'Exit code 0. This one is real.',
    requirementSummary:
        'Complete 150 unique synced solves AND keep synced share >= 70%.',
  );

  static const List<StoneDefinition> all = [
    kernel,
    pointer,
    uptime,
    compiler,
    daemon,
    runtime,
  ];

  static StoneDefinition byId(StoneId id) {
    return all.firstWhere((s) => s.stoneId == id);
  }
}

/// Result of evaluating a single Stone strictly from solve history.
class StoneEvaluation {
  const StoneEvaluation({
    required this.definition,
    required this.progress,
    required this.currentValue,
    required this.targetValue,
    required this.progressLabel,
    required this.stage,
    required this.unlocked,
    this.secondaryLabel,
    this.secondaryProgress,
  });

  final StoneDefinition definition;
  final double progress;
  final int currentValue;
  final int targetValue;
  final String progressLabel;
  final StoneStage stage;
  final bool unlocked;
  final String? secondaryLabel;
  final double? secondaryProgress;

  StoneId get stoneId => definition.stoneId;
  String get id => definition.id;
}

enum RarityBadgeId {
  singleStone('single_stone', 'Single Stone', 'Unlock 1 Stone'),
  tripleStack('triple_stack', 'Triple Stack', 'Unlock 3 Stones'),
  fullStack(
      'full_stack', 'Full Stack', 'Unlock all 6 Stones and complete Deploy'),
  singularityArchitect(
    'singularity_architect',
    'Singularity Architect',
    'Complete Full Stack and the 7-day Production Trial',
  );

  const RarityBadgeId(this.id, this.title, this.criteria);
  final String id;
  final String title;
  final String criteria;
}

class BadgeEvaluation {
  const BadgeEvaluation({
    required this.badgeId,
    required this.earned,
  });

  final RarityBadgeId badgeId;
  final bool earned;
}

class ProductionTrialEvaluation {
  const ProductionTrialEvaluation({
    required this.active,
    required this.completed,
    required this.consecutiveDays,
    required this.dayCompletedFlags,
  });

  final bool active;
  final bool completed;
  final int consecutiveDays;
  final List<bool> dayCompletedFlags;
}
