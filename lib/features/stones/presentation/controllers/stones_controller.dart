import 'package:codeorbit/core/database/daos/stone_dao.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/stones/domain/stone_evaluator.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final stoneDaoProvider = Provider<StoneDao>((ref) {
  return ref.watch(databaseProvider).stoneDao;
});

final stoneReconciliationServiceProvider =
    Provider<StoneReconciliationService>((ref) {
  return StoneReconciliationService(ref.watch(stoneDaoProvider));
});

/// Live reconciled Stones, Exo-Hand, Production Trial, and Rarity Badges state.
/// Always derives progress directly from activity solve history.
final stonesSnapshotProvider =
    FutureProvider<ReconciledStonesSnapshot>((ref) async {
  final activities = await ref.watch(allActivitiesStreamProvider.future);
  final reconciler = ref.watch(stoneReconciliationServiceProvider);
  final solves = mapActivitiesToStoneSolves(activities);
  return reconciler.reconcile(solves: solves);
});

class StonesActionController {
  StonesActionController(this._ref);

  final Ref _ref;

  Future<void> markUnlockAnimationPlayed(StoneId stoneId) async {
    await _ref.read(stoneDaoProvider).markUnlockAnimationPlayed(stoneId.id);
    _ref.invalidate(stonesSnapshotProvider);
  }

  Future<void> completeDeploy() async {
    final snapshot = await _ref.read(stonesSnapshotProvider.future);
    if (snapshot.unlockedCount < 6) {
      throw StateError('Deploy requires all 6 stones to be unlocked.');
    }
    if (snapshot.deployCompletedAt != null) return;
    await _ref
        .read(stoneDaoProvider)
        .markDeployCompleted(DateTime.now().millisecondsSinceEpoch);
    _ref.invalidate(stonesSnapshotProvider);
  }

  /// Debug-only helper allowing QA testing without fake progress in release.
  Future<void> debugGrantTestUnlock(StoneId id) async {
    if (!kDebugMode) return;
    // Intentionally a no-op on production storage counters; callers in debug
    // should test real solve records via ActivityDao.
    _ref.invalidate(stonesSnapshotProvider);
  }
}

final stonesActionControllerProvider = Provider<StonesActionController>((ref) {
  return StonesActionController(ref);
});
