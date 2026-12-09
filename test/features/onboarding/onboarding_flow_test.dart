import 'package:aurenmax/core/database/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

Future<void> _goToAgePage(WidgetTester tester) async {
  await tester.tap(find.text('Get started'));
  await tester.pumpAndSettle();
}

Future<void> _enterDate(WidgetTester tester, String year) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), year);
  await tester.enterText(fields.at(1), '١٢');
  await tester.enterText(fields.at(2), '٠١');
  await tester.pumpAndSettle();
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('under 18 sees the 18+ screen and nothing is saved', (
    tester,
  ) async {
    final AppDatabase db = await pumpAurenMax(tester);

    await _goToAgePage(tester);
    await _enterDate(tester, '٢٠٠٨');

    expect(find.text('AurenMax is 18+ only'), findsOneWidget);
    expect(await tester.runAsync(() => db.consentDao.all()), isEmpty);
    expect(await tester.runAsync(() => db.profileDao.getProfile()), isNull);

    await disposeApp(tester);
  });

  testWidgets('a failed final write rolls back and Finish can be retried', (
    tester,
  ) async {
    final db = await pumpAurenMax(tester);
    await tester.runAsync(
      () => db.customStatement(
        "CREATE TEMP TRIGGER fail_confirmation BEFORE INSERT ON app_settings "
        "WHEN NEW.key = 'adult_confirmed_v1' "
        "BEGIN SELECT RAISE(ABORT, 'fixture failure'); END",
      ),
    );

    await _goToAgePage(tester);
    await _enterDate(tester, '1995');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(CheckboxListTile).at(i));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Retry name');
    await tester.tap(find.text('Skin'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Finish'));
    await settle(tester);

    expect(find.textContaining('Your entries are still here'), findsOneWidget);
    expect(find.text('Retry name'), findsOneWidget);
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Skin'))
          .selected,
      isTrue,
    );
    expect(await tester.runAsync(db.profileDao.getProfile), isNull);
    expect(await tester.runAsync(db.consentDao.all), isEmpty);

    await tester.runAsync(
      () => db.customStatement('DROP TRIGGER fail_confirmation'),
    );
    await tester.tap(find.text('Finish'));
    await settle(tester);

    expect(find.text('Drink water through the day'), findsOneWidget);
    final profile = await tester.runAsync(db.profileDao.getProfile);
    expect(profile?.displayName, 'Retry name');
    expect(profile?.goalsJson, '["skin"]');
    expect(await tester.runAsync(db.consentDao.all), hasLength(3));
    await disposeApp(tester);
  });

  testWidgets('full flow saves everything and lands on Today', (tester) async {
    final AppDatabase db = await pumpAurenMax(tester);

    await _goToAgePage(tester);
    await _enterDate(tester, '1995');

    // Consent page: accept all three.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(CheckboxListTile).at(i));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Profile page.
    await tester.enterText(find.byType(TextField), 'Goblin');
    await tester.tap(find.text('Skin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await settle(tester);

    expect(find.text('Drink water through the day'), findsOneWidget);

    final profile = await tester.runAsync(() => db.profileDao.getProfile());
    expect(profile!.onboardingDone, isTrue);
    expect(profile.displayName, 'Goblin');
    expect(await tester.runAsync(() => db.consentDao.all()), hasLength(3));

    await disposeApp(tester);
  });
}
