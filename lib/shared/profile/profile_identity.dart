/// Local-only profile identity presets. These are UI choices stored in the
/// existing encrypted settings table; no account or network profile exists.
enum ProfileAvatar { star, moon, leaf, peak, flame, crown }

enum ProfileBanner { aurora, ember, tide, midnight }

/// Existing key: keep the name so earlier selections stay valid.
const String profileAvatarSettingKey = 'profile_avatar';

/// New key for the banner preset.
const String profileBannerSettingKey = 'profile_banner';

ProfileAvatar parseProfileAvatar(String? value) =>
    ProfileAvatar.values.where((avatar) => avatar.name == value).firstOrNull ??
    ProfileAvatar.star;

ProfileBanner parseProfileBanner(String? value) =>
    ProfileBanner.values.where((banner) => banner.name == value).firstOrNull ??
    ProfileBanner.aurora;
