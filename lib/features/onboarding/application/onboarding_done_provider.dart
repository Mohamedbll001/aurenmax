import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../domain/age_gate.dart';
import '../domain/onboarding_constants.dart';

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

enum OnboardingAccess { newProfile, confirmAge, complete }

/// Access is resolved before the router opens any app tab.
/// The router and the app root depend on it.
final onboardingDoneProvider =
    AsyncNotifierProvider<OnboardingDoneNotifier, OnboardingAccess>(
      OnboardingDoneNotifier.new,
    );

class OnboardingDoneNotifier extends AsyncNotifier<OnboardingAccess> {
  @override
  Future<OnboardingAccess> build() async {
    final now = ref.watch(clockProvider)();
    final db = await ref.watch(appDatabaseProvider.future);
    final profile = await db.profileDao.getProfile();
    if (profile == null || !profile.onboardingDone) {
      return OnboardingAccess.newProfile;
    }
    final confirmed = await db.settingsDao.getValue(adultConfirmationSetting);
    if (confirmed == '1' || legacyYearIsAdult(profile.birthYear, now)) {
      return OnboardingAccess.complete;
    }
    return OnboardingAccess.confirmAge;
  }

  /// Called after the onboarding data was saved in the database.
  Future<void> markDone() async {
    await future;
    state = const AsyncData(OnboardingAccess.complete);
  }
}
