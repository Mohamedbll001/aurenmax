import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/domain/onboarding_constants.dart';
import '../../today/application/today_providers.dart';
import '../application/profile_customization.dart';

class ProfileCustomizationCard extends ConsumerWidget {
  const ProfileCustomizationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(profileProvider).valueOrNull?.displayName;
    final avatar =
        ref.watch(profileAvatarProvider).valueOrNull ?? ProfileAvatar.star;
    return AppSurface(
      radius: 22,
      padding: const EdgeInsets.all(16),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => _EditProfile(name: name, avatar: avatar),
      ),
      child: Row(
        children: [
          AppIconBadge(icon: _avatarIcon(avatar), size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name ?? l10n.me, style: AppTypography.h3),
                const SizedBox(height: 2),
                Text(l10n.profileCustomize, style: AppTypography.bodyMedium),
              ],
            ),
          ),
          const Icon(Icons.edit_outlined, color: AppColors.textTertiary),
        ],
      ),
    );
  }
}

class _EditProfile extends ConsumerStatefulWidget {
  const _EditProfile({required this.name, required this.avatar});

  final String? name;
  final ProfileAvatar avatar;

  @override
  ConsumerState<_EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends ConsumerState<_EditProfile> {
  late final _name = TextEditingController(text: widget.name);
  late var _avatar = widget.avatar;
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
      await editor.save(_name.text, _avatar);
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
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + keyboard),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.profileCustomize, style: AppTypography.h2),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              maxLength: maxDisplayNameLength,
              decoration: InputDecoration(labelText: l10n.nickname),
            ),
            const SizedBox(height: 8),
            Text(l10n.profileAvatar),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final avatar in ProfileAvatar.values)
                  ChoiceChip(
                    avatar: Icon(_avatarIcon(avatar)),
                    label: Text(_avatarLabel(l10n, avatar)),
                    selected: _avatar == avatar,
                    onSelected: _saving
                        ? null
                        : (_) => setState(() => _avatar = avatar),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (_error) Text(l10n.profileSaveError),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _avatarIcon(ProfileAvatar avatar) => switch (avatar) {
  ProfileAvatar.star => Icons.auto_awesome,
  ProfileAvatar.moon => Icons.dark_mode_outlined,
  ProfileAvatar.leaf => Icons.eco_outlined,
  ProfileAvatar.peak => Icons.terrain,
};

String _avatarLabel(AppLocalizations l10n, ProfileAvatar avatar) =>
    switch (avatar) {
      ProfileAvatar.star => l10n.profileAvatarStar,
      ProfileAvatar.moon => l10n.profileAvatarMoon,
      ProfileAvatar.leaf => l10n.profileAvatarLeaf,
      ProfileAvatar.peak => l10n.profileAvatarPeak,
    };
