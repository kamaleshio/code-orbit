import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/tables/stone_tables.dart';
import 'package:drift/drift.dart';

part 'stone_dao.g.dart';

@DriftAccessor(tables: [StoneStates, BadgeStates, ExoStates])
class StoneDao extends DatabaseAccessor<AppDatabase> with _$StoneDaoMixin {
  StoneDao(super.db);

  Stream<List<StoneStateEntry>> watchAllStoneStates() =>
      select(stoneStates).watch();

  Future<List<StoneStateEntry>> getAllStoneStates() =>
      select(stoneStates).get();

  Future<void> upsertStoneState(StoneStatesCompanion entry) async {
    await into(stoneStates).insertOnConflictUpdate(entry);
  }

  Future<void> markUnlockAnimationPlayed(String stoneId) async {
    await (update(stoneStates)..where((t) => t.stoneId.equals(stoneId)))
        .write(const StoneStatesCompanion(unlockAnimationPlayed: Value(1)));
  }

  Stream<List<BadgeStateEntry>> watchAllBadgeStates() =>
      select(badgeStates).watch();

  Future<List<BadgeStateEntry>> getAllBadgeStates() =>
      select(badgeStates).get();

  Future<void> upsertBadgeState(BadgeStatesCompanion entry) async {
    await into(badgeStates).insertOnConflictUpdate(entry);
  }

  Stream<ExoStateEntry?> watchExoState() =>
      (select(exoStates)..where((t) => t.id.equals(1))).watchSingleOrNull();

  Future<ExoStateEntry?> getExoState() =>
      (select(exoStates)..where((t) => t.id.equals(1))).getSingleOrNull();

  Future<void> ensureExoRow() async {
    final existing = await getExoState();
    if (existing == null) {
      await into(exoStates).insertOnConflictUpdate(
        const ExoStatesCompanion(id: Value(1)),
      );
    }
  }

  Future<void> markDeployCompleted(int timestampMs) async {
    await ensureExoRow();
    await (update(exoStates)..where((t) => t.id.equals(1))).write(
      ExoStatesCompanion(deployCompletedAt: Value(timestampMs)),
    );
  }

  Future<void> markTrialCompleted(int timestampMs) async {
    await ensureExoRow();
    await (update(exoStates)..where((t) => t.id.equals(1))).write(
      ExoStatesCompanion(trialCompletedAt: Value(timestampMs)),
    );
  }
}
