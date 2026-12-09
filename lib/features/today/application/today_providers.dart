import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/date_key.dart';
import '../../ai/application/ai_providers.dart';
import '../../ai/domain/ai_provider.dart';
import '../../coach_memory/application/memory_providers.dart';
import '../../onboarding/application/onboarding_controller.dart';
import '../data/ai_plan_generator.dart';
import '../domain/plan_generator.dart';

/// Active local calendar day, refreshed by the app lifecycle and day timer.
final todayKeyProvider = Provider<String>(
  (ref) => dateKey(ref.watch(clockProvider)()),
);

final profileProvider = StreamProvider<UserProfile?>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.profileDao.watchProfile();
});

List<String> parseGoals(String? json) {
  if (json == null) return [];
  try {
    final data = jsonDecode(json);
    if (data is List) return data.whereType<String>().toList();
  } catch (_) {}
  return [];
}

final planGeneratorProvider = Provider<PlanGenerator>(
  (ref) => AiPlanGenerator(ref.watch(aiProvider)),
);

/// Generates only a missing day. Disposal cancels in-flight model work.
final todayTasksProvider = StreamProvider.autoDispose<List<DailyTask>>((
  ref,
) async* {
  final database = ref.watch(appDatabaseProvider.future);
  final key = ref.watch(todayKeyProvider);
  final generator = ref.watch(planGeneratorProvider);
  final useMemory = ref.watch(aiProvider) is! UnavailableAiProvider;
  final cancellation = PlanCancellation();
  ref.onDispose(cancellation.cancel);

  final db = await database;
  final existing = await db.dailyTasksDao.tasksFor(key);
  if (existing.isEmpty && !cancellation.isCancelled) {
    final profile = await db.profileDao.getProfile();
    final memory = useMemory ? await loadCoachMemoryContext(db) : null;
    final keys = await generator.generate(
      goals: parseGoals(profile?.goalsJson),
      date: DateTime.parse(key),
      cancellation: cancellation,
      memoryContext: memory,
    );
    if (cancellation.isCancelled) return;
    await db.dailyTasksDao.createPlanIfMissing(key, keys);
  }
  if (!cancellation.isCancelled) yield* db.dailyTasksDao.watchTasksFor(key);
});
