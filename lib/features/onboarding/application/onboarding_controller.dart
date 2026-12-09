import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../domain/age_gate.dart';
import '../domain/onboarding_constants.dart';
import 'onboarding_done_provider.dart';

export 'onboarding_done_provider.dart' show clockProvider;

enum OnboardingResult {
  success,
  invalidDate,
  underAge,
  missingConsent,
  storageFailure,
}

class OnboardingState {
  final DateTime? birthDate;
  final bool privacyLocal;
  final bool notMedicalAdvice;
  final bool aiEstimates;
  final String displayName;
  final Set<String> goals;

  const OnboardingState({
    this.birthDate,
    this.privacyLocal = false,
    this.notMedicalAdvice = false,
    this.aiEstimates = false,
    this.displayName = '',
    this.goals = const {},
  });

  bool get allConsentsGranted =>
      privacyLocal && notMedicalAdvice && aiEstimates;

  OnboardingState copyWith({
    bool? privacyLocal,
    bool? notMedicalAdvice,
    bool? aiEstimates,
    String? displayName,
    Set<String>? goals,
  }) => OnboardingState(
    birthDate: birthDate,
    privacyLocal: privacyLocal ?? this.privacyLocal,
    notMedicalAdvice: notMedicalAdvice ?? this.notMedicalAdvice,
    aiEstimates: aiEstimates ?? this.aiEstimates,
    displayName: displayName ?? this.displayName,
    goals: goals ?? this.goals,
  );
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void setBirthDate(DateTime? date) => state = OnboardingState(
    birthDate: date,
    privacyLocal: state.privacyLocal,
    notMedicalAdvice: state.notMedicalAdvice,
    aiEstimates: state.aiEstimates,
    displayName: state.displayName,
    goals: state.goals,
  );

  void setPrivacyLocal(bool v) => state = state.copyWith(privacyLocal: v);
  void setNotMedicalAdvice(bool v) =>
      state = state.copyWith(notMedicalAdvice: v);
  void setAiEstimates(bool v) => state = state.copyWith(aiEstimates: v);
  void setDisplayName(String v) => state = state.copyWith(displayName: v);

  void toggleGoal(String goal) {
    final next = {...state.goals};
    if (!next.remove(goal)) next.add(goal);
    state = state.copyWith(goals: next);
  }

  /// Validates everything, then writes consents + profile in ONE transaction.
  /// Writes nothing unless the result is [OnboardingResult.success].
  Future<OnboardingResult> complete() async {
    final now = ref.read(clockProvider)();
    final s = state;

    final date = s.birthDate;
    if (date == null || !isValidBirthDate(date, now)) {
      return OnboardingResult.invalidDate;
    }
    if (!isAdult(date, now)) return OnboardingResult.underAge;
    if (!s.allConsentsGranted) return OnboardingResult.missingConsent;

    try {
      final db = await ref.read(appDatabaseProvider.future);
      await _save(db, s, date.year);
    } catch (_) {
      return OnboardingResult.storageFailure;
    }
    setBirthDate(null);
    ref.read(onboardingDoneProvider.notifier).markDone();
    return OnboardingResult.success;
  }

  /// Re-checks a legacy profile without changing its goals, consents or history.
  Future<void> confirmExistingAge(DateTime date) async {
    if (!isAdult(date, ref.read(clockProvider)())) return;
    if (await ref.read(onboardingDoneProvider.future) !=
        OnboardingAccess.confirmAge) {
      return;
    }
    final db = await ref.read(appDatabaseProvider.future);
    await db.transaction(() async {
      await db.profileDao.saveProfile(
        UserProfilesCompanion(birthYear: Value(date.year)),
      );
      await db.settingsDao.setValue(adultConfirmationSetting, '1');
    });
    ref.read(onboardingDoneProvider.notifier).markDone();
  }

  Future<void> _save(AppDatabase db, OnboardingState s, int year) {
    final name = s.displayName.trim();
    final trimmed = name.length > maxDisplayNameLength
        ? name.substring(0, maxDisplayNameLength)
        : name;
    final goals = OnboardingGoals.all.where(s.goals.contains).toList();

    return db.transaction(() async {
      for (final type in ConsentTypes.all) {
        await db.consentDao.record(
          consentType: type,
          granted: true,
          policyVersion: policyVersion,
        );
      }
      await db.profileDao.saveProfile(
        UserProfilesCompanion(
          displayName: Value(trimmed.isEmpty ? null : trimmed),
          birthYear: Value(year),
          goalsJson: Value(jsonEncode(goals)),
          onboardingDone: const Value(true),
        ),
      );
      await db.settingsDao.setValue(adultConfirmationSetting, '1');
    });
  }
}
