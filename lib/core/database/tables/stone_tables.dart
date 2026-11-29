import 'package:drift/drift.dart';

/// Stores only unlock timestamp, highest seen stage, and animation-played flag
/// for each Stone. Progress is always recomputed from solve history.
@DataClassName('StoneStateEntry')
class StoneStates extends Table {
  @override
  String get tableName => 'stone_state';

  TextColumn get stoneId => text()();
  IntColumn get unlockedAt => integer().nullable()();
  IntColumn get stageSeen => integer().withDefault(const Constant(0))();
  IntColumn get unlockAnimationPlayed =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {stoneId};
}

/// Stores earned timestamps for rarity badges (derived by the badge evaluator).
@DataClassName('BadgeStateEntry')
class BadgeStates extends Table {
  @override
  String get tableName => 'badge_state';

  TextColumn get badgeId => text()();
  IntColumn get earnedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {badgeId};
}

/// Single-row state table tracking Deploy finale and Production Trial completion.
@DataClassName('ExoStateEntry')
class ExoStates extends Table {
  @override
  String get tableName => 'exo_state';

  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get deployCompletedAt => integer().nullable()();
  IntColumn get trialCompletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
