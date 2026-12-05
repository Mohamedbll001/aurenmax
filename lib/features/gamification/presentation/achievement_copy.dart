import 'package:aurenmax/l10n/app_localizations.dart';

(String, String) achievementCopy(AppLocalizations l10n, String key) =>
    switch (key) {
      'first_step' => (
        l10n.achievementFirstStepTitle,
        l10n.achievementFirstStepWhy,
      ),
      'streak_3' => (l10n.achievementStreak3Title, l10n.achievementStreak3Why),
      'streak_7' => (l10n.achievementStreak7Title, l10n.achievementStreak7Why),
      'streak_30' => (
        l10n.achievementStreak30Title,
        l10n.achievementStreak30Why,
      ),
      'tasks_10' => (l10n.achievementTasks10Title, l10n.achievementTasks10Why),
      'tasks_50' => (l10n.achievementTasks50Title, l10n.achievementTasks50Why),
      'perfect_day' => (
        l10n.achievementPerfectDayTitle,
        l10n.achievementPerfectDayWhy,
      ),
      'level_5' => (l10n.achievementLevel5Title, l10n.achievementLevel5Why),
      _ => (l10n.achievements, ''),
    };
