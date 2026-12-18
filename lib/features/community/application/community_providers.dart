import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/date_key.dart';
import '../../gamification/application/gamification_service.dart';
import '../../today/application/today_providers.dart';

/// XP earned from completed tasks during the current local calendar week.
///
/// Reads the existing xp_events table directly without changing the schema or
/// DAO. Task XP source ids start with their yyyy-MM-dd day, so the wall-clock
/// `createdAt` column is not needed to attribute XP to a day.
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
  yield* db.select(db.xpEvents).watch().map((rows) {
    var total = 0;
    for (final row in rows) {
      if (row.sourceType != taskSourceType) continue;
      final separator = row.sourceId.indexOf(':');
      if (separator <= 0) continue;
      final day = row.sourceId.substring(0, separator);
      if (day.compareTo(start) >= 0 && day.compareTo(end) < 0) {
        total += row.xp;
      }
    }
    return total;
  });
});
