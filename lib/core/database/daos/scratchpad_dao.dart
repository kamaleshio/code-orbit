import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/tables/scratchpad_notes_table.dart';
import 'package:codeorbit/core/database/tables/sketches_table.dart';
import 'package:drift/drift.dart';

part 'scratchpad_dao.g.dart';

@DriftAccessor(tables: [ScratchpadNotes, Sketches])
class ScratchpadDao extends DatabaseAccessor<AppDatabase>
    with _$ScratchpadDaoMixin {
  ScratchpadDao(super.db);

  // Notes
  Future<ScratchpadNoteEntry?> getNote(String problemId) {
    return (select(scratchpadNotes)
          ..where((t) => t.problemId.equals(problemId)))
        .getSingleOrNull();
  }

  Stream<ScratchpadNoteEntry?> watchNote(String problemId) {
    return (select(scratchpadNotes)
          ..where((t) => t.problemId.equals(problemId)))
        .watchSingleOrNull();
  }

  Future<void> upsertNote({
    required String problemId,
    required String platform,
    required String slug,
    required String notes,
  }) {
    return into(scratchpadNotes).insertOnConflictUpdate(
      ScratchpadNotesCompanion(
        problemId: Value(problemId),
        platform: Value(platform),
        slug: Value(slug),
        notes: Value(notes),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // Sketches
  Future<List<SketchEntry>> getSketchesForProblem(String problemSlug) {
    return (select(sketches)
          ..where((t) => t.problemSlug.equals(problemSlug))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Stream<List<SketchEntry>> watchSketchesForProblem(String problemSlug) {
    return (select(sketches)
          ..where((t) => t.problemSlug.equals(problemSlug))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Future<void> upsertSketch(SketchesCompanion sketch) {
    return into(sketches).insertOnConflictUpdate(sketch);
  }

  Future<int> deleteSketch(String id) {
    return (delete(sketches)..where((t) => t.id.equals(id))).go();
  }
}
