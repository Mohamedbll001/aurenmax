import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../localization/application/language_providers.dart';
import '../data/local_notifications_scheduler.dart';
import 'notification_scheduler.dart';
import 'reminders_service.dart';

final notificationSchedulerProvider = Provider<NotificationScheduler>(
  (ref) => LocalNotificationsScheduler(
    messages: () => ref.read(appMessagesProvider),
  ),
);

final remindersServiceProvider = FutureProvider<RemindersService>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return RemindersService(
    db,
    ref.watch(notificationSchedulerProvider),
    messages: () => ref.read(appMessagesProvider),
  );
});

/// Reapplies the saved schedule at startup and after locale changes.
final remindersBootProvider = FutureProvider<void>((ref) async {
  final language = ref.watch(languageChoiceProvider.future);
  final service = ref.watch(remindersServiceProvider.future);
  ref.watch(appMessagesProvider);
  await language;
  await (await service).reapplyFromStorage();
});
