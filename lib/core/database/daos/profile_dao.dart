import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'profile_dao.g.dart';

@DriftAccessor(tables: [UserProfiles])
class ProfileDao extends DatabaseAccessor<AppDatabase> with _$ProfileDaoMixin {
  ProfileDao(super.db);

  Future<UserProfile?> getProfile() =>
      (select(userProfiles)..where((t) => t.id.equals(1))).getSingleOrNull();

  Stream<UserProfile?> watchProfile() =>
      (select(userProfiles)..where((t) => t.id.equals(1))).watchSingleOrNull();

  /// Creates the profile row or updates the given fields.
  Future<void> saveProfile(UserProfilesCompanion data) => into(userProfiles)
      .insertOnConflictUpdate(
        data.copyWith(id: const Value(1), updatedAt: Value(DateTime.now())),
      );

  Future<void> markOnboardingDone() =>
      saveProfile(const UserProfilesCompanion(onboardingDone: Value(true)));
}
