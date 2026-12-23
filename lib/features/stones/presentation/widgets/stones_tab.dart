import 'dart:async';

import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/app_state_view.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/services/stone_animation_coordinator.dart';
import 'package:codeorbit/features/stones/presentation/widgets/collection_preview_screen.dart';
import 'package:codeorbit/features/stones/presentation/widgets/deploy_finale_overlay.dart';
import 'package:codeorbit/features/stones/presentation/widgets/deploy_hold_button.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_showcase.dart';
import 'package:codeorbit/features/stones/presentation/widgets/production_trial_card.dart';
import 'package:codeorbit/features/stones/presentation/widgets/rarity_badge_emblem.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_detail_screen.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_share_card.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_unlock_overlay.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_widget.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Collection > Stones tab showing Exo-Hand header, 2x3 Stone grid, and Rarity Badge row.
class StonesTab extends ConsumerStatefulWidget {
  const StonesTab({super.key});

  @override
  ConsumerState<StonesTab> createState() => _StonesTabState();
}

class _StonesTabState extends ConsumerState<StonesTab> {
  final _queuePlayer = StoneAnimationQueuePlayer();
  final _stonesGridKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final snapshotAsync = ref.watch(stonesSnapshotProvider);

    return snapshotAsync.when(
      loading: () => const CollectionFullSkeleton(),
      error: (_, __) => OrbitPullRefreshView(
        onRefresh: () => ref.refresh(stonesSnapshotProvider.future),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: AppStateView(
                kind: AppStateKind.unexpected,
                title: 'Unable to evaluate Stones',
                message:
                    'Pull down to refresh or tap Retry to recalculate your collection progress.',
                onAction: () => ref.invalidate(stonesSnapshotProvider),
              ),
            ),
          ),
        ),
      ),
      data: (snapshot) {
        final profile = ref.watch(userProfileProvider);
        final reduceMotion = profile.reduceMotion ||
            (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
        final canDeploy = snapshot.unlockedCount == 6;

        void openShare({
          required String title,
          DateTime? achievedAt,
          Color accentColor = AppColors.primary,
        }) {
          unawaited(
            StoneShareSheet.show(
              context,
              snapshot: snapshot,
              achievementTitle: title,
              achievedAt: achievedAt,
              displayName: profile.displayName,
              accentColor: accentColor,
            ),
          );
        }

        if (snapshot.pendingAnimations.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              unawaited(
                _queuePlayer.consumeQueue(
                  context,
                  ref,
                  snapshot.pendingAnimations,
                  onShareStone: (eval) => openShare(
                    title: eval.definition.name,
                    achievedAt: snapshot.stones[eval.stoneId]?.unlockedAt ??
                        DateTime.now(),
                    accentColor: eval.definition.color,
                  ),
                ),
              );
            }
          });
        }

        final stoneList = StoneCatalog.all
            .map((def) => snapshot.stones[def.stoneId]!)
            .toList();

        void openDetail(ReconciledStoneState stoneState) {
          unawaited(
            StoneDetailScreen.show(
              context,
              stoneId: stoneState.evaluation.stoneId,
              snapshot: snapshot,
              onToggleEquip: (stoneId, {required bool equip}) =>
                  ref.read(stonesActionControllerProvider).setStoneEquipped(
                        stoneId,
                        equipped: equip,
                      ),
              onReplayAnimation: (selected) {
                Navigator.of(context).pop();
                StoneUnlockOverlay.show(
                  context,
                  evaluation: selected.evaluation,
                  onShare: () => openShare(
                    title: selected.evaluation.definition.name,
                    achievedAt: selected.unlockedAt,
                    accentColor: selected.evaluation.definition.color,
                  ),
                );
              },
              onShareStone: (selected) => openShare(
                title: selected.evaluation.definition.name,
                achievedAt: selected.unlockedAt,
                accentColor: selected.evaluation.definition.color,
              ),
            ),
          );
        }

        final String defaultShareTitle;
        final DateTime? defaultShareDate;
        if (snapshot.badges[RarityBadgeId.singularityArchitect]?.earned ??
            false) {
          defaultShareTitle = 'Singularity Architect';
          defaultShareDate = snapshot.deployCompletedAt;
        } else if (snapshot.deployCompletedAt != null) {
          defaultShareTitle = 'Full Stack';
          defaultShareDate = snapshot.deployCompletedAt;
        } else {
          defaultShareTitle = 'Exo-Hand Showcase';
          defaultShareDate = null;
        }

        void openPreviewFinale() {
          unawaited(
            CollectionPreviewScreen.show(
              context,
              snapshot: snapshot,
              onShare: (liveSnap) => openShare(
                title: defaultShareTitle,
                achievedAt: defaultShareDate,
              ),
            ),
          );
        }

        final l10n = AppLocalizations.of(context);
        return OrbitPullRefreshView(
          onRefresh: () async {
            final res = await ref
                .read(syncCoordinatorProvider)
                .refreshAllAndCheckStatus();
            if (!context.mounted) return;
            if (!res.success) {
              AppSnackbar.showError(
                context,
                res.errorMessage ??
                    (l10n?.refreshFailedRetry ??
                        'Sync failed. Please check your connection and retry.'),
                actionLabel: l10n?.retryAction ?? 'Retry',
                onAction: () => ref
                    .read(syncCoordinatorProvider)
                    .refreshAllAndCheckStatus(),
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
              ExoHandShowcase(
                snapshot: snapshot,
                reduceMotion: reduceMotion,
                onSocketTap: openDetail,
                onPreviewTap: openPreviewFinale,
                onShareTap: () => openShare(
                  title: defaultShareTitle,
                  achievedAt: defaultShareDate,
                ),
                showDeployButton: canDeploy,
                deployActionWidget: canDeploy
                    ? DeployHoldButton(
                        alreadyDeployed: snapshot.deployCompletedAt != null,
                        reduceMotion: reduceMotion,
                        onDeployTriggered: () async {
                          await ref
                              .read(stonesActionControllerProvider)
                              .completeDeploy();
                          if (!context.mounted) return;
                          await DeployFinaleOverlay.show(
                            context,
                            onShare: () => openShare(
                              title: 'Full Stack',
                              achievedAt:
                                  snapshot.deployCompletedAt ?? DateTime.now(),
                            ),
                          );
                        },
                      )
                    : null,
              ),
              if (snapshot.deployCompletedAt != null) ...[
                const SizedBox(height: AppSpacing.md16),
                ProductionTrialCard(trial: snapshot.trial),
              ],
              const SizedBox(height: 14),

              // Figma "View all stones ↓" centered 158px shortcut button (320ms easeOut)
              Center(
                child: InkWell(
                  onTap: () {
                    final targetContext = _stonesGridKey.currentContext;
                    if (targetContext != null) {
                      Scrollable.ensureVisible(
                        targetContext,
                        duration: reduceMotion
                            ? Duration.zero
                            : AppMotion.scrollToStones,
                        curve: AppMotion.figmaEaseOut,
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 158,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.darkSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.darkBorderSubtle),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'View all stones  ↓',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Padding(
                key: _stonesGridKey,
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'The six stones',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 20,
                          height: 26 / 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${snapshot.unlockedCount} unlocked',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          height: 16 / 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.darkTextTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2x3 responsive Stone card grid (Figma 46:813 beveled gem SVGs)
              for (var rowIdx = 0; rowIdx < 3; rowIdx++) ...[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _StoneGridCard(
                          state: stoneList[rowIdx * 2],
                          onTap: () => openDetail(stoneList[rowIdx * 2]),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StoneGridCard(
                          state: stoneList[rowIdx * 2 + 1],
                          onTap: () => openDetail(stoneList[rowIdx * 2 + 1]),
                        ),
                      ),
                    ],
                  ),
                ),
                if (rowIdx < 2) const SizedBox(height: 10),
              ],

              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Rarity badges',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 17,
                        height: 22 / 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: InkWell(
                      onTap: openPreviewFinale,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 7),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Preview finale',
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  height: 16 / 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 5),
                              SvgPicture.asset(
                                FigmaAssets.previewArrow,
                                width: 15,
                                height: 15,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              _RarityBadgeRow(
                badges: snapshot.badges,
                reduceMotion: reduceMotion,
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

class _StoneGridCard extends StatefulWidget {
  const _StoneGridCard({
    required this.state,
    required this.onTap,
  });

  final ReconciledStoneState state;
  final VoidCallback onTap;

  @override
  State<_StoneGridCard> createState() => _StoneGridCardState();
}

class _StoneGridCardState extends State<_StoneGridCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  late final Animation<double> _scale;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: AppMotion.fast,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
    if (value && !MotionPolicy.resolve(context).reduced) {
      _pressController.forward();
    } else {
      _pressController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final eval = state.evaluation;
    final def = eval.definition;
    final stage = state.displayStage;
    final isLocked = stage == StoneStage.locked;
    final isEquipped = state.isEquipped;
    final barColor = eval.unlocked ? def.color : const Color(0xFFF5D869);
    final visualState = isLocked
        ? StoneVisualState.locked
        : (isEquipped ? StoneVisualState.equipped : StoneVisualState.unlocked);
    final baseBorder = eval.unlocked
        ? def.color.withValues(alpha: isEquipped ? 0.85 : 0.55)
        : AppColors.darkBorderSubtle;
    final effectiveBorder = _pressed
        ? Color.lerp(
            baseBorder, eval.unlocked ? def.color : AppColors.primary, 0.4)!
        : baseBorder;

    return Semantics(
      button: true,
      label:
          '${def.name}, ${stage.label}${isEquipped ? ', equipped' : ''}, ${eval.progressLabel}',
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              widget.onTap();
            },
            borderRadius: BorderRadius.circular(16),
            splashColor: def.color.withValues(alpha: 0.12),
            child: AnimatedContainer(
              duration: MotionPolicy.resolve(context).reduced
                  ? Duration.zero
                  : AppMotion.fast,
              padding: const EdgeInsets.fromLTRB(13, 11, 13, 13),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: effectiveBorder,
                  width: eval.unlocked ? 1.4 : 1.0,
                ),
                boxShadow: isEquipped
                    ? [
                        BoxShadow(
                          color: def.glowColor.withValues(alpha: 0.12),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StoneWidget(
                        definition: def,
                        stage: stage,
                        visualState: visualState,
                        size: 30,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: isLocked
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SvgPicture.asset(
                                        FigmaAssets.stoneLock,
                                        width: 13,
                                        height: 13,
                                      ),
                                      const SizedBox(width: 4),
                                      const Text(
                                        'Locked',
                                        maxLines: 1,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 10,
                                          height: 13 / 10,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.darkTextTertiary,
                                        ),
                                      ),
                                    ],
                                  )
                                : Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isEquipped
                                          ? const Color(0xFF332A17)
                                          : def.color.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: isEquipped
                                            ? AppColors.primary
                                                .withValues(alpha: 0.65)
                                            : def.color.withValues(alpha: 0.45),
                                      ),
                                    ),
                                    child: Text(
                                      isEquipped ? 'Equipped' : stage.label,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: isEquipped
                                            ? AppColors.primary
                                            : def.color,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    def.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      height: 19 / 14,
                      color: AppColors.darkTextPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    eval.progressLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      height: 16 / 12,
                      color: AppColors.darkTextTertiary,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: eval.progress,
                      minHeight: 4,
                      backgroundColor: const Color(0xFF303640),
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RarityBadgeRow extends StatelessWidget {
  const _RarityBadgeRow({
    required this.badges,
    required this.reduceMotion,
  });

  final Map<RarityBadgeId, BadgeEvaluation> badges;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    const ids = RarityBadgeId.values;
    return Column(
      children: [
        for (var r = 0; r < (ids.length / 2).ceil(); r++) ...[
          if (r > 0) const SizedBox(height: 7),
          Row(
            children: [
              for (var c = 0; c < 2; c++)
                if (r * 2 + c < ids.length) ...[
                  if (c > 0) const SizedBox(width: 7),
                  Expanded(
                    child: _buildBadgeCard(context, ids[r * 2 + c]),
                  ),
                ] else
                  const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildBadgeCard(BuildContext context, RarityBadgeId badgeId) {
    final earned = badges[badgeId]?.earned ?? false;
    final ringColor = RarityBadgeEmblem.colorFor(badgeId);

    return Semantics(
      button: true,
      label:
          '${badgeId.title} badge, ${earned ? 'earned' : 'locked'}, ${badgeId.criteria}',
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('${badgeId.title}: ${badgeId.criteria}'),
                behavior: SnackBarBehavior.floating,
              ),
            );
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: earned
                ? ringColor.withValues(alpha: 0.14)
                : AppColors.darkSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: earned ? ringColor : AppColors.darkBorderSubtle,
            ),
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: RarityBadgeEmblem(
                  badgeId: badgeId,
                  earned: earned,
                  reduceMotion: reduceMotion,
                  size: earned ? 16 : 14,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  badgeId.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    height: 16 / 11,
                    color: earned
                        ? AppColors.darkTextPrimary
                        : AppColors.darkTextTertiary,
                    fontWeight: FontWeight.w500,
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
