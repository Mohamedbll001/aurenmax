import 'package:aurenmax/features/reminders/data/local_notifications_scheduler.dart';
import 'package:aurenmax/features/reminders/domain/reminder_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sends the requested wall time and quiet policy without a converted timestamp', () async {
    const channel = MethodChannel('aurenmax/reminders');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => calls.add(call),
    );
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final scheduler = LocalNotificationsScheduler();
    await scheduler.replace(
      quiet: QuietHours.defaults,
      reminders: [
        (
          id: 1,
          title: 'Daily plan',
          body: 'One step today',
          time: const ClockTime(9, 45),
        ),
      ],
    );
    expect(calls.single.method, 'replace');
    final payload = calls.single.arguments as Map<Object?, Object?>;
    expect(payload['quietStart'], 1320);
    expect(payload['quietEnd'], 480);
    expect(payload['reminders'], [
      {
        'id': 1,
        'title': 'Daily plan',
        'body': 'One step today',
        'minuteOfDay': 585,
      },
    ]);

    await scheduler.replace(quiet: QuietHours.defaults, reminders: const []);
    expect((calls.last.arguments as Map)['reminders'], isEmpty);
  });
}
