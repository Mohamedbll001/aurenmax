import '../domain/reminder_models.dart';

typedef ScheduledReminder = ({
  int id,
  String title,
  String body,
  ClockTime time,
});

abstract class NotificationScheduler {
  Future<bool> notificationsAllowed();

  /// Shows the system permission prompt (Android 13+). Returns the result.
  Future<bool> requestPermission();

  /// Replaces the device's entire schedule, including reminders to remove.
  Future<void> replace({
    required QuietHours quiet,
    required List<ScheduledReminder> reminders,
  });
}
