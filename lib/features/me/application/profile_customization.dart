import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../onboarding/domain/onboarding_constants.dart';

enum ProfileAvatar { star, moon, leaf, peak }

const _avatarKey = 'profile_avatar';

final profileAvatarProvider = StreamProvider<ProfileAvatar>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.settingsDao
      .watchValue(_avatarKey)
      .map(
        (value) =>
            ProfileAvatar.values
                .where((avatar) => avatar.name == value)
                .firstOrNull ??
            ProfileAvatar.star,
      );
});

final profileEditorProvider = FutureProvider<ProfileEditor>((ref) async {
  return ProfileEditor(await ref.watch(appDatabaseProvider.future));
});

class ProfileEditor {
  const ProfileEditor(this.db);

  final AppDatabase db;

  Future<void> save(String nickname, ProfileAvatar avatar) {
    final text = String.fromCharCodes(
      nickname.trim().runes.take(maxDisplayNameLength),
    );
    return db.transaction(() async {
      await db.profileDao.saveProfile(
        UserProfilesCompanion(displayName: Value(text.isEmpty ? null : text)),
      );
      await db.settingsDao.setValue(_avatarKey, avatar.name);
    });
  }
}
