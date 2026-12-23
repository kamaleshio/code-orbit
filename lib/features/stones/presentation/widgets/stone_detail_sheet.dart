import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_detail_screen.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';

/// Launches the dedicated [StoneDetailScreen] for a stone while preserving the
/// existing `StoneDetailSheet.show` call contract across screens and tests.
class StoneDetailSheet extends StatelessWidget {
  const StoneDetailSheet({
    required this.state,
    this.allStates,
    this.snapshot,
    this.onReplayAnimation,
    this.onToggleEquip,
    this.onShareStone,
    super.key,
  });

  final ReconciledStoneState state;
  final Map<StoneId, ReconciledStoneState>? allStates;
  final ReconciledStonesSnapshot? snapshot;
  final VoidCallback? onReplayAnimation;
  final Future<void> Function({required bool equip})? onToggleEquip;
  final VoidCallback? onShareStone;

  static Future<void> show(
    BuildContext context, {
    required ReconciledStoneState state,
    Map<StoneId, ReconciledStoneState>? allStates,
    ReconciledStonesSnapshot? snapshot,
    VoidCallback? onReplayAnimation,
    Future<void> Function({required bool equip})? onToggleEquip,
    VoidCallback? onShareStone,
  }) async {
    await StoneDetailScreen.show(
      context,
      stoneId: state.evaluation.stoneId,
      snapshot: snapshot,
      states: allStates ?? {state.evaluation.stoneId: state},
      onReplayAnimation: onReplayAnimation != null
          ? (selected) {
              if (selected.evaluation.stoneId == state.evaluation.stoneId) {
                onReplayAnimation();
              }
            }
          : null,
      onToggleEquip: onToggleEquip != null
          ? (stoneId, {required bool equip}) async {
              if (stoneId == state.evaluation.stoneId) {
                await onToggleEquip(equip: equip);
              }
            }
          : null,
      onShareStone: onShareStone != null ? (_) => onShareStone() : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StoneDetailScreen(
      initialStoneId: state.evaluation.stoneId,
      initialSnapshot: snapshot,
      initialStates: allStates ?? {state.evaluation.stoneId: state},
    );
  }
}
