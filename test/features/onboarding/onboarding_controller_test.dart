import 'dart:convert';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/onboarding/application/onboarding_controller.dart';
import 'package:aurenmax/features/onboarding/domain/onboarding_constants.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 27)),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  OnboardingController ctrl() =>
      container.read(onboardingControllerProvider.notifier);

  void grantAll() {
    ctrl()
      ..setPrivacyLocal(true)
      ..setNotMedicalAdvice(true)
      ..setAiEstimates(true);
  }

  test('success writes 3 consents and the profile', () async {
    ctrl()
      ..setBirthYear(1995)
      ..setDisplayName('  Goblin  ')
      ..toggleGoal('skin')
      ..toggleGoal('sleep');
    grantAll();

    expect(await ctrl().complete(), OnboardingResult.success);

    final consents = await db.consentDao.all();
    expect(consents.map((c) => c.consentType), ConsentTypes.all);
    expect(consents.every((c) => c.granted), isTrue);
    expect(consents.every((c) => c.policyVersion == policyVersion), isTrue);

    final profile = await db.profileDao.getProfile();
    expect(profile!.onboardingDone, isTrue);
    expect(profile.birthYear, 1995);
    expect(profile.displayName, 'Goblin');
    expect(jsonDecode(profile.goalsJson), ['skin', 'sleep']);
  });

  test('under 18 writes nothing', () async {
    ctrl().setBirthYear(2010);
    grantAll();

    expect(await ctrl().complete(), OnboardingResult.underAge);
    expect(await db.consentDao.all(), isEmpty);
    expect(await db.profileDao.getProfile(), isNull);
  });

  test('missing consent writes nothing', () async {
    ctrl()
      ..setBirthYear(1995)
      ..setPrivacyLocal(true)
      ..setNotMedicalAdvice(true);

    expect(await ctrl().complete(), OnboardingResult.missingConsent);
    expect(await db.consentDao.all(), isEmpty);
    expect(await db.profileDao.getProfile(), isNull);
  });

  test('no birth year is invalid', () async {
    grantAll();
    expect(await ctrl().complete(), OnboardingResult.invalidYear);
    expect(await db.consentDao.all(), isEmpty);
  });

  test('empty name is saved as null', () async {
    ctrl()
      ..setBirthYear(1995)
      ..setDisplayName('   ');
    grantAll();

    await ctrl().complete();
    expect((await db.profileDao.getProfile())!.displayName, isNull);
  });
}
