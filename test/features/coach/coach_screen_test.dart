import 'package:aurenmax/l10n/app_localizations.dart';

import 'dart:async';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/ai/application/ai_providers.dart';
import 'package:aurenmax/features/coach/presentation/coach_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_ai.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('sends a message and shows the reply', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    final ai = FakeAi();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          aiProvider.overrideWithValue(ai),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: CoachScreen(),
        ),
      ),
    );
    await settle(tester);
    expect(find.text('How can I sleep better?'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('coach-input')),
      'Hi coach',
    );
    await tester.tap(find.byKey(const ValueKey('coach-send')));
    await settle(tester);
    expect(find.text('Hi coach'), findsOneWidget);
    expect(find.byKey(const ValueKey('coach-stop')), findsOneWidget);

    ai.reply.add('Hello!');
    await settle(tester);
    expect(find.text('Hello!'), findsNothing);
    expect(find.byKey(const ValueKey('coach-stop')), findsOneWidget);
    unawaited(ai.reply.close());
    await settle(tester);
    expect(find.text('Hello!'), findsOneWidget);
    expect(find.byKey(const ValueKey('coach-send')), findsOneWidget);

    await disposeApp(tester);
  });
}
