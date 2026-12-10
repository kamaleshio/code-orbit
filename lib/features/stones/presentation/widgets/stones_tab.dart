import 'dart:async';

import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/services/stone_animation_coordinator.dart';
import 'package:codeorbit/features/stones/presentation/widgets/deploy_finale_overlay.dart';
import 'package:codeorbit/features/stones/presentation/widgets/deploy_hold_button.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_showcase.dart';
import 'package:codeorbit/features/stones/presentation/widgets/production_trial_card.dart';
import 'package:codeorbit/features/stones/presentation/widgets/rarity_badge_emblem.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_detail_sheet.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_gem_painter.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_share_card.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_unlock_overlay.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      loading: () => const Center(child: OrbitLoader(size: 48)),
      error: (err, _) => Center(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Text(
            'Unable to evaluate Stones right now: $err',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.darkTextSecondary),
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
                    achievedAt:
                        snapshot.stones[eval.stoneId]?.unlockedAt ??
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
          StoneDetailSheet.show(
            context,
            state: stoneState,
            onReplayAnimation: () {
              Navigator.of(context).pop();
              StoneUnlockOverlay.show(
                context,
                evaluation: stoneState.evaluation,
                onShare: () => openShare(
                  title: stoneState.evaluation.definition.name,
                  achievedAt: stoneState.unlockedAt,
                  accentColor: stoneState.evaluation.definition.color,
                ),
              );
            },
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

        return ListView(
          padding: AppSpacing.pagePadding,
          children: [
            ExoHandShowcase(
              snapshot: snapshot,
              onSocketTap: openDetail,
              onShareTap: () => openShare(
                title: defaultShareTitle,
                achievedAt: defaultShareDate,
              ),
              showDeployButton: canDeploy,
              deployActionWidget: canDeploy
                  ? DeployHoldButton(
                      alreadyDeployed: snapshot.deployCompletedAt != null,
                      reduceMotion: reduceMotion,
                      hapticsEnabled: profile.hapticsEnabled,
                      onDeployTriggered: () async {
                        await ref
                            .read(stonesActionControllerProvider)
                            .completeDeploy();
                        if (!context.mounted) return;
                        await DeployFinaleOverlay.show(
                          context,
                          onShare: () => openShare(
                            title: 'Full Stack',
                            achievedAt: snapshot.deployCompletedAt ??
                                DateTime.now(),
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
            const SizedBox(height: 12),

            // Figma "View all stones ↓" smooth scroll button (320ms easeOut)
            InkWell(
              onTap: () {
                final targetContext = _stonesGridKey.currentContext;
                if (targetContext != null) {
                  Scrollable.ensureVisible(
                    targetContext,
                    duration:
                        reduceMotion ? Duration.zero : AppMotion.scrollToStones,
                    curve: AppMotion.figmaEaseOut,
                  );
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'View all stones',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.arrow_downward_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            Padding(
              key: _stonesGridKey,
              padding: const EdgeInsets.only(bottom: 10),
              child: const Text(
                'The six stones',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                  color: AppColors.darkTextPrimary,
                ),
              ),
            ),

            // 2x3 responsive Stone card grid (pair rows prevent overflow at 320dp @ 1.3x)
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
                    const SizedBox(width: AppSpacing.sm8),
                    Expanded(
                      child: _StoneGridCard(
                        state: stoneList[rowIdx * 2 + 1],
                        onTap: () => openDetail(stoneList[rowIdx * 2 + 1]),
                      ),
                    ),
                  ],
                ),
              ),
              if (rowIdx < 2) const SizedBox(height: AppSpacing.sm8),
            ],

            const SizedBox(height: AppSpacing.lg24),
            Text(
              'Rarity Badges',
              style: AppTypography.headingSmall.copyWith(
                color: AppColors.darkTextPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm8),
            _RarityBadgeRow(
              badges: snapshot.badges,
              reduceMotion: reduceMotion,
            ),
            const SizedBox(height: AppSpacing.xl24),
          ],
        );
      },
    );
  }
}

class _StoneGridCard extends StatelessWidget {
  const _StoneGridCard({
    required this.state,
    required this.onTap,
  });

  final ReconciledStoneState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final eval = state.evaluation;
    final def = eval.definition;
    final stage = state.displayStage;
    final isLocked = stage == StoneStage.locked;
    final accent = isLocked ? AppColors.darkTextSecondary : def.color;

    return Semantics(
      button: true,
      label: '${def.name}, ${stage.label}, ${eval.progressLabel}',
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardRadius,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md12),
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: eval.unlocked
                  ? def.color.withValues(alpha: 0.7)
                  : AppColors.darkBorder,
              width: eval.unlocked ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StoneGemGraphic(
                    definition: def,
                    stage: stage,
                    size: 38,
                  ),
                  const SizedBox(width: AppSpacing.xs4),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: AppRadii.fullBorder,
                            border: Border.all(
                              color: accent.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            stage.label,
                            style: AppTypography.labelSmall.copyWith(
                              fontSize: 12,
                              color: AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm8),
              Text(
                def.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelLarge.copyWith(
                  fontSize: 14,
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs4),
              Text(
                eval.progressLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12,
                  color: AppColors.darkTextSecondary,
                ),
              ),
              const Spacer(),
              const SizedBox(height: AppSpacing.sm8),
              ClipRRect(
                borderRadius: AppRadii.fullBorder,
                child: LinearProgressIndicator(
                  value: eval.progress,
                  minHeight: 4,
                  backgroundColor: const Color(0xFF303640),
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                ),
              ),
            ],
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
    return Wrap(
      spacing: AppSpacing.sm8,
      runSpacing: AppSpacing.sm8,
      children: RarityBadgeId.values.map((badgeId) {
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
            borderRadius: AppRadii.cardRadius,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md12,
                vertical: AppSpacing.sm8,
              ),
              decoration: BoxDecoration(
                color: earned
                    ? ringColor.withValues(alpha: 0.14)
                    : AppColors.darkSurface,
                borderRadius: AppRadii.cardRadius,
                border: Border.all(
                  color: earned ? ringColor : AppColors.darkBorderSubtle,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: RarityBadgeEmblem(
                      badgeId: badgeId,
                      earned: earned,
                      reduceMotion: reduceMotion,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm8),
                  Flexible(
                    child: Text(
                      badgeId.title,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMedium.copyWith(
                        fontSize: 12,
                        color: earned
                            ? AppColors.darkTextPrimary
                            : AppColors.darkTextSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
