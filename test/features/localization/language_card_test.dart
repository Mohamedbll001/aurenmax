import 'package:aurenmax/app/app.dart';
import 'package:aurenmax/app/navigation_bar.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/localization/application/localized_numbers.dart';
import 'package:aurenmax/features/localization/domain/language_choice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('Arabic keyboard digits normalize to ASCII for parsing', () {
    expect(asciiDigits('١٩۹۵-03'), '1995-03');
  });

  testWidgets('the language can be changed and is saved', (tester) async {
    final db = await pumpAurenMax(tester, onboarded: true);

    await tester.tap(find.text('Profile'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('lang-fr')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(find.text('Language'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lang-fr')));
    await settle(tester);
    expect(find.text('Langue'), findsOneWidget);
    expect(
      await tester.runAsync(() => db.settingsDao.getValue(languageSettingKey)),
      'fr',
    );

    await tester.tap(find.byKey(const ValueKey('lang-ar')));
    await settle(tester);
    expect(find.text('اللغة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('اللغة'))),
      TextDirection.rtl,
    );

    await tester.tap(find.byKey(const ValueKey('lang-system')));
    await settle(tester);
    expect(find.text('Language'), findsOneWidget);
    expect(
      await tester.runAsync(() => db.settingsDao.getValue(languageSettingKey)),
      isNull,
    );

    await disposeApp(tester);
  });

  testWidgets('saved Arabic applies after restart and fits a narrow layout', (
    tester,
  ) async {
    final db = await pumpAurenMax(tester, onboarded: true);
    await tester.runAsync(
      () => db.settingsDao.setValue(languageSettingKey, 'ar'),
    );
    await disposeApp(tester);

    tester.view.physicalSize = const Size(340, 760);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWith((ref) async => db)],
        child: const AurenMaxApp(),
      ),
    );
    await settle(tester);

    Finder tab(String label) => find.descendant(
      of: find.byType(AppNavigationBar),
      matching: find.text(label),
    );

    expect(
      Directionality.of(tester.element(tab('الرئيسية'))),
      TextDirection.rtl,
    );
    expect(
      tester.getCenter(tab('الرئيسية')).dx,
      greaterThan(tester.getCenter(tab('حسابي')).dx),
    );
    for (final label in ['الفحص', 'التقدّم', 'حسابي', 'الرئيسية']) {
      await tester.tap(tab(label));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: label);
    }
    await disposeApp(tester);
  });
}
