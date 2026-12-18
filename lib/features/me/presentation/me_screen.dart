import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../commercial/application/commercial_routes.dart';
import '../../community/application/community_routes.dart';
import '../../localization/presentation/language_card.dart';
import '../../reminders/presentation/reminders_card.dart';
import '../../wellbeing/application/wellbeing_routes.dart';
import 'achievement_badges.dart';
import 'daily_care_cards.dart';
import 'profile_cards.dart';
import 'profile_customization_card.dart';
import 'rank_progression_card.dart';

class MeScreen extends ConsumerWidget {
  const MeScreen({super.key, required this.onOpenMemories});

  final VoidCallback onOpenMemories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProfile)),
      body: AppBackdrop(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
              children: [
                const ProfileCustomizationCard(),
                const SizedBox(height: 12),
                CommunityEntryCard(onTap: () => context.push(communityPath)),
                const SizedBox(height: 12),
                const RankProgressionCard(),
                const SizedBox(height: 12),
                const AchievementBadgesCard(),
                const SizedBox(height: 12),
                MembershipCard(onTap: () => context.push(premiumPreviewPath)),
                const SizedBox(height: 24),
                AppSectionHeader(title: l10n.profileDailyCare),
                const SizedBox(height: 12),
                const WaterGoalCard(),
                const SizedBox(height: 12),
                const SleepTrackerCard(),
                const SizedBox(height: 24),
                AppSectionHeader(title: l10n.profileSettings),
                const SizedBox(height: 12),
                const RemindersCard(),
                const SizedBox(height: 12),
                const LanguageCard(),
                const SizedBox(height: 12),
                WellbeingResourcesCard(
                  onTap: () => context.push(wellbeingPath),
                ),
                const SizedBox(height: 12),
                CoachMemoryCard(onTap: onOpenMemories),
                const SizedBox(height: 24),
                AppSectionHeader(title: l10n.profilePrivacy),
                const SizedBox(height: 12),
                const ProfilePrivacyCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
