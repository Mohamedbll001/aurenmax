import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../localization/application/localized_numbers.dart';
import '../application/gamification_providers.dart';
import '../application/habit_journey_provider.dart';
import '../domain/achievement_rules.dart';
import '../domain/habit_journey.dart';
import 'achievement_copy.dart';
import 'habit_share_sheet.dart';

class HabitJourneyCard extends ConsumerWidget {
  const HabitJourneyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final journey = ref.watch(habitJourneyProvider);
    final unlocked = ref.watch(unlockedAchievementsProvider).valueOrNull ?? {};
    final scheme = Theme.of(context).colorScheme;
    return journey.when(
      loading: () => const LinearProgressIndicator(),
      error: (_, _) => Text(l10n.planError),
      data: (value) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.aurenScore,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      localizedNumber(l10n, value.score),
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                  Flexible(
                    child: AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween(begin: .92, end: 1.0).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Chip(
                        key: ValueKey(value.rank),
                        avatar: Icon(
                          Icons.workspace_premium_outlined,
                          color: scheme.primary,
                        ),
                        label: Text(habitRankLabel(l10n, value.rank)),
                      ),
                    ),
                  ),
                ],
              ),
              Text(l10n.aurenScoreHint),
              const SizedBox(height: 12),
              _Challenge(
                title: l10n.dailyHabitChallenge,
                description: l10n.dailyHabitChallengeHint,
                done: value.todayCompleted ? 1 : 0,
                target: 1,
              ),
              _Challenge(
                title: l10n.weeklyHabitChallenge,
                description: l10n.weeklyHabitChallengeHint,
                done: value.weekDays,
                target: HabitJourney.weekTarget,
              ),
              _Challenge(
                title: l10n.seasonHabitChallenge,
                description: l10n.seasonHabitChallengeHint,
                done: value.seasonDays,
                target: value.season.targetDays,
              ),
              if (unlocked.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.achievements,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final badge in achievementCatalog)
                      if (unlocked.contains(badge.key))
                        Chip(
                          avatar: const Icon(Icons.emoji_events_outlined),
                          label: Text(achievementCopy(l10n, badge.key).$1),
                        ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.ios_share),
                label: Text(l10n.shareHabitCard),
                onPressed: () => showHabitShareSheet(context, value),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Challenge extends StatelessWidget {
  const _Challenge({
    required this.title,
    required this.description,
    required this.done,
    required this.target,
  });

  final String title;
  final String description;
  final int done;
  final int target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final progress = l10n.planCounts(
      localizedNumber(l10n, done.clamp(0, target)),
      localizedNumber(l10n, target),
    );
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        done >= target ? Icons.check_circle_outline : Icons.flag_outlined,
      ),
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(description), Text(progress)],
      ),
    );
  }
}
