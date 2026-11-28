import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../data/local_notifications_scheduler.dart';
import 'notification_scheduler.dart';
import 'reminders_service.dart';

final notificationSchedulerProvider = Provider<NotificationScheduler>(
  (ref) => LocalNotificationsScheduler(),
);

final remindersServiceProvider = FutureProvider<RemindersService>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return RemindersService(db, ref.watch(notificationSchedulerProvider));
});

/// Runs once at app start: puts the saved reminders back on the schedule.
final remindersBootProvider = FutureProvider<void>((ref) async {
  final service = await ref.watch(remindersServiceProvider.future);
  await service.reapplyFromStorage();
});
