import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/daos/foundation_dao.dart';
import 'package:codeorbit/core/database/daos/stone_dao.dart';
import 'package:codeorbit/features/stones/domain/stone_evaluator.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:drift/drift.dart';

class StoneAnimationEvent {
  const StoneAnimationEvent.unlock(this.evaluation)
      : isStageUp = false,
        newStage = StoneStage.release;

  const StoneAnimationEvent.stageUp(this.evaluation, this.newStage)
      : isStageUp = true;

  final StoneEvaluation evaluation;
  final bool isStageUp;
  final StoneStage newStage;
}

class ReconciledStoneState {
  const ReconciledStoneState({
    required this.evaluation,
    required this.displayStage,
    required this.unlockAnimationPlayed,
    this.unlockedAt,
    this.equipped,
  });

  final StoneEvaluation evaluation;
  final StoneStage displayStage;
  final bool unlockAnimationPlayed;
  final DateTime? unlockedAt;
  final bool? equipped;

  bool get isEquipped => evaluation.unlocked && (equipped ?? true);
}

class ReconciledStonesSnapshot {
  const ReconciledStonesSnapshot({
    required this.stones,
    required this.badges,
    required this.trial,
    required this.deployCompletedAt,
    required this.pendingAnimations,
  });

  final Map<StoneId, ReconciledStoneState> stones;
  final Map<RarityBadgeId, BadgeEvaluation> badges;
  final ProductionTrialEvaluation trial;
  final DateTime? deployCompletedAt;
  final List<StoneAnimationEvent> pendingAnimations;

  int get unlockedCount =>
      stones.values.where((s) => s.evaluation.unlocked).length;

  int get equippedCount => stones.values.where((s) => s.isEquipped).length;

  List<StoneDefinition> get equippedDefinitions => [
        for (final def in StoneCatalog.all)
          if (stones[def.stoneId]?.isEquipped ?? false) def,
      ];
}

/// Reconciles pure evaluator output against [StoneDao] persistence.
/// Guarantees anti-tamper: editing SQLite cannot mark an unearned Stone unlocked,
/// and completed unlock animations are never replayed automatically.
class StoneReconciliationService {
  StoneReconciliationService(this._dao, [this._foundationDao]);

  final StoneDao _dao;
  final FoundationDao? _foundationDao;

