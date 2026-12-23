import 'dart:async';
import 'dart:math' as math;

import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_unlock_overlay.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_widget.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Dedicated per-stone inspection and equipping experience matching the Stellar
/// Collection Figma visual language, with smooth stone-to-stone switching.
class StoneDetailScreen extends ConsumerStatefulWidget {
  const StoneDetailScreen({
    required this.initialStoneId,
    this.initialSnapshot,
    this.initialStates,
    this.onReplayAnimation,
    this.onToggleEquip,
    this.onShareStone,
    super.key,
  });

  final StoneId initialStoneId;
  final ReconciledStonesSnapshot? initialSnapshot;
  final Map<StoneId, ReconciledStoneState>? initialStates;
  final void Function(ReconciledStoneState stone)? onReplayAnimation;
  final Future<void> Function(StoneId stoneId, {required bool equip})?
      onToggleEquip;
  final void Function(ReconciledStoneState stone)? onShareStone;

  static Future<void> show(
    BuildContext context, {
    required StoneId stoneId,
    ReconciledStonesSnapshot? snapshot,
    Map<StoneId, ReconciledStoneState>? states,
    void Function(ReconciledStoneState stone)? onReplayAnimation,
    Future<void> Function(StoneId stoneId, {required bool equip})?
        onToggleEquip,
    void Function(ReconciledStoneState stone)? onShareStone,
  }) async {
    final reduced = MotionPolicy.resolve(context).reduced;
    await Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        transitionDuration: reduced ? Duration.zero : AppMotion.normal,
        reverseTransitionDuration: reduced ? Duration.zero : AppMotion.fast,
        pageBuilder: (_, __, ___) => StoneDetailScreen(
          initialStoneId: stoneId,
          initialSnapshot: snapshot,
          initialStates: states,
          onReplayAnimation: onReplayAnimation,
          onToggleEquip: onToggleEquip,
          onShareStone: onShareStone,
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
                begin: const Offset(0, 0.04),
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
  ConsumerState<StoneDetailScreen> createState() => _StoneDetailScreenState();
}

class _StoneDetailScreenState extends ConsumerState<StoneDetailScreen> {
  late int _selectedIndex;
  final Map<StoneId, bool> _localEquippedOverride = {};
  bool _toggling = false;

  @override
  void initState() {
    super.initState();
    _selectedIndex = math.max(
      0,
      StoneCatalog.all.indexWhere((s) => s.stoneId == widget.initialStoneId),
    );
  }

  Map<StoneId, ReconciledStoneState> _resolveStates(
    ReconciledStonesSnapshot? liveSnapshot,
  ) {
    final base = liveSnapshot?.stones ??
        widget.initialSnapshot?.stones ??
        widget.initialStates;
    if (base != null && base.isNotEmpty) {
      return {
        for (final def in StoneCatalog.all)
          def.stoneId: _withLocalEquipOverride(
            base[def.stoneId] ?? _fallbackLockedState(def),
          ),
      };
    }
    return {
      for (final def in StoneCatalog.all)
        def.stoneId: _withLocalEquipOverride(_fallbackLockedState(def)),
    };
  }

  ReconciledStoneState _withLocalEquipOverride(ReconciledStoneState state) {
    final override = _localEquippedOverride[state.evaluation.stoneId];
    if (override == null) return state;
    final safeEquipped = state.evaluation.unlocked && override;
    return ReconciledStoneState(
      evaluation: state.evaluation,
      displayStage: state.displayStage,
      unlockAnimationPlayed: state.unlockAnimationPlayed,
      unlockedAt: state.unlockedAt,
      equipped: safeEquipped,
    );
  }

  ReconciledStoneState _fallbackLockedState(StoneDefinition def) {
    return ReconciledStoneState(
      evaluation: StoneEvaluation(
        definition: def,
        progress: 0.0,
        currentValue: 0,
        targetValue: 1,
        progressLabel: '0 / 1',
        stage: StoneStage.locked,
        unlocked: false,
      ),
      displayStage: StoneStage.locked,
      unlockAnimationPlayed: false,
      equipped: false,
    );
  }

  void _selectStone(int index) {
    if (index == _selectedIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  Future<void> _handleToggleEquip(
    ReconciledStoneState stoneState,
    bool targetEquip,
  ) async {
    if (!stoneState.evaluation.unlocked || _toggling) return;
    setState(() => _toggling = true);
    final stoneId = stoneState.evaluation.stoneId;
    try {
      if (widget.onToggleEquip != null) {
        await widget.onToggleEquip!(stoneId, equip: targetEquip);
      } else {
        await ref
            .read(stonesActionControllerProvider)
            .setStoneEquipped(stoneId, equipped: targetEquip);
      }
      if (!mounted) return;
      _localEquippedOverride[stoneId] = targetEquip;
      unawaited(HapticFeedback.lightImpact());
      AppSnackbar.showSuccess(
        context,
        targetEquip
            ? '${stoneState.evaluation.definition.name} equipped to Orbit Gauntlet.'
            : '${stoneState.evaluation.definition.name} unequipped from Orbit Gauntlet.',
      );
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'Could not update Orbit Gauntlet equipment state.',
        );
      }
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  String _nextStageRequirementText(
    ReconciledStoneState stoneState, {
    required bool isEquipped,
  }) {
    final eval = stoneState.evaluation;
    final def = eval.definition;
    final stage = stoneState.displayStage;
    if (eval.unlocked) {
      return isEquipped
          ? 'Release unlocked and actively slotted in ${def.socketLabel}. Keep solving to maintain your Rarity progression.'
          : 'Release unlocked! Equip ${def.name} to activate its ${def.socketLabel} socket on the Orbit Gauntlet.';
    }
    final pct = (eval.progress * 100).round();
    return switch (stage) {
      StoneStage.locked =>
        'Current progress is $pct%. Reach 20% progress to enter Draft stage.',
      StoneStage.draft =>
        'Currently in Draft ($pct%). Reach 60% progress to reach Beta stage and reveal the full unlock specification.',
      StoneStage.beta =>
        'Currently in Beta ($pct%). Complete 100% (${def.requirementSummary}) to unlock Release stage and equip ${def.name}.',
      StoneStage.release =>
        'Complete 100% to equip ${def.name} onto the Orbit Gauntlet.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final snapshotAsync = ref.watch(stonesSnapshotProvider);
    final states = _resolveStates(snapshotAsync.valueOrNull);
    final def = StoneCatalog.all[_selectedIndex];
    final state = states[def.stoneId]!;
    final eval = state.evaluation;
    final stage = state.displayStage;
    final isLocked = stage == StoneStage.locked;
    final isEquipped = state.isEquipped;
    final conditionsRevealed = stage.order >= StoneStage.beta.order;
    final reduceMotion = MotionPolicy.resolve(context).reduced;
    final accent = isLocked ? const Color(0xFFA3A7AB) : def.color;
    final visualState = isLocked
        ? StoneVisualState.locked
        : (isEquipped ? StoneVisualState.equipped : StoneVisualState.unlocked);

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
        title: Text(
          def.name,
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.darkTextPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (eval.unlocked && widget.onShareStone != null)
            IconButton(
              icon: const Icon(Icons.ios_share_rounded, size: 20),
              color: AppColors.primary,
              tooltip: 'Share Stone',
              onPressed: () => widget.onShareStone!(state),
            ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            children: [
              // 6-Stone horizontal switcher strip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md16,
                  vertical: AppSpacing.sm8,
                ),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.darkBorderSubtle),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(StoneCatalog.all.length, (i) {
                    final itemDef = StoneCatalog.all[i];
                    final itemState = states[itemDef.stoneId]!;
                    final selected = i == _selectedIndex;
                    final itemVisual =
                        itemState.displayStage == StoneStage.locked
                            ? StoneVisualState.locked
                            : (itemState.isEquipped
                                ? StoneVisualState.equipped
                                : StoneVisualState.unlocked);
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i < 5 ? 6 : 0),
                        child: InkWell(
                          onTap: () => _selectStone(i),
                          borderRadius: AppRadii.mdBorder,
                          child: AnimatedContainer(
                            duration:
                                reduceMotion ? Duration.zero : AppMotion.fast,
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: selected
                                  ? itemDef.color.withValues(alpha: 0.14)
                                  : AppColors.darkSurface,
                              borderRadius: AppRadii.mdBorder,
                              border: Border.all(
                                color: selected
                                    ? itemDef.color
                                    : AppColors.darkBorderSubtle,
                                width: selected ? 1.4 : 1.0,
                              ),
                            ),
                            child: Center(
                              child: StoneWidget(
                                definition: itemDef,
                                stage: itemState.displayStage,
                                visualState: itemVisual,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              // Main scroll body transitioning smoothly when switching stones
              Expanded(
                child: AnimatedSwitcher(
                  duration:
                      reduceMotion ? Duration.zero : AppMotion.subTabDissolve,
                  switchInCurve: AppMotion.figmaEaseOut,
                  switchOutCurve: AppMotion.figmaEaseOut,
                  child: SingleChildScrollView(
                    key: ValueKey(def.stoneId),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg20,
                      AppSpacing.md16,
                      AppSpacing.lg20,
                      AppSpacing.xl28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Hero Gemstone Illustration Stage
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md16,
                            vertical: AppSpacing.lg20,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF18191D),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: eval.unlocked
                                  ? def.color.withValues(alpha: 0.65)
                                  : AppColors.darkBorderSubtle,
                            ),
                          ),
                          child: Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    _StatusChip(
                                      label: 'Socket · ${def.socketLabel}',
                                      color: AppColors.darkTextSecondary,
                                      bgColor: const Color(0xFF22262E),
                                    ),
                                    _StatusChip(
                                      label: 'Stage: ${stage.label}',
                                      color: isLocked
                                          ? AppColors.darkTextSecondary
                                          : def.color,
                                      bgColor: accent.withValues(alpha: 0.16),
                                      borderColor:
                                          accent.withValues(alpha: 0.48),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md16),
                              SizedBox(
                                height: 152,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Opacity(
                                      opacity: isLocked ? 0.36 : 0.68,
                                      child: SvgPicture.asset(
                                        FigmaAssets.orbitalInstrumentRings,
                                        width: 240,
                                        height: 138,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    if (!isLocked)
                                      Container(
                                        width: 112,
                                        height: 112,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: def.glowColor.withValues(
                                                alpha: isEquipped ? 0.38 : 0.24,
                                              ),
                                              blurRadius: 36,
                                              spreadRadius: 8,
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (eval.unlocked)
                                      Opacity(
                                        opacity: isEquipped ? 0.62 : 0.35,
                                        child: SvgPicture.asset(
                                          FigmaAssets.gauntletSparks,
                                          width: 200,
                                          height: 140,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    StoneWidget(
                                      definition: def,
                                      stage: stage,
                                      visualState: visualState,
                                      size: 108,
                                      tightFit: true,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm8),
                              Text(
                                def.name,
                                textAlign: TextAlign.center,
                                style: AppTypography.headingLarge.copyWith(
                                  color: AppColors.darkTextPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                def.material,
                                textAlign: TextAlign.center,
                                style: AppTypography.bodySmall.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm8),
                              _StatusChip(
                                label: !eval.unlocked
                                    ? 'Locked — Earn 100% progress to slot on Gauntlet'
                                    : (isEquipped
                                        ? 'Equipped on Orbit Gauntlet'
                                        : 'Unlocked — Ready to equip'),
                                color: isEquipped
                                    ? AppColors.primary
                                    : (eval.unlocked
                                        ? def.color
                                        : AppColors.darkTextTertiary),
                                bgColor: isEquipped
                                    ? const Color(0xFF332A17)
                                    : const Color(0xFF22262E),
                                borderColor: isEquipped
                                    ? AppColors.primary.withValues(alpha: 0.45)
                                    : AppColors.darkBorderSubtle,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md12),

                        // 2. Lore / Description
                        AppCard(
                          borderColor: eval.unlocked
                              ? def.color.withValues(alpha: 0.35)
                              : AppColors.darkBorderSubtle,
                          child: Text(
                            '"${def.lore}"',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.darkTextSecondary,
                              fontStyle: FontStyle.italic,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md12),

                        // 3. Large Progress & Stage Ladder Section
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Progress',
                                    style: AppTypography.labelLarge.copyWith(
                                      color: AppColors.darkTextPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${(eval.progress * 100).round()}%',
                                    style: AppTypography.headingSmall.copyWith(
                                      color: accent,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm8),
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                  begin: 0.0,
                                  end: eval.progress.clamp(0.0, 1.0),
                                ),
                                duration: reduceMotion
                                    ? Duration.zero
                                    : const Duration(milliseconds: 420),
                                curve: AppMotion.figmaEaseOut,
                                builder: (_, value, __) => ClipRRect(
                                  borderRadius: AppRadii.fullBorder,
                                  child: LinearProgressIndicator(
                                    value: value,
                                    minHeight: 10,
                                    backgroundColor: const Color(0xFF303640),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      eval.unlocked
                                          ? def.color
                                          : const Color(0xFFF5D869),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm8),
                              Text(
                                eval.progressLabel,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.darkTextPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              if (eval.secondaryLabel != null) ...[
                                const SizedBox(height: AppSpacing.xs4),
                                Text(
                                  eval.secondaryLabel!,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.darkTextSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                if (eval.secondaryProgress != null) ...[
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: AppRadii.fullBorder,
                                    child: LinearProgressIndicator(
                                      value: eval.secondaryProgress!
                                          .clamp(0.0, 1.0),
                                      minHeight: 5,
                                      backgroundColor: const Color(0xFF303640),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        def.color.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                              const SizedBox(height: AppSpacing.md12),
                              _StageLadderRow(
                                currentStage: stage,
                                accent: def.color,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md12),

                        // 4. Unlock Conditions & Next Stage Requirements
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    conditionsRevealed
                                        ? Icons.visibility_rounded
                                        : Icons.lock_outline_rounded,
                                    size: 18,
                                    color: conditionsRevealed
                                        ? accent
                                        : AppColors.darkTextSecondary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm8),
                                  Expanded(
                                    child: Text(
                                      'Unlock Conditions',
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.labelLarge.copyWith(
                                        color: AppColors.darkTextPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm8),
                              Text(
                                conditionsRevealed
                                    ? def.requirementSummary
                                    : 'Classified until Beta stage (60% progress). Keep logging verified synced solves.',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 13,
                                  color: conditionsRevealed
                                      ? AppColors.darkTextPrimary
                                      : AppColors.darkTextSecondary,
                                  height: 1.45,
                                ),
                              ),
                              const Divider(
                                height: AppSpacing.lg24,
                                color: AppColors.darkBorderSubtle,
                              ),
                              Text(
                                'Next Stage Requirement',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _nextStageRequirementText(
                                  state,
                                  isEquipped: isEquipped,
                                ),
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 12.5,
                                  color: AppColors.darkTextSecondary,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md16),

                        // 5. Equip / Unequip & Replay Actions
                        if (eval.unlocked) ...[
                          AppButton(
                            text: isEquipped
                                ? 'Unequip from Orbit Gauntlet'
                                : 'Equip to Orbit Gauntlet',
                            variant: isEquipped
                                ? AppButtonVariant.outlined
                                : AppButtonVariant.primary,
                            icon: isEquipped
                                ? Icons.remove_circle_outline_rounded
                                : Icons.add_circle_outline_rounded,
                            isLoading: _toggling,
                            onPressed: _toggling
                                ? null
                                : () => _handleToggleEquip(state, !isEquipped),
                          ),
                          const SizedBox(height: AppSpacing.sm8),
                          AppButton(
                            text: 'Replay animation',
                            variant: AppButtonVariant.secondary,
                            icon: Icons.play_circle_outline_rounded,
                            onPressed: () {
                              if (widget.onReplayAnimation != null) {
                                widget.onReplayAnimation!(state);
                              } else {
                                StoneUnlockOverlay.show(
                                  context,
                                  evaluation: state.evaluation,
                                );
                              }
                            },
                          ),
                        ] else ...[
                          const AppButton(
                            text: 'Unlock at 100% to Equip',
                            variant: AppButtonVariant.outlined,
                            icon: Icons.lock_outline_rounded,
                            onPressed: null,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm8),
                        AppButton(
                          text: 'Close',
                          variant: AppButtonVariant.text,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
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

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.color,
    required this.bgColor,
    this.borderColor,
  });

  final String label;
  final Color color;
  final Color bgColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadii.fullBorder,
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Text(
        label,
        softWrap: true,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelSmall.copyWith(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StageLadderRow extends StatelessWidget {
  const _StageLadderRow({
    required this.currentStage,
    required this.accent,
  });

  final StoneStage currentStage;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(StoneStage.values.length, (i) {
        final s = StoneStage.values[i];
        final reached = currentStage.order >= s.order;
        final isCurrent = currentStage == s;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < 3 ? 6 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: reached
                        ? (s == StoneStage.release
                            ? accent
                            : const Color(0xFFF5D869))
                        : const Color(0xFF2B303A),
                    borderRadius: AppRadii.fullBorder,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  s.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: 10,
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                    color: isCurrent
                        ? AppColors.darkTextPrimary
                        : (reached
                            ? AppColors.darkTextSecondary
                            : AppColors.darkTextTertiary),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
