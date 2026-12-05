import 'package:drift/drift.dart';

import '../../../features/coach_memory/domain/memory_rules.dart';
import '../app_database.dart';
import '../tables.dart';

part 'coach_memories_dao.g.dart';

@DriftAccessor(tables: [CoachMemories])
class CoachMemoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CoachMemoriesDaoMixin {
  CoachMemoriesDao(super.db);

  Stream<List<CoachMemory>> watchAll() => (select(
    coachMemories,
  )..orderBy([(row) => OrderingTerm.desc(row.id)])).watch();

  Future<List<CoachMemory>> enabledForContext() =>
      (select(coachMemories)
            ..where((row) => row.enabled)
            ..orderBy([(row) => OrderingTerm.desc(row.id)])
            ..limit(maxContextMemories))
          .get();

  Future<MemoryWriteResult> save({
    int? id,
    required MemoryCategory category,
    required String text,
    required bool enabled,
  }) async {
    final clean = normalizeMemory(text);
    final result = validateMemory(clean);
    if (result != MemoryWriteResult.saved) return result;
    if (id != null) {
      final updated =
          await (update(
            coachMemories,
          )..where((row) => row.id.equals(id))).write(
            CoachMemoriesCompanion(
              category: Value(category.name),
              content: Value(clean),
              enabled: Value(enabled),
            ),
          );
      return updated == 0 ? MemoryWriteResult.missing : MemoryWriteResult.saved;
    }
    return transaction(() async {
      final count = coachMemories.id.count();
      final rows = await (selectOnly(
        coachMemories,
      )..addColumns([count])).getSingle();
      if (rows.read(count)! >= maxCoachMemories) {
        return MemoryWriteResult.atLimit;
      }
      await into(coachMemories).insert(
        CoachMemoriesCompanion.insert(
          category: category.name,
          content: clean,
          enabled: Value(enabled),
        ),
      );
      return MemoryWriteResult.saved;
    });
  }

  Future<int> setEnabled(int id, bool enabled) =>
      (update(coachMemories)..where((row) => row.id.equals(id))).write(
        CoachMemoriesCompanion(enabled: Value(enabled)),
      );

  Future<int> deleteMemory(int id) =>
      (delete(coachMemories)..where((row) => row.id.equals(id))).go();

  Future<int> deleteAll() => delete(coachMemories).go();
}
