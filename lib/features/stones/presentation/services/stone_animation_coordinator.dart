import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/controllers/stones_controller.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_stage_up_overlay.dart';
import 'package:codeorbit/features/stones/presentation/widgets/stone_unlock_overlay.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Plays queued Stone unlock and Draft -> Beta stage-up celebrations sequentially
/// without duplicates.
class StoneAnimationQueuePlayer {
  bool _isPlaying = false;
  final Set<String> _sessionStageUpPlayed = <String>{};

  Future<void> consumeQueue(
    BuildContext context,
    WidgetRef ref,
    List<StoneAnimationEvent> pending, {
    void Function(StoneEvaluation eval)? onShareStone,
  }) async {
    if (_isPlaying || pending.isEmpty || !context.mounted) return;
    _isPlaying = true;
    try {
      final actions = ref.read(stonesActionControllerProvider);
      for (final event in pending) {
        if (!context.mounted) break;
        final eval = event.evaluation;
        if (!event.isStageUp) {
          await StoneUnlockOverlay.show(
            context,
            evaluation: eval,
            onShare: onShareStone != null ? () => onShareStone(eval) : null,
          );
          await actions.markUnlockAnimationPlayed(eval.stoneId);
        } else {
          final key = '${eval.id}:${event.newStage.name}';
          if (_sessionStageUpPlayed.add(key)) {
            await StoneStageUpOverlay.show(context, evaluation: eval);
          }
        }
      }
    } finally {
      _isPlaying = false;
    }
  }
}
