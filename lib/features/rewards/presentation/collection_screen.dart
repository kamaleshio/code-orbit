import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:codeorbit/features/rewards/presentation/widgets/companion_view.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stones_tab.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CollectionScreen extends ConsumerStatefulWidget {
  const CollectionScreen({
    this.initialTabIndex = 0,
    super.key,
  });

  final int initialTabIndex;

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

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex.clamp(0, _tabs.length - 1);
  }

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
              // Figma Collection Header (46:622: 27px Bold Stellar Collection + Stardust pill)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg20,
                  20,
                  AppSpacing.lg20,
                  10,
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Stellar Collection',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: ['NotoSansTamil'],
                          fontSize: 27,
                          height: 34 / 27,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1.0,
                          color: AppColors.darkTextPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.goldPillBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            FigmaAssets.rewardStar,
                            width: 13,
                            height: 13,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${rewards.stardustBalance} Stardust',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 4-Tab Underline Strip matching Figma 46:831 (200ms easeOut dissolve)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg20),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.darkBorderSubtle),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(_tabs.length, (i) {
                    final isSelected = _selectedIndex == i;
                    return Flexible(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (_selectedIndex != i) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedIndex = i);
                          }
                        },
                        child: AnimatedContainer(
                          duration: reduceMotion
                              ? Duration.zero
                              : AppMotion.subTabDissolve,
                          curve: AppMotion.figmaEaseOut,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: isSelected
                                    ? const Color(0xFFF8D754)
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _tabs[i],
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                height: 18 / 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.darkTextTertiary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              // Dissolving Tab Body (200ms easeOut per Figma — opaque background prevents crossfade ghosting)
              Expanded(
                child: AnimatedSwitcher(
                  duration:
                      reduceMotion ? Duration.zero : AppMotion.subTabDissolve,
                  switchInCurve: AppMotion.figmaEaseOut,
                  switchOutCurve: AppMotion.figmaEaseOut,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: ColoredBox(
                      color: AppColors.darkBackground,
                      child: child,
                    ),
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
    final l10n = AppLocalizations.of(context);

    return OrbitPullRefreshView(
      onRefresh: () async {
        final res =
            await ref.read(syncCoordinatorProvider).refreshAllAndCheckStatus();
        if (!context.mounted) return;
        if (!res.success) {
          AppSnackbar.showError(
            context,
            res.errorMessage ??
                (l10n?.refreshFailedRetry ??
                    'Sync failed. Please check your connection and retry.'),
            actionLabel: l10n?.retryAction ?? 'Retry',
            onAction: () =>
                ref.read(syncCoordinatorProvider).refreshAllAndCheckStatus(),
          );
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg20,
          10,
          AppSpacing.lg20,
          28,
        ),
        children: [
          if (!profile.starMapExplainerDismissed) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.goldSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.goldBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        FigmaAssets.compassIcon,
                        width: 17,
                        height: 17,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Algorithmic Star Map',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: ['NotoSansTamil'],
                            fontSize: 15,
                            height: 19 / 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                      ),
                      Tooltip(
                        message: 'Dismiss explainer',
                        child: InkWell(
                          onTap: () => ref
                              .read(userProfileProvider.notifier)
                              .dismissStarMapExplainer(),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 3),
                            child: SvgPicture.asset(
                              FigmaAssets.dismissIcon,
                              width: 15,
                              height: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Solve problems to light up stars in each topic.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: ['NotoSansTamil'],
                      fontSize: 12,
                      height: 17 / 12,
                      color: Color(0xFFC8C3B2),
                    ),
                  ),
                  const SizedBox(height: 9),
                  const SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        _ThresholdPair(label: 'Novice', count: '5'),
                        _ThresholdPair(label: 'Apprentice', count: '10'),
                        _ThresholdPair(label: 'Adept', count: '25'),
                        _ThresholdPair(label: 'Master', count: '50'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 11),
          ],
          ...RewardsCatalog.constellations.map((c) {
            final count = rewards.topicCounts[c.topicKey] ?? 0;
            final tier = c.currentTier(count);
            final glyphAsset = switch (c.topicKey) {
              'Array' => FigmaAssets.arrayGlyph,
              'String' => FigmaAssets.stringGlyph,
              'Two Pointers' => FigmaAssets.twoPointersGlyph,
              _ => null,
            };

            return Container(
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.darkBorderSubtle),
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
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Center(
                          child: glyphAsset != null
                              ? SvgPicture.asset(
                                  glyphAsset,
                                  width: 19,
                                  height: 19,
                                )
                              : Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 18,
                                  color: c.primaryColor,
                                ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.topicKey,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16,
                                height: 20 / 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              c.displayName,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                height: 16 / 12,
                                color: AppColors.darkTextTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: tier != null
                              ? c.primaryColor.withValues(alpha: 0.18)
                              : const Color(0xFF22262E),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tier != null ? tier.displayName : 'Dormant',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            height: 16 / 11,
                            color: tier != null
                                ? c.primaryColor
                                : AppColors.darkTextTertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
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
      ),
    );
  }
}

class _ThresholdPair extends StatelessWidget {
  const _ThresholdPair({required this.label, required this.count});

  final String label;
  final String count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Color(0xFFC8C3B2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          count,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Wrap(
                spacing: 5,
                runSpacing: 4,
                children: List.generate(totalStars, (index) {
                  final isLit = count >= (index + 1) * 3;
                  return SvgPicture.asset(
                    isLit ? FigmaAssets.starLit : FigmaAssets.starUnlit,
                    width: 16,
                    height: 16,
                  );
                }),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$litStars / $totalStars stars lit',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                height: 16 / 12,
                color: AppColors.darkTextTertiary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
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
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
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
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: AppColors.darkTextTertiary,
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
// TAB 3: Titles (Figma 46:1397 Grouped Earned & Locked Sections)
// -------------------------------------------------------------
class _TitlesTab extends ConsumerWidget {
  const _TitlesTab({required this.rewards});
  final UserRewardsState rewards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(rewardsProvider.notifier);
    final l10n = AppLocalizations.of(context);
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

    return OrbitPullRefreshView(
      onRefresh: () async {
        final res =
            await ref.read(syncCoordinatorProvider).refreshAllAndCheckStatus();
        if (!context.mounted) return;
        if (!res.success) {
          AppSnackbar.showError(
            context,
            res.errorMessage ??
                (l10n?.refreshFailedRetry ??
                    'Sync failed. Please check your connection and retry.'),
            actionLabel: l10n?.retryAction ?? 'Retry',
            onAction: () =>
                ref.read(syncCoordinatorProvider).refreshAllAndCheckStatus(),
          );
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg20,
          10,
          AppSpacing.lg20,
          28,
        ),
        children: [
          // Warm Gold Intro Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.goldSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.goldBorder),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF35301B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SvgPicture.asset(
                    FigmaAssets.honoraryTitleMedal,
                    width: 25,
                    height: 25,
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
                          fontSize: 21,
                          height: 25 / 21,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.32,
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Earn titles for milestones and equip one on your profile.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          height: 17 / 12,
                          color: Color(0xFFC8C3B2),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (earnedTitles.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Earned',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                height: 21 / 16,
                fontWeight: FontWeight.w600,
                color: AppColors.darkTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.darkBorderSubtle),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < earnedTitles.length; i++) ...[
                    if (i > 0)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.darkBorderSubtle,
                      ),
                    _buildTitleRow(
                      title: earnedTitles[i],
                      isUnlocked: true,
                      isEquipped: rewards.equippedTitleId == earnedTitles[i].id,
                      onEquipTap: () async {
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
            const SizedBox(height: 16),
            const Text(
              'Locked',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                height: 21 / 16,
                fontWeight: FontWeight.w600,
                color: AppColors.darkTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.darkBorderSubtle),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < lockedTitles.length; i++) ...[
                    if (i > 0)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.darkBorderSubtle,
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
      ),
    );
  }

  Widget _buildTitleRow({
    required OrbitTitle title,
    required bool isUnlocked,
    required bool isEquipped,
    required VoidCallback? onEquipTap,
  }) {
    final svgGlyph = switch (title.id) {
      'title_pioneer' => FigmaAssets.titleOrbitalPioneer,
      'title_ascending' => FigmaAssets.titleAscendingOrbit,
      'title_solar_flare' => FigmaAssets.titleSolarFlare,
      'title_night_owl' => FigmaAssets.titleNightOwl,
      'title_gravity' => FigmaAssets.titleGravityDefier,
      'title_weaver' => FigmaAssets.titleConstellationWeaver,
      _ => null,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: isUnlocked
                  ? const Color(0xFF332D1B)
                  : AppColors.darkSurfaceHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: svgGlyph != null
                ? SvgPicture.asset(
                    svgGlyph,
                    width: 20,
                    height: 20,
                  )
                : Icon(
                    title.icon,
                    color: isUnlocked
                        ? AppColors.primary
                        : AppColors.darkTextTertiary,
                    size: 20,
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    height: 18 / 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title.criteria,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    height: 16 / 11.5,
                    color: AppColors.darkTextTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isUnlocked)
            InkWell(
              onTap: onEquipTap,
              borderRadius: BorderRadius.circular(9),
              child: Container(
                height: 38,
                constraints: const BoxConstraints(minWidth: 64),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      isEquipped ? AppColors.primary : const Color(0xFF2B281A),
                  borderRadius: BorderRadius.circular(9),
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
                    fontWeight: FontWeight.w600,
                    color: isEquipped
                        ? const Color(0xFF19170E)
                        : AppColors.primary,
                  ),
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 64, minHeight: 38),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      FigmaAssets.titleLockStatus,
                      width: 14,
                      height: 14,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Locked',
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.darkTextTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// TAB 4: Companions (Figma 46:1547 Violet Mascot Showcase + Locked List)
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
    final l10n = AppLocalizations.of(context);

    final unlocked = <OrbitCompanion>[];
    final locked = <OrbitCompanion>[];
    for (final c in RewardsCatalog.companions) {
      if (rewards.isCompanionUnlocked(c.id)) {
        unlocked.add(c);
      } else {
        locked.add(c);
      }
    }

    return OrbitPullRefreshView(
      onRefresh: () async {
        final res =
            await ref.read(syncCoordinatorProvider).refreshAllAndCheckStatus();
        if (!context.mounted) return;
        if (!res.success) {
          AppSnackbar.showError(
            context,
            res.errorMessage ??
                (l10n?.refreshFailedRetry ??
                    'Sync failed. Please check your connection and retry.'),
            actionLabel: l10n?.retryAction ?? 'Retry',
            onAction: () =>
                ref.read(syncCoordinatorProvider).refreshAllAndCheckStatus(),
          );
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg20,
          10,
          AppSpacing.lg20,
          28,
        ),
        children: [
          const Text(
            'Orbital Habitat Mascots',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              height: 27 / 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.45,
              color: AppColors.darkTextPrimary,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Meet the cosmic companions you unlock by reaching practice milestones.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              height: 18 / 13,
              color: AppColors.darkTextTertiary,
            ),
          ),
          const SizedBox(height: 16),

          // Featured / Unlocked Mascots (Horizontal Showcase)
          ...unlocked.map((companion) {
            final isEquipped = rewards.equippedCompanionId == companion.id;
            final currentState =
                states[companion.id] ?? CompanionAnimState.idle;
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: const Color(0xFF211F2F),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF413757)),
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF23362D),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SvgPicture.asset(
                                    FigmaAssets.companionUnlockedCheck,
                                    width: 12,
                                    height: 12,
                                  ),
                                  const SizedBox(width: 5),
                                  const Text(
                                    'Unlocked',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 10,
                                      height: 13 / 10,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF80DDAD),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              companion.name,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 23,
                                height: 28 / 23,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.45,
                                color: AppColors.darkTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              companion.species,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                height: 16 / 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFC5B8FF),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              companion.tagline,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                height: 16 / 12,
                                color: Color(0xFFC4C0D0),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      CompanionView(
                        companionId: companion.id,
                        animState: currentState,
                        size: 122,
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B283B),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          FigmaAssets.companionMilestoneIcon,
                          width: 15,
                          height: 15,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            companion.unlockCriteria,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              height: 15 / 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFDBD1FF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF191824),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF3B3450)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CompanionSegmentBtn(
                              label: 'Idle',
                              isSelected:
                                  currentState == CompanionAnimState.idle,
                              onTap: () => onStateChanged(
                                companion.id,
                                CompanionAnimState.idle,
                              ),
                            ),
                            _CompanionSegmentBtn(
                              label: 'Cheer',
                              isSelected:
                                  currentState == CompanionAnimState.celebrate,
                              onTap: () => onStateChanged(
                                companion.id,
                                CompanionAnimState.celebrate,
                              ),
                            ),
                            _CompanionSegmentBtn(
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
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () async {
                          if (isEquipped) {
                            await notifier.equipCompanion(null);
                          } else {
                            await notifier.equipCompanion(companion.id);
                          }
                        },
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 11),
                          decoration: BoxDecoration(
                            color: isEquipped
                                ? const Color(0xFF393050)
                                : AppColors.primary,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            isEquipped ? 'Mascot Active' : 'Set as mascot',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w700,
                              color: isEquipped
                                  ? const Color(0xFFE2D9FF)
                                  : const Color(0xFF201A09),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

          if (locked.isNotEmpty) ...[
            Row(
              children: [
                SvgPicture.asset(
                  FigmaAssets.companionLockedSectionIcon,
                  width: 16,
                  height: 16,
                ),
                const SizedBox(width: 7),
                const Text(
                  'Locked companions',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    height: 21 / 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.darkBorderSubtle),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < locked.length; i++) ...[
                    if (i > 0)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.darkBorderSubtle,
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          CompanionView(
                            companionId: locked[i].id,
                            animState: CompanionAnimState.sleep,
                            size: 60,
                            showHabitatRings: false,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      locked[i].name,
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 15,
                                        height: 19 / 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.darkTextPrimary,
                                      ),
                                    ),
                                    Text(
                                      locked[i].species,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11,
                                        height: 15 / 11,
                                        fontWeight: FontWeight.w500,
                                        color: switch (locked[i].id) {
                                          'companion_fox' =>
                                            const Color(0xFFFFBE88),
                                          'companion_owl' =>
                                            const Color(0xFFA4C9F9),
                                          _ => const Color(0xFFCDBAF8),
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  locked[i].tagline,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    height: 16 / 12,
                                    color: Color(0xFFB0B3B7),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    SvgPicture.asset(
                                      FigmaAssets
                                          .companionUnlockRequirementIcon,
                                      width: 13,
                                      height: 13,
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        locked[i].unlockCriteria,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 11,
                                          height: 15 / 11,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFFB8BBC0),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF393050) : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            height: 15 / 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color:
                isSelected ? const Color(0xFFE2D9FF) : const Color(0xFFB0ABB9),
          ),
        ),
      ),
    );
  }
}
