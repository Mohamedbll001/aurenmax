import 'package:aurenmax/app/app_brand.dart';
import 'package:aurenmax/app/database_gate.dart';
import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/core/database/database_key_store.dart';
import 'package:aurenmax/core/database/encrypted_database_store.dart';
import 'package:aurenmax/features/reminders/application/reminders_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features/reminders/reminders_service_test.dart' show FakeScheduler;

class _RecoveryStore extends EncryptedDatabaseStore {
  _RecoveryStore() : super(DatabaseKeyStore());
  int resets = 0;

  @override
  Future<void> reset() async {
    resets++;
  }
}

void main() {
  testWidgets('shows the child once the database is ready', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWith((ref) async => db)],
        child: const DatabaseGate(child: MaterialApp(home: Text('ready'))),
      ),
    );
    expect(find.text('ready'), findsNothing);
    expect(find.byType(AppBrandLockup), findsOneWidget);

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();

    expect(find.text('ready'), findsOneWidget);
    final count = await tester.runAsync(
      () => db.settingsDao.getValue('launch_count'),
    );
    expect(count, '1');
  });

  testWidgets('reset requires confirmation and never displays the exception', (
    tester,
  ) async {
    final store = _RecoveryStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          encryptedDatabaseStoreProvider.overrideWithValue(store),
          notificationSchedulerProvider.overrideWithValue(FakeScheduler()),
          launchCountProvider.overrideWith((ref) async {
            if (store.resets == 0) throw StateError('private exception');
            return 1;
          }),
        ],
        child: const DatabaseGate(child: MaterialApp(home: Text('ready'))),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('private exception'), findsNothing);
    await tester.tap(find.text('Erase local data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.resets, 0);

    await tester.tap(find.text('Erase local data'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Erase local data'));
    await tester.pumpAndSettle();
    expect(store.resets, 1);
    expect(find.text('ready'), findsOneWidget);
  });
}
