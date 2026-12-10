import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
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

class _CollectionScreenState extends ConsumerState<CollectionScreen> {
  static const _tabs = [
    'Constellations',
    'Stones',
    'Titles',
    'Companions',
  ];

  int _selectedIndex = 0;

  final Map<String, CompanionAnimState> _companionStates = {
    'companion_fox': CompanionAnimState.idle,
    'companion_owl': CompanionAnimState.idle,
    'companion_bear': CompanionAnimState.idle,
    'companion_dragon': CompanionAnimState.idle,
  };

  @override
  Widget build(BuildContext context) {
    final rewards = ref.watch(rewardsProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            children: [
              // Figma Collection Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg20,
                  12,
                  AppSpacing.lg20,
                  10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 33,
                      height: 33,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2B2818),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Center(
                        child: OrbitLogo(size: 22),
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'Stellar Collection',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: AppColors.darkTextPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.goldPillBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.goldBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            size: 13,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${rewards.stardustBalance} Stardust',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 4-Tab Underline Strip matching Figma (200ms easeOut dissolve)
              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.darkBorderSubtle),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: List.generate(_tabs.length, (i) {
                      final isSelected = _selectedIndex == i;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (_selectedIndex != i) {
                            setState(() => _selectedIndex = i);
                          }
                        },
                        child: AnimatedContainer(
                          duration: reduceMotion
                              ? Duration.zero
                              : AppMotion.subTabDissolve,
                          curve: AppMotion.figmaEaseOut,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: isSelected
                                    ? AppColors.primaryVariant
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                          child: Text(
                            _tabs[i],
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.primaryVariant
                                  : AppColors.darkTextTertiary,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),

              // Dissolving Tab Body (200ms easeOut per Figma)
              Expanded(
                child: AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : AppMotion.subTabDissolve,
                  switchInCurve: AppMotion.figmaEaseOut,
                  switchOutCurve: AppMotion.figmaEaseOut,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: child,
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_selectedIndex),
                    child: switch (_selectedIndex) {
                      0 => _ConstellationsTab(rewards: rewards),
                      1 => const StonesTab(),
                      2 => _TitlesTab(rewards: rewards),
                      _ => _CompanionsTab(
                          rewards: rewards,
                          states: _companionStates,
                          onStateChanged: (id, state) {
                            setState(() => _companionStates[id] = state);
                          },
                        ),
                    },
                  ),
                ),
              ),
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
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg20,
        16,
        AppSpacing.lg20,
        28,
      ),
      children: [
        if (!profile.starMapExplainerDismissed) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.goldSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.goldBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.goldTileBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.explore_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Algorithmic Star Map',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Topic stars light up automatically as you solve real problems. Novice (5), Apprentice (10), Adept (25), Master (50).',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          height: 1.4,
                          color: Color(0xFFC2AF78),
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
          const SizedBox(height: 16),
        ],
        ...RewardsCatalog.constellations.map((c) {
          final count = rewards.topicCounts[c.topicKey] ?? 0;
          final tier = c.currentTier(count);

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.darkSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.darkBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 35,
                      height: 35,
                      decoration: BoxDecoration(
                        color: c.primaryColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 18,
                        color: c.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${c.topicKey} • ${c.displayName}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: tier != null
                            ? c.primaryColor.withValues(alpha: 0.15)
                            : const Color(0xFF22262E),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: tier != null
                              ? c.primaryColor.withValues(alpha: 0.45)
                              : AppColors.darkBorder,
                        ),
                      ),
                      child: Text(
                        tier != null ? tier.displayName : 'Dormant',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: tier != null
                              ? c.primaryColor
                              : AppColors.darkTextTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  c.mythology,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.darkTextSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 12),
                _ConstellationProgressDisplay(
                  constellation: c,
                  count: count,
                ),
              ],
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
            color: const Color(0xFF15181C),
            borderRadius: BorderRadius.circular(10),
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
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: const Color(0xFF303640),
            valueColor:
                AlwaysStoppedAnimation<Color>(constellation.primaryColor),
          ),
        ),
        const SizedBox(height: 8),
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
// TAB 3: Titles (Figma Grouped Earned & Locked Sections)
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

    final earnedTitles = <OrbitTitle>[];
    final lockedTitles = <OrbitTitle>[];
    for (final title in RewardsCatalog.titles) {
      final isUnlocked = rewards.isTitleUnlocked(title.id) ||
          (title.id == 'title_singularity_architect' && singularityEarned);
      if (isUnlocked) {
        earnedTitles.add(title);
      } else {
        lockedTitles.add(title);
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg20,
        16,
        AppSpacing.lg20,
        28,
      ),
      children: [
        // Warm Gold Intro Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.goldSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.goldBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.goldTileBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.military_tech_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Honorary Titles',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Earn badges for specialized accomplishments and equip one beside your profile.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFFC2AF78),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (earnedTitles.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text(
            'Earned',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.darkSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.darkBorder),
            ),
            child: Column(
              children: [
                for (var i = 0; i < earnedTitles.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      color: AppColors.darkBorderSubtle,
                      indent: 16,
                      endIndent: 16,
                    ),
                  _buildTitleRow(
                    title: earnedTitles[i],
                    isUnlocked: true,
                    isEquipped:
                        rewards.equippedTitleId == earnedTitles[i].id,
                    onEquipTap: () async {
                      await AppHaptics.lightImpact();
                      if (rewards.equippedTitleId == earnedTitles[i].id) {
                        await notifier.equipTitle(null);
                      } else {
                        await notifier.equipTitle(earnedTitles[i].id);
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
        if (lockedTitles.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text(
            'Locked',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.darkSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.darkBorder),
            ),
            child: Column(
              children: [
                for (var i = 0; i < lockedTitles.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      color: AppColors.darkBorderSubtle,
                      indent: 16,
                      endIndent: 16,
                    ),
                  _buildTitleRow(
                    title: lockedTitles[i],
                    isUnlocked: false,
                    isEquipped: false,
                    onEquipTap: null,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTitleRow({
    required OrbitTitle title,
    required bool isUnlocked,
    required bool isEquipped,
    required VoidCallback? onEquipTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isUnlocked
                  ? AppColors.goldTileBg
                  : const Color(0xFF22262E),
              shape: BoxShape.circle,
              border: Border.all(
                color: isUnlocked
                    ? AppColors.goldBorder
                    : AppColors.darkBorder,
              ),
            ),
            child: Icon(
              title.icon,
              color:
                  isUnlocked ? AppColors.primary : AppColors.darkTextTertiary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title.criteria,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.darkTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isUnlocked)
            InkWell(
              onTap: onEquipTap,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isEquipped
                      ? AppColors.primary
                      : const Color(0xFF2B281A),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isEquipped
                        ? AppColors.primary
                        : const Color(0xFF534727),
                  ),
                ),
                child: Text(
                  isEquipped ? 'Equipped' : 'Equip',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isEquipped
                        ? const Color(0xFF19170E)
                        : AppColors.primary,
                  ),
                ),
              ),
            )
          else
            const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.darkTextTertiary,
              size: 18,
            ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// TAB 4: Companions (Figma Violet Mascot Showcase + Locked List)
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

    final unlocked = <OrbitCompanion>[];
    final locked = <OrbitCompanion>[];
    for (final c in RewardsCatalog.companions) {
      if (rewards.isCompanionUnlocked(c.id)) {
        unlocked.add(c);
      } else {
        locked.add(c);
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg20,
        16,
        AppSpacing.lg20,
        28,
      ),
      children: [
        // Featured / Unlocked Mascots
        ...unlocked.map((companion) {
          final isEquipped = rewards.equippedCompanionId == companion.id;
          final currentState = states[companion.id] ?? CompanionAnimState.idle;
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF211F2F),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF413757)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF23362D),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Unlocked',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF80DDAD),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D263E),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        companion.species,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFC3B7E8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                CompanionView(
                  companionId: companion.id,
                  animState: currentState,
                  size: 100,
                ),
                const SizedBox(height: 10),
                Text(
                  companion.name,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  companion.tagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFFB5AECB),
                  ),
                ),
                const SizedBox(height: 14),
                // Segmented Idle / Cheer / Rest Pill
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF191824),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _CompanionSegmentBtn(
                          label: 'Idle',
                          isSelected: currentState == CompanionAnimState.idle,
                          onTap: () => onStateChanged(
                            companion.id,
                            CompanionAnimState.idle,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _CompanionSegmentBtn(
                          label: 'Cheer',
                          isSelected:
                              currentState == CompanionAnimState.celebrate,
                          onTap: () => onStateChanged(
                            companion.id,
                            CompanionAnimState.celebrate,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _CompanionSegmentBtn(
                          label: 'Rest',
                          isSelected: currentState == CompanionAnimState.sleep,
                          onTap: () => onStateChanged(
                            companion.id,
                            CompanionAnimState.sleep,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton(
                    onPressed: () async {
                      await AppHaptics.lightImpact();
                      if (isEquipped) {
                        await notifier.equipCompanion(null);
                      } else {
                        await notifier.equipCompanion(companion.id);
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: isEquipped
                          ? const Color(0xFF393050)
                          : AppColors.primary,
                      foregroundColor: isEquipped
                          ? AppColors.darkTextPrimary
                          : const Color(0xFF19170E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isEquipped ? 'Station Mascot (Tap to unequip)' : 'Set as mascot',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),

        if (locked.isNotEmpty) ...[
          const SizedBox(height: 4),
          const Text(
            'Locked companions',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.darkSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.darkBorder),
            ),
            child: Column(
              children: [
                for (var i = 0; i < locked.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      color: AppColors.darkBorderSubtle,
                      indent: 16,
                      endIndent: 16,
                    ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CompanionView(
                          companionId: locked[i].id,
                          animState: CompanionAnimState.sleep,
                          size: 62,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                locked[i].name,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                locked[i].unlockCriteria,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  color: AppColors.darkTextTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 18,
                          color: AppColors.darkTextTertiary,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CompanionSegmentBtn extends StatelessWidget {
  const _CompanionSegmentBtn({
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
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF393050) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? AppColors.darkTextPrimary
                  : AppColors.darkTextTertiary,
            ),
          ),
        ),
      ),
    );
  }
}
