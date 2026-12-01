import 'package:aurenmax/features/localization/domain/language_choice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('the language can be changed and is saved', (tester) async {
    final db = await pumpAurenMax(tester, onboarded: true);

    await tester.tap(find.text('Me'));
    await settle(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('lang-fr')));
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
}
