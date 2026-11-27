import 'package:aurenmax/app/database_gate.dart';
import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
