/// What the app needs from the notification plugin. The real implementation
/// (flutter_local_notifications) lives in one adapter file; tests use a fake.
abstract class NotificationScheduler {
  Future<bool> notificationsAllowed();

  /// Shows the system permission prompt (Android 13+). Returns the result.
  Future<bool> requestPermission();

  /// Repeats every day at [hour]:[minute] local time.
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  });

  Future<void> cancel(int id);
}