  Future<ReconciledStonesSnapshot> reconcile({
    required List<StoneSolveRecord> solves,
    DateTime? now,
    Set<String>? equippedStoneIdsOverride,
  }) async {
    final clockNow = now ?? DateTime.now();
    final nowMs = clockNow.millisecondsSinceEpoch;
    final evals = evaluateStones(solves, clockNow);

    final storedList = await _dao.getAllStoneStates();
    final storedMap = {for (final s in storedList) s.stoneId: s};

    Set<String>? dbEquippedIds;
    if (equippedStoneIdsOverride != null) {
      dbEquippedIds = Set<String>.from(equippedStoneIdsOverride);
    } else if (_foundationDao != null) {
      final rows = await _foundationDao.getEquippedStones();
      dbEquippedIds = {for (final r in rows) r.stoneId};
    }

    final reconciled = <StoneId, ReconciledStoneState>{};
    final animations = <StoneAnimationEvent>[];

    for (final def in StoneCatalog.all) {
      final eval = evals[def.stoneId]!;
      final stored = storedMap[def.id];
      final prevStageSeen = stored != null
          ? StoneStage.fromOrder(stored.stageSeen)
          : StoneStage.locked;

      if (eval.unlocked) {
        final effectiveUnlockedAt = stored?.unlockedAt ?? nowMs;
        final played = (stored?.unlockAnimationPlayed ?? 0) == 1;

        if (stored == null ||
            stored.unlockedAt == null ||
            stored.stageSeen < StoneStage.release.order) {
          await _dao.upsertStoneState(
            StoneStatesCompanion(
              stoneId: Value(def.id),
              unlockedAt: Value(effectiveUnlockedAt),
              stageSeen: Value(StoneStage.release.order),
              unlockAnimationPlayed: Value(played ? 1 : 0),
            ),
          );
        }

        if (_foundationDao != null) {
          await _foundationDao.upsertOwnedStone(
            stoneId: def.id,
            stage: StoneStage.release.order,
            unlockedAt: effectiveUnlockedAt,
          );
          if (equippedStoneIdsOverride == null) {
            final autoKey = 'stone_auto_equipped_${def.id}';
            final alreadyAutoEquipped =
                await _foundationDao.getPreference(autoKey);
            if (alreadyAutoEquipped != 'true') {
              await _foundationDao.setPreference(autoKey, 'true');
              await _foundationDao.equipStone(slotId: def.id, stoneId: def.id);
              dbEquippedIds?.add(def.id);
            }
          }
        }

        if (!played) {
          animations.add(StoneAnimationEvent.unlock(eval));
        }

        reconciled[def.stoneId] = ReconciledStoneState(
          evaluation: eval,
          displayStage: StoneStage.release,
          unlockAnimationPlayed: played,
          unlockedAt: DateTime.fromMillisecondsSinceEpoch(effectiveUnlockedAt),
          equipped: dbEquippedIds?.contains(def.id),
        );
      } else {
        // Anti-tamper & monotone non-release stage rule:
        // If row was tampered (fake unlockedAt or invalid Release stage), discard stored stage.
        final isTampered = stored != null &&
            (stored.unlockedAt != null || prevStageSeen == StoneStage.release);
        final clampedStored = isTampered
            ? eval.stage
            : StoneStage.fromOrder(
                prevStageSeen.order.clamp(0, StoneStage.beta.order),
              );
        final displayStage =
            eval.stage.order > clampedStored.order ? eval.stage : clampedStored;

        final needsCleanWrite = stored == null ||
            stored.unlockedAt != null ||
            stored.stageSeen != displayStage.order ||
            stored.unlockAnimationPlayed != 0;

        if (needsCleanWrite) {
          await _dao.upsertStoneState(
            StoneStatesCompanion(
              stoneId: Value(def.id),
              unlockedAt: const Value(null),
              stageSeen: Value(displayStage.order),
              unlockAnimationPlayed: const Value(0),
            ),
          );
        }

        if (_foundationDao != null) {
          if (dbEquippedIds != null && dbEquippedIds.remove(def.id)) {
            await _foundationDao.unequipSlot(def.id);
          }
          await _foundationDao.deleteOwnedStone(def.id);
        }

        if (stored != null &&
            displayStage == StoneStage.beta &&
            clampedStored.order < StoneStage.beta.order) {
          animations.add(StoneAnimationEvent.stageUp(eval, StoneStage.beta));
        }

        reconciled[def.stoneId] = ReconciledStoneState(
          evaluation: eval,
          displayStage: displayStage,
          unlockAnimationPlayed: false,
          equipped: false,
        );
      }
    }

    final exo = await _dao.getExoState();
    final deployAt = exo?.deployCompletedAt != null
        ? DateTime.fromMillisecondsSinceEpoch(exo!.deployCompletedAt!)
        : null;
    // Anti-tamper: Deploy requires all 6 stones legitimately unlocked.
    final effectiveDeployAt =
        evals.values.every((e) => e.unlocked) ? deployAt : null;

    final trial = evaluateProductionTrial(
      solves: solves,
      deployCompletedAt: effectiveDeployAt,
      now: clockNow,
    );

    if (trial.completed && exo?.trialCompletedAt == null) {
      await _dao.markTrialCompleted(nowMs);
    }

    final effectiveTrialAt = trial.completed
        ? (exo?.trialCompletedAt != null
            ? DateTime.fromMillisecondsSinceEpoch(exo!.trialCompletedAt!)
            : clockNow)
        : null;

    final badges = evaluateBadges(
      stones: evals,
      deployCompletedAt: effectiveDeployAt,
      trial: trial,
      persistedTrialCompletedAt: effectiveTrialAt,
    );

    // Sync badge_state table cleanly without trusting stale entries.
    final storedBadges = {
      for (final b in await _dao.getAllBadgeStates()) b.badgeId: b,
    };
    for (final b in badges.values) {
      final stored = storedBadges[b.badgeId.id];
      if (b.earned && (stored == null || stored.earnedAt == null)) {
        await _dao.upsertBadgeState(
          BadgeStatesCompanion(
            badgeId: Value(b.badgeId.id),
            earnedAt: Value(nowMs),
          ),
        );
      } else if (!b.earned && stored?.earnedAt != null) {
        await _dao.upsertBadgeState(
          BadgeStatesCompanion(
            badgeId: Value(b.badgeId.id),
            earnedAt: const Value(null),
          ),
        );
      }
    }

    return ReconciledStonesSnapshot(
      stones: reconciled,
      badges: badges,
      trial: trial,
      deployCompletedAt: effectiveDeployAt,
      pendingAnimations: animations,
    );
  }
}
