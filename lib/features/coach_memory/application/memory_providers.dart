import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/coach_memories_dao.dart';
import '../../../core/database/database_providers.dart';
import '../domain/memory_context.dart';
import '../domain/memory_rules.dart';

final coachMemoriesProvider = StreamProvider<List<CoachMemory>>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.coachMemoriesDao.watchAll();
});

final coachMemoryActionsProvider = FutureProvider<CoachMemoryActions>((
  ref,
) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return CoachMemoryActions(db.coachMemoriesDao);
});

class CoachMemoryActions {
  CoachMemoryActions(this._dao);

  final CoachMemoriesDao _dao;

  Future<MemoryWriteResult> save({
    int? id,
    required MemoryCategory category,
    required String text,
    required bool enabled,
  }) => _dao.save(id: id, category: category, text: text, enabled: enabled);

  Future<void> setEnabled(int id, bool enabled) async {
    await _dao.setEnabled(id, enabled);
  }

  Future<void> delete(int id) async {
    await _dao.deleteMemory(id);
  }

  Future<void> deleteAll() async {
    await _dao.deleteAll();
  }
}

Future<String?> loadCoachMemoryContext(AppDatabase db) async {
  final enabled = await db.coachMemoriesDao.enabledForContext();
  return encodeMemoryContext(
    enabled.map(
      (memory) => (
        category: MemoryCategory.values.byName(memory.category),
        text: memory.content,
      ),
    ),
  );
}
