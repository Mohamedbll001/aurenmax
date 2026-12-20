import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../app/ui/profile_art.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/domain/onboarding_constants.dart';
import '../application/profile_customization.dart';

Future<void> showProfileEditSheet(
  BuildContext context, {
  required String? name,
  required ProfileAvatar avatar,
  required ProfileBanner banner,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _ProfileEditSheet(name: name, avatar: avatar, banner: banner),
);

String profileAvatarLabel(AppLocalizations l10n, ProfileAvatar avatar) =>
    switch (avatar) {
      ProfileAvatar.star => l10n.profileAvatarStar,
      ProfileAvatar.moon => l10n.profileAvatarMoon,
      ProfileAvatar.leaf => l10n.profileAvatarLeaf,
      ProfileAvatar.peak => l10n.profileAvatarPeak,
      ProfileAvatar.flame => l10n.profileAvatarFlame,
      ProfileAvatar.crown => l10n.profileAvatarCrown,
    };

String profileBannerLabel(AppLocalizations l10n, ProfileBanner banner) =>
    switch (banner) {
      ProfileBanner.aurora => l10n.profileBannerAurora,
      ProfileBanner.ember => l10n.profileBannerEmber,
      ProfileBanner.tide => l10n.profileBannerTide,
      ProfileBanner.midnight => l10n.profileBannerMidnight,
    };

class _ProfileEditSheet extends ConsumerStatefulWidget {
  const _ProfileEditSheet({
    required this.name,
    required this.avatar,
    required this.banner,
  });

  final String? name;
  final ProfileAvatar avatar;
  final ProfileBanner banner;

  @override
  ConsumerState<_ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends ConsumerState<_ProfileEditSheet> {
  late final _name = TextEditingController(text: widget.name);
  late var _avatar = widget.avatar;
  late var _banner = widget.banner;
  var _saving = false;
  var _error = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = false;
    });
    try {
      final editor = await ref.read(profileEditorProvider.future);
      if (!mounted) return;
      await editor.save(_name.text, _avatar, _banner);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final previewName = _name.text.trim().isEmpty
        ? l10n.tabProfile
        : _name.text.trim();
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + keyboard),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(
              title: l10n.profileCustomize,
              icon: Icons.edit_outlined,
            ),
            const SizedBox(height: 14),
            ProfileBannerSurface(
              banner: _banner,
              radius: 22,
              padding: const EdgeInsets.all(14),
              scrim: true,
              child: Row(
                children: [
                  ProfileAvatarArt(avatar: _avatar, size: 54),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      previewName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.h2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const ValueKey('profile-name'),
              controller: _name,
              enabled: !_saving,
              maxLength: maxDisplayNameLength,
              decoration: InputDecoration(labelText: l10n.nickname),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            Text(l10n.profileBanner, style: AppTypography.h3),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final banner in ProfileBanner.values)
                  ChoiceChip(
                    key: ValueKey('banner-${banner.name}'),
                    avatar: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: profileBannerGradient(banner),
                        border: Border.all(
                          color: AppColors.textPrimary.withValues(alpha: .35),
                        ),
                      ),
                    ),
                    label: Text(profileBannerLabel(l10n, banner)),
                    selected: _banner == banner,
                    onSelected: _saving
                        ? null
                        : (_) => setState(() => _banner = banner),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.profileAvatar, style: AppTypography.h3),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final avatar in ProfileAvatar.values)
                  ChoiceChip(
                    key: ValueKey('avatar-${avatar.name}'),
                    avatar: ProfileAvatarArt(avatar: avatar, size: 22),
                    label: Text(profileAvatarLabel(l10n, avatar)),
                    selected: _avatar == avatar,
                    onSelected: _saving
                        ? null
                        : (_) => setState(() => _avatar = avatar),
                  ),
              ],
            ),
            if (_error) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.profileSaveError,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              key: const ValueKey('profile-save'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
