import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/date_key.dart';
import '../../onboarding/application/onboarding_controller.dart';
import '../domain/plan_generator.dart';

/// Today's date key. Invalidate it when the app resumes (new day).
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

/// Creates today's plan if missing, then streams today's tasks.
final todayTasksProvider = StreamProvider<List<DailyTask>>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  final key = ref.watch(todayKeyProvider);
  final now = ref.read(clockProvider)();

  final profile = await db.profileDao.getProfile();
  final plan = buildPlan(goals: parseGoals(profile?.goalsJson), date: now);
  await db.dailyTasksDao.createPlanIfMissing(
    key,
    plan.map((t) => t.key).toList(),
  );
  yield* db.dailyTasksDao.watchTasksFor(key);
});
