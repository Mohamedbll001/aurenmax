import 'dart:async';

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

  testWidgets('rapid reminder toggles open one permission prompt', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final scheduler = _DelayedPermissionScheduler();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          notificationSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SingleChildScrollView(child: RemindersCard())),
        ),
      ),
    );
    await settle(tester);
    final plan = find.byKey(const ValueKey('switch-plan'));
    final water = find.byKey(const ValueKey('switch-water'));
    await tester.tap(plan);
    await tester.tap(water);
    await tester.pump();
    expect(tester.widget<Switch>(plan).onChanged, isNull);
    expect(tester.widget<Switch>(water).onChanged, isNull);
    expect(scheduler.permissionChecks, 1);
    scheduler.systemCheck.complete(false);
    await tester.pumpAndSettle();
    expect(find.text('Allow notifications?'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(plan).onChanged, isNotNull);
    expect(scheduler.requests, 0);
    await disposeApp(tester);
  });
}

class _DelayedPermissionScheduler extends FakeScheduler {
  final systemCheck = Completer<bool>();
  int permissionChecks = 0;

  @override
  Future<bool> notificationsAllowed() {
    permissionChecks++;
    return systemCheck.future;
  }
}
