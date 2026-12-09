import 'package:aurenmax/app/app.dart';
import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/onboarding/application/onboarding_controller.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lets real async work (database) finish, then pumps a bounded number of
/// frames. Bounded on purpose: never wait for an endless animation.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(seconds: 1));
}

/// Starts the whole app with an in-memory database.
Future<AppDatabase> pumpAurenMax(
  WidgetTester tester, {
  bool onboarded = false,
  DateTime Function()? clock,
}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(() => tester.runAsync(db.close));
  if (onboarded) {
    await tester.runAsync(
      () => db.profileDao.saveProfile(
        const UserProfilesCompanion(
          birthYear: Value(1995),
          onboardingDone: Value(true),
        ),
      ),
    );
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        clockProvider.overrideWithValue(clock ?? () => DateTime(2026, 11, 27)),
      ],
      child: const AurenMaxApp(),
    ),
  );
  await settle(tester);
  return db;
}

/// Call at the END of every widget test that used [pumpAurenMax].
/// Unmounts the app and lets drift's zero-duration cleanup timer fire
/// before the test finishes (otherwise: "A Timer is still pending").
Future<void> disposeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}
