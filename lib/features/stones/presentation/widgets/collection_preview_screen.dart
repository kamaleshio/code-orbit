import 'dart:async';

import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_widget.dart';
import 'package:codeorbit/features/stones/presentation/widgets/rarity_badge_emblem.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_detail_screen.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_widget.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Real-data Preview Finale screen displaying the Orbit Gauntlet with actual
/// equipped stones, earned rarity achievement, collection progress, and
/// unlocked/locked stone status in Figma's visual language.
class CollectionPreviewScreen extends ConsumerStatefulWidget {
  const CollectionPreviewScreen({
    this.initialSnapshot,
    this.onShare,
    super.key,
  });

  final ReconciledStonesSnapshot? initialSnapshot;
  final void Function(ReconciledStonesSnapshot snapshot)? onShare;

  static Future<void> show(
    BuildContext context, {
    ReconciledStonesSnapshot? snapshot,
    void Function(ReconciledStonesSnapshot snapshot)? onShare,
  }) async {
    final reduced = MotionPolicy.resolve(context).reduced;
    await Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        transitionDuration: reduced ? Duration.zero : AppMotion.normal,
        reverseTransitionDuration: reduced ? Duration.zero : AppMotion.fast,
        pageBuilder: (_, __, ___) => CollectionPreviewScreen(
          initialSnapshot: snapshot,
          onShare: onShare,
        ),
        transitionsBuilder: (_, animation, __, child) {
          if (reduced) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: AppMotion.figmaEaseOut,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  ConsumerState<CollectionPreviewScreen> createState() =>
      _CollectionPreviewScreenState();
}

class _CollectionPreviewScreenState
    extends ConsumerState<CollectionPreviewScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  MotionPolicy _motionPolicy = const MotionPolicy(reduced: false);

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  void _syncMotion() {
    final scoped = MotionPolicy.resolve(context);
    final userReduce = ref.read(userProfileProvider).reduceMotion;
    _motionPolicy = MotionPolicy(reduced: scoped.reduced || userReduce);
    if (_motionPolicy.allowContinuousAnimation) {
      if (!_ambientController.isAnimating) {
        _ambientController.repeat();
      }
    } else if (_ambientController.isAnimating) {
      _ambientController.stop();
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  BadgeEvaluation? _highestEarnedBadge(ReconciledStonesSnapshot snap) {
    const order = [
      RarityBadgeId.singularityArchitect,
      RarityBadgeId.fullStack,
      RarityBadgeId.tripleStack,
      RarityBadgeId.singleStone,
    ];
    for (final id in order) {
      final badge = snap.badges[id];
      if (badge != null && badge.earned) return badge;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(userProfileProvider.select((p) => p.reduceMotion));
    _syncMotion();
    final liveAsync = ref.watch(stonesSnapshotProvider);
    final snapshot = liveAsync.valueOrNull ?? widget.initialSnapshot;

    if (snapshot == null) {
      return Scaffold(
        backgroundColor: AppColors.darkBackground,
        appBar: AppBar(
          backgroundColor: AppColors.darkBackground,
          title: const Text('Collection Preview'),
        ),
        body: const Center(
          child: OrbitLoader(
            size: 48,
            message: 'Loading collection preview...',
          ),
        ),
      );
    }

    final equippedIds = <StoneId>{
      for (final entry in snapshot.stones.entries)
        if (entry.value.isEquipped) entry.key,
    };
    final unlockedStones = StoneCatalog.all
        .map((def) => snapshot.stones[def.stoneId]!)
        .where((s) => s.evaluation.unlocked)
        .toList();
    final lockedStones = StoneCatalog.all
        .map((def) => snapshot.stones[def.stoneId]!)
        .where((s) => !s.evaluation.unlocked)
        .toList();

    final highestBadge = _highestEarnedBadge(snapshot);
    final badgeAccent = highestBadge != null
        ? RarityBadgeEmblem.colorFor(highestBadge.badgeId)
        : AppColors.darkTextTertiary;
    final completionRatio = snapshot.unlockedCount / 6.0;
    final isFullActive =
        equippedIds.length == 6 && snapshot.deployCompletedAt != null;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.darkTextPrimary,
          tooltip: 'Back to Collection',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Orbit Finale Preview',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.darkTextPrimary,
          ),
        ),
        actions: [
          if (widget.onShare != null)
            IconButton(
              icon: const Icon(Icons.ios_share_rounded, size: 20),
              color: AppColors.primary,
              tooltip: 'Share Showcase',
              onPressed: () => widget.onShare!(snapshot),
            ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg20,
              AppSpacing.md12,
              AppSpacing.lg20,
              AppSpacing.xl28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Live Orbit Gauntlet Stage Card
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF18191D),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isFullActive || equippedIds.isNotEmpty
                          ? const Color(0xFF5F4A45)
                          : AppColors.darkBorderSubtle,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(15, 12, 15, 4),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Orbit Gauntlet',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkTextPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isFullActive
                                    ? const Color(0xFF453921)
                                    : const Color(0xFF22262E),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                isFullActive
                                    ? 'FULL STACK ACTIVE'
                                    : '${equippedIds.length} / 6 EQUIPPED',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                  color: isFullActive
                                      ? AppColors.primary
                                      : AppColors.darkTextTertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 224,
                        child: AnimatedBuilder(
                          animation: _ambientController,
                          builder: (_, __) => ExoHandWidget(
                            equippedStones: equippedIds,
                            stoneStates: snapshot.stones,
                            motionPolicy: _motionPolicy,
                            animationPhase: _ambientController.value,
                            coreFusionProgress:
                                snapshot.deployCompletedAt != null ? 0.85 : 0.0,
                            isPreviewMode: snapshot.unlockedCount == 6,
                            onSocketTap: (stone) {
                              unawaited(
                                StoneDetailScreen.show(
                                  context,
                                  stoneId: stone.evaluation.stoneId,
                                  snapshot: snapshot,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Container(
                        color: const Color(0xFF1B2228),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${equippedIds.length} / 6 slotted',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.darkTextPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${snapshot.unlockedCount} / 6 unlocked',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md12),

                // 2. Current Rarity Achievement & Completion Card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          RarityBadgeEmblem(
                            badgeId: highestBadge?.badgeId ??
                                RarityBadgeId.singleStone,
                            earned: highestBadge != null,
                            reduceMotion: _motionPolicy.reduced,
                            size: 28,
                          ),
                          const SizedBox(width: AppSpacing.md12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Current Rarity Achievement',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.darkTextTertiary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  highestBadge?.badgeId.title ?? 'Unranked',
                                  style: AppTypography.headingSmall.copyWith(
                                    color: highestBadge != null
                                        ? badgeAccent
                                        : AppColors.darkTextPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${(completionRatio * 100).round()}%',
                            style: AppTypography.headingSmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm8),
                      Text(
                        highestBadge?.badgeId.criteria ??
                            'Unlock your first Stone to earn the Single Stone badge.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md12),
                      ClipRRect(
                        borderRadius: AppRadii.fullBorder,
                        child: LinearProgressIndicator(
                          value: completionRatio.clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor: const Color(0xFF303640),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md16),

                // 3. Unlocked Stones Section
                Text(
                  'Unlocked Stones (${unlockedStones.length})',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                if (unlockedStones.isEmpty)
                  const AppCard(
                    child: Text(
                      'No stones unlocked yet. Progress toward any of the 6 stones below to slot them on your Orbit Gauntlet.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                  )
                else
                  for (final s in unlockedStones) ...[
                    _PreviewStoneRow(
                      stoneState: s,
                      onTap: () => StoneDetailScreen.show(
                        context,
                        stoneId: s.evaluation.stoneId,
                        snapshot: snapshot,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                  ],

                const SizedBox(height: AppSpacing.md12),

                // 4. Locked Stones Section
                Text(
                  'Locked Stones (${lockedStones.length})',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                if (lockedStones.isEmpty)
                  const AppCard(
                    child: Text(
                      'All six stones have been unlocked!',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  for (final s in lockedStones) ...[
                    _PreviewStoneRow(
                      stoneState: s,
                      onTap: () => StoneDetailScreen.show(
                        context,
                        stoneId: s.evaluation.stoneId,
                        snapshot: snapshot,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                  ],

                const SizedBox(height: AppSpacing.md16),
                if (widget.onShare != null) ...[
                  AppButton(
                    text: 'Share Showcase',
                    variant: AppButtonVariant.outlined,
                    icon: Icons.ios_share_rounded,
                    onPressed: () => widget.onShare!(snapshot),
                  ),
                  const SizedBox(height: AppSpacing.sm8),
                ],
                AppButton(
                  text: 'Back to Collection',
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewStoneRow extends StatelessWidget {
  const _PreviewStoneRow({
    required this.stoneState,
    required this.onTap,
  });

  final ReconciledStoneState stoneState;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final eval = stoneState.evaluation;
    final def = eval.definition;
    final unlocked = eval.unlocked;
    final equipped = stoneState.isEquipped;
    final visual = !unlocked
        ? StoneVisualState.locked
        : (equipped ? StoneVisualState.equipped : StoneVisualState.unlocked);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderColor: unlocked
          ? def.color.withValues(alpha: 0.55)
          : AppColors.darkBorderSubtle,
      child: Row(
        children: [
          StoneWidget(
            definition: def,
            stage: stoneState.displayStage,
            visualState: visual,
            size: 32,
          ),
          const SizedBox(width: AppSpacing.md12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  def.name,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unlocked
                      ? (equipped
                          ? 'Equipped · ${def.socketLabel}'
                          : 'Unlocked · Ready to equip')
                      : '${eval.progressLabel} · ${(eval.progress * 100).round()}%',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12,
                    color: equipped
                        ? AppColors.primary
                        : AppColors.darkTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.darkTextTertiary,
            size: 20,
          ),
        ],
      ),
    );
  }
}
