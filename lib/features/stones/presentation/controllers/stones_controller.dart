import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/daos/foundation_dao.dart';
import 'package:codeorbit/core/database/daos/stone_dao.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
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

final foundationDaoProvider = Provider<FoundationDao>((ref) {
  return ref.watch(databaseProvider).foundationDao;
});

final equippedStonesStreamProvider =
    StreamProvider<List<StoneEquippedEntry>>((ref) {
  return ref.watch(codeOrbitRepositoryProvider).watchEquippedStones();
});

final stoneReconciliationServiceProvider =
    Provider<StoneReconciliationService>((ref) {
  return StoneReconciliationService(
    ref.watch(stoneDaoProvider),
    ref.watch(foundationDaoProvider),
  );
});

/// Live reconciled Stones, Exo-Hand, Production Trial, and Rarity Badges state.
/// Derives unlock progress strictly from activity solve history and reflects
/// equipped slots reactively from the database.
final stonesSnapshotProvider =
    FutureProvider<ReconciledStonesSnapshot>((ref) async {
  final activities = await ref.watch(allActivitiesStreamProvider.future);
  // Subscribe to DB equipped-slots stream so Collection/Share react immediately
  // whenever equipped stones change in SQLite.
  await ref.watch(equippedStonesStreamProvider.future);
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

  Future<void> setStoneEquipped(StoneId stoneId,
      {required bool equipped}) async {
    final repo = _ref.read(codeOrbitRepositoryProvider);
    final foundationDao = _ref.read(foundationDaoProvider);
    await foundationDao.setPreference(
        'stone_auto_equipped_${stoneId.id}', 'true');
    if (equipped) {
      await repo.equipStone(stoneId.id);
    } else {
      await repo.unequipStone(stoneId.id);
    }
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
