import '../../../core/database/app_database.dart';
import '../../../core/date_key.dart';
import '../../gamification/application/gamification_service.dart';
import '../domain/skincare_routine.dart';

class RoutineStore {
  const RoutineStore(this.db);

  final AppDatabase db;

  Stream<List<RoutineStep>> watchSteps(RoutineTime time) => db.settingsDao
      .watchValue(_stepKey(time))
      .map((encoded) => _decode(time, encoded));

  List<RoutineStep> _decode(RoutineTime time, String? encoded) {
    final selected = encoded?.split(',');
    if (selected == null) return time.available;
    return time.available
        .where((step) => selected.contains(step.name))
        .toList();
  }

  Future<void> select(RoutineTime time, RoutineStep step, bool enabled) {
    if (!time.available.contains(step)) return Future.value();
    return db.transaction(() async {
      final selected = _decode(
        time,
        await db.settingsDao.getValue(_stepKey(time)),
      );
      final steps = [
        for (final candidate in time.available)
          if (candidate == step ? enabled : selected.contains(candidate))
            candidate.name,
      ];
      await db.settingsDao.setValue(_stepKey(time), steps.join(','));
    });
  }

  Stream<bool> watchCompletion(RoutineTime time, String day) => db.settingsDao
      .watchValue(_completionKey(time, day))
      .map((value) => value == '1');

  Future<void> complete(RoutineTime time, String day) {
    return db.transaction(() async {
      final steps = _decode(
        time,
        await db.settingsDao.getValue(_stepKey(time)),
      );
      if (steps.isEmpty) return;
      final key = _completionKey(time, day);
      if (await db.settingsDao.getValue(key) == '1') return;
      await db.settingsDao.setValue(key, '1');
      final tasks = await db.dailyTasksDao.tasksFor(day);
      if (tasks.any((task) => task.taskKey == time.taskKey && !task.done)) {
        await GamificationService(db).completeTask(day, time.taskKey);
      }
    });
  }

  Stream<SkinObservation?> watchObservation(String day) =>
      db.settingsDao.watchValue(_observationKey(day)).map(_observation);

  Stream<List<({DateTime day, SkinObservation note})>> watchRecent(
    String today,
  ) {
    final end = DateTime.parse(today);
    final start = dateKey(DateTime(end.year, end.month, end.day - 29));
    return db.settingsDao
        .watchRange(_observationKey(start), _observationKey(today))
        .map(
          (rows) => [
            for (final row in rows)
              if (DateTime.tryParse(
                    row.key.substring(_observationPrefix.length),
                  )
                  case final date?)
                if (_observation(row.value) case final note?)
                  (day: date, note: note),
          ],
        );
  }

  SkinObservation? _observation(String? value) =>
      SkinObservation.values.where((item) => item.name == value).firstOrNull;

  Future<void> recordObservation(
    String day,
    SkinObservation? observation,
  ) async {
    final key = _observationKey(day);
    if (observation == null) {
      await db.settingsDao.deleteValue(key);
    } else {
      await db.settingsDao.setValue(key, observation.name);
    }
  }

  static String _stepKey(RoutineTime time) => 'skin_routine_${time.name}';
  static String _completionKey(RoutineTime time, String day) =>
      'skin_done_${time.name}_$day';
  static const _observationPrefix = 'skin_appearance_';
  static String _observationKey(String day) => '$_observationPrefix$day';
}
