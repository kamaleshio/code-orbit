import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:codeorbit/features/rewards/presentation/widgets/companion_view.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stones_tab.dart';

class CollectionScreen extends ConsumerStatefulWidget {
  const CollectionScreen({super.key});

  @override
  ConsumerState<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends ConsumerState<CollectionScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final Map<String, CompanionAnimState> _companionStates = {
    'companion_fox': CompanionAnimState.idle,
    'companion_owl': CompanionAnimState.idle,
    'companion_bear': CompanionAnimState.idle,
    'companion_dragon': CompanionAnimState.idle,
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rewards = ref.watch(rewardsProvider);
    final stats = ref.watch(allStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Row(
          children: [
            const OrbitLogo(size: 26),
            const SizedBox(width: AppSpacing.sm8),
            Expanded(
              child: Text(
                'Stellar Collection',
                style: AppTypography.headingLarge.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          // Stardust balance badge
          Container(
            margin: const EdgeInsets.only(right: AppSpacing.md16),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm8 + 2,
              vertical: AppSpacing.xs4,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: AppRadii.fullBorder,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  size: 14,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.xs4),
                Text(
                  '${rewards.stardustBalance} Stardust',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.darkTextSecondary,
          labelStyle:
              AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
          unselectedLabelStyle: AppTypography.labelLarge,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Constellations'),
            Tab(text: 'Stones'),
            Tab(text: 'Orbital Fleet'),
            Tab(text: 'Companions'),
            Tab(text: 'Titles'),
            Tab(text: 'Cosmetic Shop'),
          ],
        ),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: TabBarView(
            controller: _tabController,
            children: [
              _ConstellationsTab(rewards: rewards),
              const StonesTab(),
              _FleetTab(rewards: rewards, bestStreak: stats.bestStreak),
              _CompanionsTab(
                rewards: rewards,
                states: _companionStates,
                onStateChanged: (id, state) {
                  setState(() => _companionStates[id] = state);
                },
              ),
              _TitlesTab(rewards: rewards),
              _ShopTab(rewards: rewards),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// TAB 1: Constellations
// -------------------------------------------------------------
class _ConstellationsTab extends ConsumerWidget {
  const _ConstellationsTab({required this.rewards});
  final UserRewardsState rewards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        if (!profile.starMapExplainerDismissed) ...[
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.explore_outlined,
                    color: AppColors.primary, size: 28),
                const SizedBox(width: AppSpacing.md12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Algorithmic Star Map',
                        style: AppTypography.headingSmall.copyWith(
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs4),
                      Text(
                        'Topic stars light up automatically as you solve real problems. Novice (5), Apprentice (10), Adept (25), Master (50).',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: AppColors.darkTextSecondary,
                  tooltip: 'Dismiss explainer',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => ref
                      .read(userProfileProvider.notifier)
                      .dismissStarMapExplainer(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md16),
        ],
        ...RewardsCatalog.constellations.map((c) {
          final count = rewards.topicCounts[c.topicKey] ?? 0;
          final tier = c.currentTier(count);

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md16),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c.primaryColor,
                          boxShadow: [
                            BoxShadow(
                              color: c.primaryColor.withValues(alpha: 0.6),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm8),
                      Expanded(
                        child: Text(
                          '${c.topicKey} • ${c.displayName}',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: tier != null
                              ? c.primaryColor.withValues(alpha: 0.15)
                              : AppColors.darkSurfaceMedium,
                          borderRadius: AppRadii.smBorder,
                          border: Border.all(
                            color: tier != null
                                ? c.primaryColor.withValues(alpha: 0.5)
                                : AppColors.darkBorder,
                          ),
                        ),
                        child: Text(
                          tier != null ? tier.displayName : 'Dormant',
                          style: AppTypography.labelSmall.copyWith(
                            color: tier != null
                                ? c.primaryColor
                                : AppColors.darkTextTertiary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm8),
                  Text(
                    c.mythology,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  // Star & tier progress display
                  _ConstellationProgressDisplay(
                    constellation: c,
                    count: count,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _ConstellationProgressDisplay extends StatelessWidget {
  const _ConstellationProgressDisplay({
    required this.constellation,
    required this.count,
  });

  final TopicConstellation constellation;
  final int count;

  @override
  Widget build(BuildContext context) {
    final totalStars = constellation.coordinates.isEmpty
        ? 4
        : constellation.coordinates.length;
    var litStars = 0;
    for (var i = 0; i < totalStars; i++) {
      if (count >= (i + 1) * 3) {
        litStars++;
      }
    }

    final nextTier = constellation.nextTier(count);
    final rem = constellation.problemsUntilNextTier(count);
    final progress =
        rem == 0 ? 1.0 : (count / nextTier.requiredCount).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md12,
            vertical: AppSpacing.sm8,
          ),
          decoration: BoxDecoration(
            color: AppColors.darkSurfaceMedium,
            borderRadius: AppRadii.smBorder,
            border: Border.all(color: AppColors.darkBorderSubtle),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm8,
            runSpacing: AppSpacing.xs4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(totalStars, (index) {
                  final isLit = count >= (index + 1) * 3;
                  return Padding(
                    padding: EdgeInsets.only(
                      right: index == totalStars - 1 ? 0 : 4,
                    ),
                    child: Icon(
                      isLit ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 18,
                      color: isLit
                          ? constellation.primaryColor
                          : AppColors.darkTextTertiary,
                    ),
                  );
                }),
              ),
              Text(
                '$litStars / $totalStars stars lit',
                style: AppTypography.labelSmall.copyWith(
                  color: litStars > 0
                      ? AppColors.darkTextPrimary
                      : AppColors.darkTextSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: AppColors.darkSurfaceHigh,
            valueColor:
                AlwaysStoppedAnimation<Color>(constellation.primaryColor),
          ),
        ),
        const SizedBox(height: AppSpacing.sm8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$count Solved',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: AppSpacing.sm8),
            Flexible(
              child: Text(
                rem > 0
                    ? '$count / ${nextTier.requiredCount} to ${nextTier.displayName}'
                    : 'Maximum Stellar Alignment',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// -------------------------------------------------------------
// TAB 2: Orbital Fleet
// -------------------------------------------------------------
class _FleetTab extends ConsumerWidget {
  const _FleetTab({required this.rewards, required this.bestStreak});
  final UserRewardsState rewards;
  final int bestStreak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        if (!profile.streakFleetExplainerDismissed) ...[
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.rocket_launch_outlined,
                    color: AppColors.primary, size: 28),
                const SizedBox(width: AppSpacing.md12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Orbital Streak Fleet',
                        style: AppTypography.headingSmall.copyWith(
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs4),
                      Text(
                        'Vessels commission into service as your practice streak extends through unbroken days.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: AppColors.darkTextSecondary,
                  tooltip: 'Dismiss explainer',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => ref
                      .read(userProfileProvider.notifier)
                      .dismissStreakFleetExplainer(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md16),
        ],
        ...StreakFleetTier.sharedMilestones.map((tier) {
          final isUnlocked = rewards.isFleetUnlocked(tier.id);
          final progressCount = bestStreak.clamp(0, tier.requiredStreak);
          final progressValue =
              (progressCount / tier.requiredStreak).clamp(0.0, 1.0);

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md12),
            child: AppCard(
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.darkSurfaceMedium,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isUnlocked
                            ? AppColors.primary.withValues(alpha: 0.5)
                            : AppColors.darkBorder,
                      ),
                    ),
                    child: Icon(
                      tier.icon,
                      color: isUnlocked
                          ? AppColors.primary
                          : AppColors.darkTextTertiary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                tier.title,
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.darkTextPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs4),
                            Text(
                              '(${tier.subtitle})',
                              style: AppTypography.labelSmall.copyWith(
                                color: isUnlocked
                                    ? AppColors.primary
                                    : AppColors.darkTextSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        Text(
                          tier.description,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        if (isUnlocked)
                          Text(
                            '${tier.requiredStreak}-day streak unlocked',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else ...[
                          Text(
                            '$progressCount / ${tier.requiredStreak} days',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.darkTextSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          LinearProgressIndicator(
                            value: progressValue,
                            backgroundColor: AppColors.darkSurfaceHigh,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                            borderRadius: AppRadii.pillRadius,
                            minHeight: 5,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm8),
                  Icon(
                    isUnlocked
                        ? Icons.check_circle_rounded
                        : Icons.lock_outline_rounded,
                    color: isUnlocked
                        ? AppColors.success
                        : AppColors.darkTextTertiary,
                    size: 22,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// -------------------------------------------------------------
// TAB 3: Companions
// -------------------------------------------------------------
class _CompanionsTab extends ConsumerWidget {
  const _CompanionsTab({
    required this.rewards,
    required this.states,
    required this.onStateChanged,
  });

  final UserRewardsState rewards;
  final Map<String, CompanionAnimState> states;
  final void Function(String id, CompanionAnimState state) onStateChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(rewardsProvider.notifier);

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        AppCard(
          child: Row(
            children: [
              const Icon(Icons.pets_rounded,
                  color: AppColors.primary, size: 28),
              const SizedBox(width: AppSpacing.md12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Orbital Habitat Mascots',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs4),
                    Text(
                      'Cosmic companions that inhabit your station as you hit key milestones.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md16),
        ...RewardsCatalog.companions.map((companion) {
          final isUnlocked = rewards.isCompanionUnlocked(companion.id);
          final isEquipped = rewards.equippedCompanionId == companion.id;
          final currentState = states[companion.id] ?? CompanionAnimState.idle;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md16),
            child: AppCard(
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Companion Canvas Render
                      CompanionView(
                        companionId: companion.id,
                        animState: isUnlocked
                            ? currentState
                            : CompanionAnimState.sleep,
                        size: 96,
                      ),
                      const SizedBox(width: AppSpacing.md16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    companion.name,
                                    style: AppTypography.headingSmall.copyWith(
                                      color: AppColors.darkTextPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isUnlocked
                                        ? AppColors.primary
                                            .withValues(alpha: 0.15)
                                        : AppColors.darkSurfaceMedium,
                                    borderRadius: AppRadii.smBorder,
                                    border: Border.all(
                                      color: isUnlocked
                                          ? AppColors.primary
                                              .withValues(alpha: 0.4)
                                          : AppColors.darkBorder,
                                    ),
                                  ),
                                  child: Text(
                                    companion.species,
                                    style: AppTypography.labelSmall.copyWith(
                                      color: isUnlocked
                                          ? AppColors.primary
                                          : AppColors.darkTextTertiary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs4),
                            Text(
                              companion.tagline,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.darkTextSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm8),
                            Text(
                              companion.unlockCriteria,
                              style: AppTypography.labelSmall.copyWith(
                                color: isUnlocked
                                    ? AppColors.success
                                    : AppColors.darkTextTertiary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (isUnlocked) ...[
                    const Divider(
                        color: AppColors.darkBorderSubtle, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // State toggles
                        Row(
                          children: [
                            _StateChip(
                              label: 'Idle',
                              isSelected:
                                  currentState == CompanionAnimState.idle,
                              onTap: () => onStateChanged(
                                companion.id,
                                CompanionAnimState.idle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _StateChip(
                              label: 'Cheer',
                              isSelected:
                                  currentState == CompanionAnimState.celebrate,
                              onTap: () => onStateChanged(
                                companion.id,
                                CompanionAnimState.celebrate,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _StateChip(
                              label: 'Rest',
                              isSelected:
                                  currentState == CompanionAnimState.sleep,
                              onTap: () => onStateChanged(
                                companion.id,
                                CompanionAnimState.sleep,
                              ),
                            ),
                          ],
                        ),
                        // Equip button
                        TextButton(
                          onPressed: () async {
                            await AppHaptics.lightImpact();
                            if (isEquipped) {
                              await notifier.equipCompanion(null);
                            } else {
                              await notifier.equipCompanion(companion.id);
                            }
                          },
                          child: Text(
                            isEquipped ? 'Station Mascot' : 'Set as Mascot',
                            style: AppTypography.labelMedium.copyWith(
                              color: isEquipped
                                  ? AppColors.primary
                                  : AppColors.darkTextSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.2)
              : AppColors.darkSurfaceMedium,
          borderRadius: AppRadii.smBorder,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.darkBorder,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: isSelected ? AppColors.primary : AppColors.darkTextSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// TAB 4: Titles
// -------------------------------------------------------------
class _TitlesTab extends ConsumerWidget {
  const _TitlesTab({required this.rewards});
  final UserRewardsState rewards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(rewardsProvider.notifier);
    final singularityEarned = ref
            .watch(stonesSnapshotProvider)
            .valueOrNull
            ?.badges[RarityBadgeId.singularityArchitect]
            ?.earned ??
        false;

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        AppCard(
          child: Row(
            children: [
              const Icon(Icons.military_tech_outlined,
                  color: AppColors.primary, size: 28),
              const SizedBox(width: AppSpacing.md12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Honorary Titles',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs4),
                    Text(
                      'Earn badges for specialized accomplishments and equip one beside your profile.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md16),
        ...RewardsCatalog.titles.map((title) {
          final isUnlocked = rewards.isTitleUnlocked(title.id) ||
              (title.id == 'title_singularity_architect' && singularityEarned);
          final isEquipped = rewards.equippedTitleId == title.id;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md12),
            child: AppCard(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.darkSurfaceMedium,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isUnlocked
                            ? AppColors.primary.withValues(alpha: 0.5)
                            : AppColors.darkBorder,
                      ),
                    ),
                    child: Icon(
                      title.icon,
                      color: isUnlocked
                          ? AppColors.primary
                          : AppColors.darkTextTertiary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.title,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        Text(
                          title.criteria,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm8),
                  if (isUnlocked)
                    TextButton(
                      onPressed: () async {
                        await AppHaptics.lightImpact();
                        if (isEquipped) {
                          await notifier.equipTitle(null);
                        } else {
                          await notifier.equipTitle(title.id);
                        }
                      },
                      child: Text(
                        isEquipped ? 'Equipped' : 'Equip',
                        style: AppTypography.labelMedium.copyWith(
                          color: isEquipped
                              ? AppColors.primary
                              : AppColors.darkTextSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.darkTextTertiary,
                      size: 20,
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// -------------------------------------------------------------
// TAB 5: Cosmetic Shop
// -------------------------------------------------------------
class _ShopTab extends ConsumerWidget {
  const _ShopTab({required this.rewards});
  final UserRewardsState rewards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(rewardsProvider.notifier);

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        AppCard(
          child: Row(
            children: [
              const Icon(Icons.palette_outlined,
                  color: AppColors.primary, size: 28),
              const SizedBox(width: AppSpacing.md12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Orbital Cosmetic Shop',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs4),
                    Text(
                      'Spend earned Stardust to unlock custom aura gradients for your dashboard progress ring.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md16),
        ...RewardsCatalog.ringSkins.map((skin) {
          final isUnlocked = rewards.isSkinUnlocked(skin.id);
          final isEquipped = rewards.equippedSkinId == skin.id;
          final canAfford = rewards.stardustBalance >= skin.price;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md16),
            child: AppCard(
              child: Row(
                children: [
                  // Gradient preview ring
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: skin.gradientColors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              skin.gradientColors.first.withValues(alpha: 0.4),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppColors.darkSurface,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                skin.name,
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.darkTextPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (skin.price > 0 && !isUnlocked) ...[
                              const SizedBox(width: AppSpacing.xs4),
                              Text(
                                '• ${skin.price} Stardust',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        Text(
                          skin.description,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm8),
                  if (isEquipped)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: AppRadii.smBorder,
                      ),
                      child: Text(
                        'Active',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else if (isUnlocked)
                    AppButton(
                      text: 'Equip',
                      variant: AppButtonVariant.outline,
                      isFullWidth: false,
                      onPressed: () async {
                        await AppHaptics.lightImpact();
                        await notifier.equipSkin(skin.id);
                      },
                    )
                  else
                    AppButton(
                      text: 'Unlock',
                      isFullWidth: false,
                      onPressed: !canAfford
                          ? null
                          : () async {
                              final success = await notifier.purchaseSkin(skin);
                              if (!context.mounted) return;
                              if (success) {
                                await AppHaptics.mediumImpact();
                                if (!context.mounted) return;
                                AppSnackbar.showSuccess(
                                  context,
                                  'Unlocked and equipped ${skin.name}!',
                                );
                              } else {
                                AppSnackbar.showError(
                                  context,
                                  'Not enough Stardust (${rewards.stardustBalance}/${skin.price})',
                                );
                              }
                            },
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
