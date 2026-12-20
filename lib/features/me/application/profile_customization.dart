import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../shared/profile/profile_identity.dart';
import '../../onboarding/domain/onboarding_constants.dart';

export '../../../shared/profile/profile_identity.dart';

final profileAvatarProvider = StreamProvider<ProfileAvatar>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.settingsDao
      .watchValue(profileAvatarSettingKey)
      .map(parseProfileAvatar);
});

final profileBannerProvider = StreamProvider<ProfileBanner>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.settingsDao
      .watchValue(profileBannerSettingKey)
      .map(parseProfileBanner);
});

final profileEditorProvider = FutureProvider<ProfileEditor>((ref) async {
  return ProfileEditor(await ref.watch(appDatabaseProvider.future));
});

class ProfileEditor {
  const ProfileEditor(this.db);

  final AppDatabase db;

  Future<void> save(
    String nickname,
    ProfileAvatar avatar, [
    ProfileBanner banner = ProfileBanner.aurora,
  ]) {
    final text = String.fromCharCodes(
      nickname.trim().runes.take(maxDisplayNameLength),
    );
    return db.transaction(() async {
      await db.profileDao.saveProfile(
        UserProfilesCompanion(displayName: Value(text.isEmpty ? null : text)),
      );
      await db.settingsDao.setValue(profileAvatarSettingKey, avatar.name);
      await db.settingsDao.setValue(profileBannerSettingKey, banner.name);
    });
  }
}
