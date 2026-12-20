import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/date_key.dart';
import '../../gamification/domain/level_logic.dart';
import '../../today/application/today_providers.dart';

/// Eligible task XP for Monday through Sunday on the device calendar.
///
/// A future CompetitionWeek uses server acceptance times in UTC. Local awards
/// are private and cannot qualify for that competition.
final weeklyXpProvider = StreamProvider.autoDispose<int>((ref) async* {
  final today = DateTime.parse(ref.watch(todayKeyProvider));
  final monday = DateTime(
    today.year,
    today.month,
    today.day - (today.weekday - 1),
  );
  final start = dateKey(monday);
  final end = dateKey(DateTime(monday.year, monday.month, monday.day + 7));
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.gamificationDao
      .watchTaskCreditCounts(range: (start: start, endExclusive: end))
      .map((counts) => counts.tasks * xpPerTask);
});
