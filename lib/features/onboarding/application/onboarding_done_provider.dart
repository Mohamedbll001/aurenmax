import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';

/// Whether onboarding is finished. Read once from the encrypted database.
/// The router and the app root depend on it.
final onboardingDoneProvider =
    AsyncNotifierProvider<OnboardingDoneNotifier, bool>(
      OnboardingDoneNotifier.new,
    );

class OnboardingDoneNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final db = await ref.watch(appDatabaseProvider.future);
    final profile = await db.profileDao.getProfile();
    return profile?.onboardingDone ?? false;
  }

  /// Called after the onboarding data was saved in the database.
  Future<void> markDone() async {
    await future;
    state = const AsyncData(true);
  }
}
