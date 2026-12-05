import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/reminders/application/reminders_providers.dart';
import 'package:aurenmax/features/reminders/domain/reminder_models.dart';
import 'package:aurenmax/features/reminders/presentation/reminders_card.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'reminders_service_test.dart' show FakeScheduler;

void main() {
  testWidgets('turning a reminder on asks first, then the system', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final scheduler = FakeScheduler(allowed: false, grantOnRequest: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          notificationSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: Scaffold(body: SingleChildScrollView(child: RemindersCard())),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    expect(find.text('Daily plan'), findsOneWidget);

    // Say "Not now": the system prompt is never shown.
    await tester.tap(find.byKey(const ValueKey('switch-plan')));
    await tester.pumpAndSettle();
    expect(find.text('Allow notifications?'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(scheduler.requests, 0);
    expect(scheduler.scheduled, isEmpty);

    // Say "Allow": the system prompt is shown once and the reminder is set.
    await tester.tap(find.byKey(const ValueKey('switch-plan')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Allow'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(scheduler.requests, 1);
    expect(scheduler.scheduled.keys, {ReminderKind.plan.id});
    await disposeApp(tester);
  });
}
