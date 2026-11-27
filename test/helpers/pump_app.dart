import 'package:aurenmax/app/app.dart';
import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/onboarding/application/onboarding_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lets real async work (database) finish, then settles the widget tree.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pumpAndSettle();
}

/// Starts the whole app with an in-memory database.
Future<AppDatabase> pumpAurenMax(
  WidgetTester tester, {
  bool onboarded = false,
}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  if (onboarded) {
    await tester.runAsync(() => db.profileDao.markOnboardingDone());
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 27)),
      ],
      child: const AurenMaxApp(),
    ),
  );
  await settle(tester);
  return db;
}
